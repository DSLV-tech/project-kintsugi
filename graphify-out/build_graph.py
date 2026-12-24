"""Rebuild graphify-out/ for this Godot project: graph.json, graph.html, GRAPH_REPORT.md.

graphify has no GDScript extractor, so `graphify update` alone would see only tools/*.py
and the docs. This script extracts the .gd files itself, in graphify's own node/edge
format, lets graphify handle Python and Markdown, and then runs graphify's normal
build / cluster / report / html steps. No LLM, no network.

Run from the project root:
    $(cat graphify-out/.graphify_python) graphify-out/build_graph.py

Relations use graphify's own names where it has one, so `graphify affected` follows them:
an overriding method "implements" the base one, X.new() "uses" X. Signals and game data have
their own (emits, listens_to, spawns, plays, leads_to): ask for them with --relation.
"""
from __future__ import annotations

import collections
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.export import to_json
from graphify.extract import extract
from graphify.ids import make_id
from graphify.report import generate

ROOT = Path.cwd()
OUT = ROOT / "graphify-out"
ROOMS_FILE = "scripts/rooms_data.gd"
IDENT = r"[A-Za-z_]\w*"
# project method names that Godot classes also have: never guess these on an untyped receiver
ENGINE_METHODS = {"fill"}

# A community is named after the first of these nodes it contains.
LABELS = json.loads((OUT / "labels.json").read_text("utf-8")) if (OUT / "labels.json").exists() else {}


def project_files() -> list[str]:
    out = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard"],
        capture_output=True, text=True, check=True).stdout.splitlines()
    return sorted(f for f in set(out) if (ROOT / f).is_file()
                  and not f.startswith(("graphify-out/", ".claude/", ".vscode/")))


def mask(src: str) -> tuple[str, list[tuple[int, str]]]:
    """Blank out comments and string contents (offsets kept); also return the strings."""
    out, strings, i = list(src), [], 0
    while i < len(src):
        c = src[i]
        if c == "#":
            while i < len(src) and src[i] != "\n":
                out[i] = " "
                i += 1
        elif c in "\"'":
            q = src[i:i + 3] if src[i:i + 3] in ('"""', "'''") else c
            j = i + len(q)
            while j < len(src) and src[j:j + len(q)] != q:
                j += 2 if src[j] == "\\" else 1
            strings.append((i, src[i + len(q):j]))
            for k in range(i + len(q), min(j, len(src))):
                if src[k] != "\n":
                    out[k] = " "
            i = j + len(q)
        else:
            i += 1
    return "".join(out), strings


def closing(text: str, start: int) -> int:
    """Offset just past the bracket that closes the one at `start`."""
    depth = 0
    for i in range(start, len(text)):
        depth += text[i] in "([{"
        depth -= text[i] in ")]}"
        if depth == 0:
            return i + 1
    return len(text)


class Cls:
    def __init__(self, name, node, path, base):
        self.name, self.node, self.path, self.base = name, node, path, base
        self.vars: dict[str, str] = {}       # member -> type name
        self.funcs: dict[str, str] = {}      # name -> node id
        self.returns: dict[str, str] = {}
        self.signals: dict[str, str] = {}


class Extractor:
    def __init__(self, files):
        self.files = files
        self.nodes, self.edges = {}, {}
        self.classes: dict[str, Cls] = {}    # class_name, autoload or file path -> Cls
        self.funcs = []                      # (Cls, func node, path, masked body, offset, strings, params)
        self.src, self.masked, self.strings = {}, {}, {}
        self.unresolved = collections.Counter()

    # -- graph helpers
    def node(self, nid, label, path, line, kind="code"):
        self.nodes.setdefault(nid, {"id": nid, "label": label, "file_type": kind,
                                    "source_file": path, "source_location": f"L{line}", "_origin": "ast"})
        return nid

    def edge(self, a, b, rel, path, line, conf="EXTRACTED", ctx=None):
        if a == b or (a, b, rel) in self.edges:
            return
        e = {"source": a, "target": b, "relation": rel, "confidence": conf, "source_file": path,
             "source_location": f"L{line}", "weight": 1.0, "_origin": "ast"}
        if conf == "INFERRED":
            e["confidence_score"] = 0.8
        if ctx:
            e["context"] = ctx
        self.edges[(a, b, rel)] = e

    def line(self, path, off):
        return self.src[path].count("\n", 0, off) + 1

    # -- pass 1: files, classes, members
    def declare(self):
        autoloads = dict(re.findall(r'^(\w+)="\*?res://([^"]+\.gd)"', (ROOT / "project.godot").read_text("utf-8"), re.M))
        by_path = {p: n for n, p in autoloads.items()}
        for path in self.files:
            self.src[path] = (ROOT / path).read_text("utf-8")
            if not path.endswith(".gd"):
                self.node(make_id(path), Path(path).name, path, 1)
                continue
            text, strings = mask(self.src[path])
            self.masked[path], self.strings[path] = text, strings
            fnode = self.node(make_id(path), Path(path).name, path, 1)
            m = re.search(rf"^class_name\s+({IDENT})", text, re.M)
            name = m.group(1) if m else by_path.get(path)
            base = re.search(rf"^extends\s+(?:({IDENT})|\")", text, re.M)
            base_name = base.group(1) if base else None
            if base and not base_name:  # extends "res://..."
                base_name = next((s.removeprefix("res://") for o, s in strings if o > base.start()), None)
            if name:
                cnode = self.node(make_id(path.removesuffix(".gd"), name, "class"), name, path,
                                  self.line(path, m.start()) if m else 1)
                self.edge(fnode, cnode, "contains", path, 1)
            else:
                cnode = fnode
            cls = Cls(name or Path(path).stem, cnode, path, base_name)
            self.classes[path] = cls
            if name:
                self.classes[name] = cls
            self.members(cls, path, text)

    def members(self, cls, path, text):
        """Split a script into top-level and inner-class members by indentation."""
        lines, off, scope, func = text.split("\n"), 0, cls, None
        starts = []
        for ln in lines:
            starts.append(off)
            off += len(ln) + 1
        depth, blocks = 0, []  # blocks: [scope, name, start, end, indent]
        for i, ln in enumerate(lines):
            if depth == 0 and ln.strip():
                indent = len(ln) - len(ln.lstrip("\t"))
                body = ln.strip()
                if func and indent <= func[4]:
                    func[3], func = starts[i], None
                if indent == 0:
                    scope = cls
                if m := re.match(rf"class\s+({IDENT})(?:\s+extends\s+({IDENT}))?", body):
                    label = f"{cls.name}.{m[1]}"
                    nid = self.node(make_id(path.removesuffix(".gd"), m[1], "inner"), label, path, i + 1)
                    self.edge(cls.node, nid, "contains", path, i + 1)
                    scope = self.classes[f"{path}:{m[1]}"] = Cls(label, nid, path, m[2])
                    scope.outer = cls
                elif func is None:
                    member_indent = 0 if scope is cls else 1
                    if indent == member_indent:
                        if m := re.match(rf"(?:static\s+)?func\s+({IDENT})", body):
                            func = [scope, m[1], starts[i], len(text), indent]
                            blocks.append(func)
                        elif m := re.match(rf"signal\s+({IDENT})", body):
                            nid = self.node(make_id(path.removesuffix(".gd"), m[1], "signal"),
                                            f"{scope.name}.{m[1]} (signal)", path, i + 1)
                            self.edge(scope.node, nid, "contains", path, i + 1)
                            scope.signals[m[1]] = nid
                        elif m := re.match(rf"(?:@\w+(?:\([^)]*\))?\s+)*(?:static\s+)?(?:var|const)\s+({IDENT})(.*)", body):
                            scope.vars[m[1]] = self.decl_type(m[2])
                            if re.match(r"\s*:?=\s*preload\(", m[2]):  # const Beam := preload("res://beam_fx.gd")
                                at = starts[i] + ln.index("preload(")
                                scope.vars[m[1]] = next(s for o, s in self.strings[path] if o > at).removeprefix("res://")
            depth += sum(ln.count(c) for c in "([{") - sum(ln.count(c) for c in ")]}")
        for scope, name, start, end, _ in blocks:
            line = self.line(path, start)
            own = "" if scope is cls else scope.name.split(".")[-1]
            nid = self.node(make_id(path.removesuffix(".gd"), own, name, "fn"), f"{scope.name}.{name}()", path, line)
            self.edge(scope.node, nid, "method", path, line)
            scope.funcs[name] = nid
            open_ = text.index("(", start)
            sig_end = closing(text, open_)
            params = {m[1]: m[2] for m in re.finditer(rf"({IDENT})\s*:\s*({IDENT}(?:\[\w+\])?)", text[open_:sig_end])}
            if ret := re.match(rf"\s*->\s*({IDENT}(?:\[\w+\])?)", text[sig_end:]):
                scope.returns[name] = ret[1]
            self.funcs.append((scope, nid, path, start, sig_end, end, params))

    @staticmethod
    def decl_type(rest: str) -> str:
        if m := re.match(rf"\s*:\s*({IDENT}(?:\[\w+\])?)", rest):
            return m[1]
        if m := re.match(rf"\s*:?=\s*({IDENT})\.new\(", rest):
            return m[1]
        if m := re.search(rf"\bas\s+({IDENT})\s*$", rest):
            return m[1]
        return ""

    # -- type lookups
    def lineage(self, cls):
        seen = []
        while cls and cls not in seen:
            seen.append(cls)
            cls = self.classes.get(cls.base) or self.classes.get(f"{cls.path}:{cls.base}")
        return seen

    def find(self, cls, table, name):
        return next((getattr(c, table)[name] for c in self.lineage(cls) if name in getattr(c, table)), None)

    def cls_named(self, name, scope):
        return self.classes.get(name) or self.classes.get(f"{scope.path}:{name}")

    # -- pass 2: what each function uses
    def relate(self):
        for cls in {id(c): c for c in self.classes.values()}.values():
            if parent := self.cls_named(cls.base, cls) if cls.base else None:
                self.edge(cls.node, parent.node, "inherits", cls.path, 1)
                for name, nid in cls.funcs.items():  # a call to the base method lands here too
                    if base := self.find(parent, "funcs", name):
                        self.edge(nid, base, "implements", cls.path, int(self.nodes[nid]["source_location"][1:]))
        for path, strings in self.strings.items():
            for off, s in strings:
                target = s.removeprefix("res://")
                if s.startswith("res://") and make_id(target) in self.nodes and target in self.src \
                        and re.search(r"(?:pre)?load\($", self.masked[path][:off]):
                    self.edge(make_id(path), make_id(target), "imports", path, self.line(path, off), ctx="preload")
        for scope, nid, path, start, sig_end, end, params in self.funcs:
            self.body(scope, nid, path, start, sig_end, end, params)
        # member initialisers and constants: class-level references
        spans = collections.defaultdict(list)
        for f in self.funcs:
            spans[f[2]].append((f[3], f[5]))
        for path, text in self.masked.items():
            for m in re.finditer(rf"\b({IDENT})\b", text):
                other = self.classes.get(m[1])
                if other and other.path != path and not any(a <= m.start() < b for a, b in spans[path]):
                    self.edge(self.classes[path].node, other.node, "references", path, self.line(path, m.start()))

    def body(self, scope, nid, path, start, sig_end, end, params):
        text = self.masked[path]
        types, soft = dict(params), {}
        for m in re.finditer(rf"\bvar\s+({IDENT})([^\n]*)", text[sig_end:end]):
            types[m[1]] = self.decl_type(m[2]) or types.get(m[1], "")
        for m in re.finditer(rf"\b({IDENT})\s+is\s+({IDENT})", text[sig_end:end]):
            soft.setdefault(m[1], m[2])
        for m in re.finditer(rf"\bfor\s+({IDENT})(?:\s*:\s*({IDENT}))?\s+in\s+({IDENT})", text[sig_end:end]):
            item = re.search(r"\[(\w+)\]", types.get(m[3]) or self.find(scope, "vars", m[3]) or "")
            types[m[1]] = m[2] or (item[1] if item else types.get(m[1], ""))
        for name in set(params.values()):
            if other := self.cls_named(name, scope):
                self.edge(nid, other.node, "references", path, self.line(path, start), ctx="parameter_type")

        chain = re.compile(rf"(?<![\w.$%@])({IDENT}(?:\(\))?(?:\.{IDENT}(?:\(\))?)*)(\s*\()?")
        for m in chain.finditer(text, sig_end, end):
            parts = m[1].split(".")
            line = self.line(path, m.start())
            self.use(scope, nid, path, line, parts, bool(m[2]), types, soft)

    def use(self, scope, nid, path, line, parts, called, types, soft):
        conf, cur, i = "EXTRACTED", None, 0
        head = parts[0].removesuffix("()")
        own = scope
        if head == "super":
            parents = self.lineage(scope)[1:]
            name = parts[1] if len(parts) > 1 else self.nodes[nid]["label"].split(".")[-1].removesuffix("()")
            if parents and (t := self.find(parents[0], "funcs", name.removesuffix("()"))):
                self.edge(nid, t, "calls", path, line, ctx="super")
            return
        if head == "self":
            cur, i = own, 1
        elif len(parts) == 1 or self.find(own, "funcs", head) and head not in types:
            # bare name: own/inherited method called, or handed over as a Callable
            for holder in (own, getattr(own, "outer", None)):
                if holder and head not in types and (t := self.find(holder, "funcs", head)):
                    if called or parts[0].endswith("()"):
                        self.edge(nid, t, "calls", path, line)
                    else:
                        self.edge(nid, t, "references", path, line, ctx="callable")
                    ret = self.find(holder, "returns", head)
                    if len(parts) > 1 and ret:
                        cur, i = self.cls_named(ret, own), 1
                    break
            if cur is None:
                if (c := self.cls_named(head, own)) and head not in types:
                    self.edge(nid, c.node, "references", path, line)
                return
        elif self.find(own, "signals", head) and head not in types:
            cur, i = own, 0
        else:
            tname = types.get(head) or self.find(own, "vars", head) or ""
            if head in types or self.find(own, "vars", head) is not None:
                cur = self.cls_named(tname, own)
                if cur is None and not tname and head in soft:
                    cur, conf = self.cls_named(soft[head], own), "INFERRED"
            elif c := self.cls_named(head, own):
                cur = c
            elif head in soft:
                cur, conf = self.cls_named(soft[head], own), "INFERRED"
            i = 1
        if cur is None:
            if called and len(parts) > 1 and parts[-1] not in ENGINE_METHODS:
                owners = [c for c in {id(c): c for c in self.classes.values()}.values() if parts[-1] in c.funcs]
                if len(owners) == 1 and not owners[0].path.startswith("tests/"):
                    self.edge(nid, owners[0].funcs[parts[-1]], "calls", path, line, "INFERRED", "unique_method_name")
                elif owners:
                    self.unresolved[parts[-1]] += 1
            return
        # walk the rest of the chain through typed members
        while i < len(parts):
            name, last = parts[i].removesuffix("()"), i == len(parts) - 1
            is_call = parts[i].endswith("()") or (last and called)
            if sig := self.find(cur, "signals", name):
                verb = parts[i + 1].removesuffix("()") if not last else ""
                rel = {"emit": "emits", "connect": "listens_to"}.get(verb, "references")
                self.edge(nid, sig, rel, path, line, conf)
                return
            if name == "new" and is_call:
                self.edge(nid, cur.node, "uses", path, line, conf)
                i += 1
                continue
            if t := self.find(cur, "funcs", name):
                self.edge(nid, t, "calls" if is_call else "references", path, line, conf,
                          None if is_call else "callable")
                nxt = self.find(cur, "returns", name)
            else:
                if cur is not own:
                    self.edge(nid, cur.node, "references", path, line, conf)
                nxt = self.find(cur, "vars", name)
            nxt_cls = self.cls_named(nxt, cur) if nxt else None
            if nxt_cls is None:
                return
            cur, i = nxt_cls, i + 1

    # -- the game's data: rooms, dialogues, and who names them
    def game_data(self):
        src, text = self.src[ROOMS_FILE], self.masked[ROOMS_FILE]
        owner = self.classes["RoomsData"].node

        def entries(const):
            a = text.index("{", re.search(rf"^const {const} := ", text, re.M).start())
            for m in re.finditer(r'^\t"([a-z_0-9]+)": ([\[{])', src[a:closing(text, a)], re.M):
                at = a + m.start(2)
                yield m[1], a + m.start(), at, closing(text, at)

        glyphs = {}  # map character -> entity classes room.gd builds for it
        room_src, room_text = self.src["scripts/room.gd"], self.masked["scripts/room.gd"]
        arms = list(re.finditer(r'^\t{4}((?:"[^"\n]", )*"[^"\n]"):', room_src, re.M))
        for arm, nxt in zip(arms, arms[1:] + [None]):
            made = re.findall(rf"\b({IDENT})\.new\(", room_text[arm.end():nxt.start() if nxt else arm.end() + 600])
            for g in re.findall(r'"(.)"', arm[1]):
                glyphs[g] = [c for c in made if c in self.classes]

        rooms, dialogues = {}, {}
        for const, label in (("PROTOTYPES", "prototipo"), ("ROOMS", "stanza")):
            for key, at, a, b in entries(const):
                name = re.search(r'"name": "([^"]+)"', src[a:b])
                rooms[key] = (self.node(make_id("room", key), f"{name[1] if name else key} ({label} {key})",
                                        ROOMS_FILE, self.line(ROOMS_FILE, at), "concept"), a, b)
                self.edge(owner, rooms[key][0], "contains", ROOMS_FILE, self.line(ROOMS_FILE, at))
        for key, at, a, b in entries("DIALOGUES"):
            dialogues[key] = self.node(make_id("dialogue", key), f"{key} (dialogo)", ROOMS_FILE,
                                       self.line(ROOMS_FILE, at), "concept")
            self.edge(owner, dialogues[key], "contains", ROOMS_FILE, self.line(ROOMS_FILE, at))

        for key, (nid, a, b) in rooms.items():
            block, line = src[a:b], self.line(ROOMS_FILE, a)
            for m in re.finditer(r'"\d": \["([a-z_0-9]+)", "\d"\]', block):
                if m[1] in rooms:
                    self.edge(nid, rooms[m[1]][0], "leads_to", ROOMS_FILE, self.line(ROOMS_FILE, a + m.start()))
            if m := re.search(r'"layout": (\w+)', block):
                grid_at = re.search(rf"^const {m[1]} := \[", text, re.M)
                grid = "".join(re.findall(r'"([^"]*)"', src[grid_at.end():closing(text, grid_at.end() - 1)]))
                for g in sorted(set(grid)):
                    for c in glyphs.get(g, []):
                        self.edge(nid, self.classes[c].node, "spawns", ROOMS_FILE, line)
            if m := re.search(r'"memory": (\d+)', block):
                if f"memory_{m[1]}" in dialogues:
                    self.edge(nid, dialogues[f"memory_{m[1]}"], "plays", ROOMS_FILE, line)
            for m in re.finditer(r'"([a-z_0-9]+)"(?!:)', block):
                if m[1] in dialogues:
                    self.edge(nid, dialogues[m[1]], "plays", ROOMS_FILE, self.line(ROOMS_FILE, a + m.start()))

        # string literals that are exactly a room or dialogue id
        for path, strings in self.strings.items():
            if path == ROOMS_FILE:
                continue
            spans = [(f[3], f[5], f[1]) for f in self.funcs if f[2] == path]
            for off, s in strings:
                if s not in rooms and s not in dialogues:
                    continue
                user = next((n for a, b, n in spans if a <= off < b), self.classes[path].node)
                both = s in rooms and s in dialogues
                target = dialogues.get(s) or rooms[s][0]
                # a dialogue id is distinctive; a room id can be an ordinary word
                self.edge(user, target, "references", path, self.line(path, off),
                          "INFERRED" if both or s in rooms else "EXTRACTED", "id_literal")
        return {**{k: v[0] for k, v in rooms.items()}, **dialogues}

    # -- docs that name code, rooms or dialogues, from the heading they sit under
    def docs(self, md_files, md_nodes, ids):
        by_name = collections.defaultdict(list)
        for f in self.files:
            by_name[Path(f).name].append(f)
            by_name[f].append(f)
        for path in md_files:
            heads = sorted((int(n["source_location"][1:]), n["id"]) for n in md_nodes if n["source_file"] == path)
            for no, ln in enumerate((ROOT / path).read_text("utf-8").split("\n"), 1):
                here = next((i for l, i in reversed(heads) if l <= no), make_id(path))
                for tok in re.findall(r"`([^`]+)`", ln):
                    tok = tok.strip('"').removesuffix("()")
                    hits = by_name.get(tok) or by_name.get(tok + ".gd") or []
                    target = make_id(hits[0]) if len(set(hits)) == 1 else ids.get(tok)
                    if tok in self.classes:
                        target = self.classes[tok].node
                    elif "." in tok and not target:
                        c, f = tok.split(".", 1)
                        target = self.find(self.classes[c], "funcs", f) if c in self.classes else None
                    if target:
                        self.edge(here, target, "references", path, no, ctx="doc_mention")


def main():
    files = project_files()
    code = [f for f in files if f.endswith((".gd", ".gdshader", ".gdshaderinc"))]
    py = [f for f in files if f.endswith(".py")]
    md = [f for f in files if f.endswith(".md")]
    own = extract([Path(f) for f in py + md], cache_root=OUT / "cache")

    ex = Extractor(code + py)
    ex.files = code
    ex.declare()
    ex.relate()
    ids = ex.game_data()
    ex.files = code + py
    ex.docs(md, own["nodes"], ids)

    known = {n["id"] for n in own["nodes"]} | set(ex.nodes)
    edges = [e for e in own["edges"] + list(ex.edges.values()) if e["source"] in known and e["target"] in known]
    extraction = {"nodes": own["nodes"] + list(ex.nodes.values()), "edges": edges, "hyperedges": [],
                  "input_tokens": 0, "output_tokens": 0}

    declared = sum(len(re.findall(r"^\t?(?:static )?func ", t, re.M)) for t in ex.masked.values())
    print(f"GDScript: {len(ex.masked)} files, {len(ex.funcs)}/{declared} functions, {len(ids)} rooms+dialogues")
    print("ambiguous calls left out:", dict(ex.unresolved.most_common()))
    print("confidence:", dict(collections.Counter(e["confidence"] for e in edges)))
    print("relations:", dict(collections.Counter(e["relation"] for e in edges).most_common()))

    G = build_from_json(extraction, root=str(ROOT), directed=True)
    if not G.number_of_nodes():
        raise SystemExit("ERROR: empty graph, nothing written")
    communities = cluster(G)
    cohesion = score_all(G, communities)
    labels = {}
    for cid, members in communities.items():
        names = {G.nodes[n].get("label") for n in members}
        hub = max(members, key=G.degree)
        labels[cid] = next((v for k, v in LABELS.items() if k in names), G.nodes[hub].get("label", f"Community {cid}"))
    if not to_json(G, communities, str(OUT / "graph.json"), force=True, community_labels=labels):
        raise SystemExit("ERROR: graph.json not written")
    detection = {"files": {"code": code + py, "document": md}, "total_files": len(code + py + md),
                 "total_words": sum(len((ROOT / f).read_text("utf-8").split()) for f in code + py + md),
                 "needs_graph": True, "warning": None, "skipped_sensitive": []}
    report = generate(G, communities, cohesion, labels, god_nodes(G), surprising_connections(G, communities),
                      detection, {"input": 0, "output": 0}, str(ROOT),
                      suggested_questions=suggest_questions(G, communities, labels))
    (OUT / "GRAPH_REPORT.md").write_text(report, "utf-8")
    (OUT / ".graphify_labels.json").write_text(json.dumps({str(k): v for k, v in labels.items()}, ensure_ascii=False), "utf-8")
    print(f"Graph: {G.number_of_nodes()} nodes, {G.number_of_edges()} edges, {len(communities)} communities")
    subprocess.run(["graphify", "export", "html"], check=True)


if __name__ == "__main__":
    if os.environ.get("PYTHONHASHSEED") != "0":  # set order feeds the clustering: keep it repeatable
        os.execve(sys.executable, [sys.executable, *sys.argv], {**os.environ, "PYTHONHASHSEED": "0"})
    main()
