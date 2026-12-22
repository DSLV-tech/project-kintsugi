extends Node
## Every thing Room sets on the floor (_feet in room.gd) draws its feet Art.FLOOR_SINK
## below its body, so it stands on the floor tiles' dark lip instead of floating over
## it. A new standing enemy or prop fails here until it uses FLOOR_SINK or is listed
## in EXEMPT with the reason. Look at it with tests/floor_capture.tscn too.

const EXEMPT := {
	"Cantore": "hangs from its cables, FLOOR_UP above the floor",
	"Custode": "flies; its wreck on the floor sinks by WRECK_SINK",
}

var _fails := 0


func _ready() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/room.gd")
	var scripts := {}
	for c in ProjectSettings.get_global_class_list():
		scripts[c["class"]] = c["path"]
	var decls := RegEx.create_from_string("var (\\w+) := (\\w+)\\.new\\(\\)").search_all(src)
	var rx_place := RegEx.create_from_string("_place(?:_enemy)?\\((\\w+)(?:\\.new\\(\\))?,[^\\n]*_feet\\(")
	var seen := {}
	for m in rx_place.search_all(src):
		var name := m.get_string(1)
		var cls := name  # `X.new()` inline, or the nearest `var name := X.new()` above
		for d in decls:
			if d.get_string(1) == name and d.get_start() < m.get_start():
				cls = d.get_string(2)
		if seen.has(cls):
			continue
		seen[cls] = true
		if EXEMPT.has(cls):
			print("exempt  %s: %s" % [cls, EXEMPT[cls]])
			continue
		if not scripts.has(cls):
			_check(false, "%s: no script found" % cls)
			continue
		var body := FileAccess.get_file_as_string(scripts[cls])
		_check(body.contains("Art.FLOOR_SINK"), "%s draws its feet Art.FLOOR_SINK into the floor" % cls)
	# Elia is not placed by room.gd: his feet are drawn in _draw_hero.
	var hero := FileAccess.get_file_as_string("res://scripts/entities/player.gd")
	_check(hero.contains("var feet := Vector2(0, Art.FLOOR_SINK)"), "Player (Elia) draws his feet Art.FLOOR_SINK into the floor")
	_check(seen.size() >= 10, "found the standing things in room.gd (%d)" % seen.size())
	print("RESULT: %s (%d failures)" % ["PASS" if _fails == 0 else "FAIL", _fails])
	get_tree().quit(0 if _fails == 0 else 1)


func _check(ok: bool, what: String) -> void:
	print(("ok      " if ok else "FAIL    ") + what)
	if not ok:
		_fails += 1
