# /// script
# requires-python = ">=3.10"
# dependencies = ["numpy", "soundfile"]
# ///
"""ElevenLabs audio -> game audio.

Reads assets/source/elevenlabs/<name>.mp3 (music in music/<name>.mp3) and writes
assets/audio/<name>.ogg, which autoload/sfx.gd plays in place of its synthesized
sound of the same name. Run with: uv run -q tools/process_audio.py [name ...]

Per kind (MANIFEST):
- "shot": a one-shot. Mono; the silence before it is cut, with 3 ms fade-in and a
  fade-out over the last 40 ms (ElevenLabs often stops mid-sound); scaled so its
  loudest 100 ms reach `level` dB RMS, peaks kept under -1 dBFS.
- "loop": an ambience (ElevenLabs loop=True). Stereo; its last LOOP_XFADE s are
  folded over its head, so the seam cannot click; gain to `level` dB RMS.
- "slices": several one-shots cut from one recording (`src`, under
  assets/source/), each `len` s from just before a time in `at`, made as "shot"
  and written <name>_1.ogg, <name>_2.ogg...: sfx.gd plays one at random.
- "music": a track that loops from `start` s (MUSIC_LOOPS in sfx.gd must agree) to
  `end` s, the last XFADE s blended into the music just before `start`. With
  start 0 the tail is folded over the head instead. Gain to `level` dB RMS.
Needs ffmpeg to decode the mp3s.
"""
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/source/elevenlabs"
OUT = ROOT / "assets/audio"
RATE = 44100
XFADE = 6.0
LOOP_XFADE = 0.3

MANIFEST = {
    # name: (kind, level dB, extra)
    "jump": ("shot", -19, {}),
    "land": ("shot", -18, {}),
    "attack": ("shot", -17, {}),
    "hit": ("shot", -14, {}),
    "kill": ("shot", -13, {}),
    "hurt": ("shot", -13, {}),
    "dash": ("shot", -16, {}),
    "pickup": ("shot", -16, {}),
    "overdrive_on": ("shot", -15, {}),
    "overdrive_off": ("shot", -17, {}),
    "overload": ("shot", -15, {}),
    "shoot": ("shot", -17, {}),
    "charge": ("shot", -19, {}),
    "death": ("shot", -13, {}),
    "repair": ("shot", -15, {}),
    "unlock": ("shot", -14, {}),
    "deny": ("shot", -20, {}),
    "zap": ("shot", -16, {}),
    "wire": ("shot", -18, {}),
    "hook": ("shot", -17, {}),
    "clank": ("shot", -16, {}),
    "valve": ("shot", -16, {}),
    "flow": ("shot", -18, {}),
    "splash": ("shot", -16, {}),
    "spray": ("shot", -17, {}),
    "emerge": ("shot", -19, {}),
    "swing": ("shot", -21, {}),
    # Two of the groans of one pontoon recording: the soft start and the loud one.
    "creak": ("slices", -20, {"src": "elevenlabs/creak.mp3", "at": [0.08, 3.28], "len": 1.5}),
    "sizzle": ("shot", -20, {}),
    "pressure": ("shot", -18, {}),
    "wreck": ("shot", -20, {}),  # a shorted body, sparking
    # Robot cats and hounds, and the Kintsugi gorilla.
    "hiss": ("shot", -18, {"at": 0.0, "len": 0.6}),  # as long as the feral cat's wind-up
    "mew": ("shot", -19, {}),
    "growl": ("shot", -17, {}),
    "bark": ("shot", -15, {}),
    "roar": ("shot", -13, {}),
    "pound": ("shot", -12, {}),
    # HitFx: the mark an enemy's blow leaves on Elia, under the "hurt" it plays with.
    "grab": ("shot", -18, {}),
    "claw": ("shot", -17, {}),
    "punch": ("shot", -16, {}),
    "slash": ("shot", -17, {}),
    # Osteotomo: the charge is ready; a cracked wall breaks open.
    "chisel_ready": ("shot", -20, {}),
    "wall_break": ("shot", -13, {}),
    "amb_ala": ("loop", -22, {}),
    "amb_serbatoi": ("loop", -24, {}),
    "amb_serra": ("loop", -24, {}),
    # Drops into a pot of water: "water_drops.wav" by Mystikuum, freesound.org/s/377329 (CC0).
    "drip": ("slices", -26, {"src": "freesound/water_drops_377329.mp3",
                             "at": [0.93, 3.01, 5.14, 7.20, 11.51, 13.61], "len": 0.8}),
    # The Cantore's choir mouths: three wordless wails (three ElevenLabs takes joined in lament.mp3).
    "lament": ("slices", -19, {"src": "elevenlabs/lament.mp3", "at": [0.03, 1.63, 3.23], "len": 1.55}),
    "gurgle": ("loop", -18, {}),
    "forge": ("loop", -20, {}),
    # The intro: the monitor's beep (the file has two, one is taken), the flatline
    # before it, the CRT coming on (from 0.36 s: before it, a thump under 50 Hz).
    "monitor": ("shot", -21, {"at": 0.0, "len": 0.22}),
    "flatline": ("shot", -26, {}),
    "power_on": ("shot", -21, {"at": 0.36, "len": 0.84}),
    # Action versions (the calm ones are in music/calma/): steady tempo, loops of 48 bars
    # cut on a bar line of the beat grid measured on the file, levels matching at both ends.
    "music_ala": ("music", -20, {"start": 16.15, "end": 112.16}),  # 120 BPM
    "music_serbatoi": ("music", -20, {"start": 12.64, "end": 115.49}),  # 112 BPM
    "music_serra": ("music", -20, {"start": 21.98, "end": 113.40}),  # 126 BPM
}


def decode(path: Path, channels: int) -> np.ndarray:
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-ac", str(channels), "-ar", str(RATE), "-f", "f32le", "-"],
        capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, channels).copy()


def db(x: float) -> float:
    return 20 * np.log10(max(x, 1e-9))


def gain_to(x: np.ndarray, rms_db: float, now_db: float) -> np.ndarray:
    g = 10 ** ((rms_db - now_db) / 20)
    peak = np.abs(x).max() * g
    if peak > 10 ** (-1 / 20):
        g *= 10 ** (-1 / 20) / peak
    return x * g


def shot(x: np.ndarray, level: float) -> np.ndarray:
    m = x[:, 0]
    on = int(np.argmax(np.abs(m) > np.abs(m).max() * 0.03))
    m = m[max(on - int(0.005 * RATE), 0):].copy()
    fi, fo = int(0.003 * RATE), min(int(0.04 * RATE), len(m) // 3)
    m[:fi] *= np.linspace(0, 1, fi)
    m[-fo:] *= np.linspace(1, 0, fo) ** 2
    win = int(0.1 * RATE)
    loud = max(db(np.sqrt(np.mean(m[i:i + win] ** 2))) for i in range(0, max(len(m) - win, 1), win // 4))
    return gain_to(m, level, loud)[:, None]


def fold(x: np.ndarray, c: int) -> np.ndarray:
    """The last `c` samples blended into the first `c`: x[:-c] then loops cleanly."""
    k = np.linspace(0, 1, c)[:, None]
    y = x[:-c].copy()
    y[:c] = x[:c] * np.sqrt(k) + x[-c:] * np.sqrt(1 - k)
    return y


def music(x: np.ndarray, level: float, start: float, end: float) -> np.ndarray:
    s, e, c = int(start * RATE), min(int(end * RATE), len(x)), int(XFADE * RATE)
    if s == 0:
        y = fold(x[:e], c)
    else:  # the tail turns into what comes just before the loop start
        k = np.linspace(0, 1, c)[:, None]
        y = x[:e].copy()
        y[e - c:e] = x[e - c:e] * np.sqrt(1 - k) + x[s - c:s] * np.sqrt(k)
    return gain_to(y, level, db(np.sqrt(np.mean(y ** 2))))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    names = sys.argv[1:] or list(MANIFEST)
    for name in names:
        kind, level, extra = MANIFEST[name]
        if kind == "slices":
            x = decode(ROOT / "assets/source" / extra["src"], 1)
            for i, t in enumerate(extra["at"]):
                a = int((t - 0.03) * RATE)
                write(OUT / f"{name}_{i + 1}.ogg", shot(x[a:a + int(extra["len"] * RATE)], level))
            continue
        src = SRC / ("music" if kind == "music" else "") / f"{name}.mp3"
        if not src.exists():
            print(f"{name}: no {src.relative_to(ROOT)}")
            continue
        if kind == "shot":
            x = decode(src, 1)
            if "at" in extra:  # one span of the file
                a = int(extra["at"] * RATE)
                x = x[a:a + int(extra["len"] * RATE)]
            y = shot(x, level)
        elif kind == "loop":
            y = fold(decode(src, 2), int(LOOP_XFADE * RATE))
            y = gain_to(y, level, db(np.sqrt(np.mean(y ** 2))))
        else:
            y = music(decode(src, 2), level, extra["start"], extra["end"])
        write(OUT / f"{name}.ogg", y)


def write(dst: Path, y: np.ndarray) -> None:
    # In blocks: libsndfile crashes writing a long Vorbis file in one call.
    with sf.SoundFile(dst, "w", RATE, y.shape[1], format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(y), 16384):
            f.write(np.ascontiguousarray(y[i:i + 16384], dtype=np.float32))
    print(f"{dst.stem}: {len(y) / RATE:.2f} s, rms {db(np.sqrt(np.mean(y ** 2))):.1f} dB, "
          f"peak {db(np.abs(y).max()):.1f} dB, {dst.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main()
