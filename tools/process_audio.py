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
  Shots and slices may also ask for "pitch" (resampled: 0.75 is lower and longer)
  and "band" (lo, hi) Hz, all that is kept: the web export plays samples with no
  bus effects, so a filtered voice has to be a file of its own.
- "soft" (any shot or music): a few sharp peaks no longer hold the whole sound down;
  they are rounded off under -1 dBFS instead.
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
    "amb_centralino": ("loop", -21, {}),
    "amb_rianimazione": ("loop", -21, {}),
    "amb_settori": ("loop", -20, {}),
    "amb_bianco": ("loop", -30, {}),  # sterile, almost silent
    "drip": ("slices", -26, {"src": "freesound/water_drops_377329.mp3",
                             "at": [0.93, 3.01, 5.14, 7.20, 11.51, 13.61], "len": 0.8}),
    # The Cantore's choir mouths: three wordless wails (three ElevenLabs takes joined in lament.mp3).
    "lament": ("slices", -19, {"src": "elevenlabs/lament.mp3", "at": [0.03, 1.63, 3.23], "len": 1.55}),
    "gurgle": ("loop", -18, {}),
    "forge": ("loop", -20, {}),
    # Knuckles: Elia's on the floor, then Brando's on his charge, the same ones lower and dull,
    # from the far end of the room (Answer).
    "knock": ("slices", -17, {"src": "elevenlabs/knock.mp3",
                              "at": [0.185, 1.172, 2.110, 2.529, 3.532], "len": 0.35}),
    "knock_far": ("slices", -24, {"src": "elevenlabs/knock.mp3",
                                  "at": [0.185, 1.172, 2.110, 2.529, 3.532], "len": 0.35,
                                  "pitch": 0.82, "band": (180, 1600)}),
    # The intro: the monitor's beep (the file has two, one is taken), the flatline
    # before it, the CRT coming on (from 0.36 s: before it, a thump under 50 Hz).
    "monitor": ("shot", -21, {"at": 0.0, "len": 0.22}),
    "flatline": ("shot", -26, {}),
    "power_on": ("shot", -21, {"at": 0.36, "len": 0.84}),
    # Action versions (the calm ones are in music/calma/): steady tempo, loops of 48 bars
    # cut on a bar line of the beat grid measured on the file, levels matching at both ends.
    # Archivista, ultimo modello, Valli, Eco-0: warnings near -19, blows near -16, falls near -13.
    "arch_lens": ("shot", -18, {}),
    "arch_cone": ("shot", -19, {}),
    "arch_raise": ("shot", -21, {"soft": True}),
    "arch_stamp": ("shot", -14, {"soft": True}),
    "arch_scan": ("shot", -19, {}),
    "arch_bar": ("shot", -16, {}),
    "arch_down": ("shot", -13, {}),
    # Modello 1: the low thumps of these two are lost on a laptop.
    "uno_on": ("shot", -18, {"band": (180, 20000)}),
    "uno_blade": ("shot", -19, {}),
    "uno_lunge": ("shot", -16, {}),
    "uno_coil": ("shot", -19, {}),
    "uno_stick": ("shot", -13, {"band": (180, 20000)}),
    "uno_slash": ("shot", -16, {}),
    "uno_down": ("shot", -14, {}),
    "model_on": ("shot", -18, {}),
    "model_wind": ("shot", -19, {}),
    "model_punch": ("shot", -16, {}),
    "model_dash": ("shot", -16, {}),
    "model_aim": ("shot", -19, {}),
    "model_bolt": ("shot", -16, {"band": (180, 20000)}),  # nearly all of it was under 250 Hz
    "model_down": ("shot", -17, {}),
    "valli_unfold": ("shot", -17, {}),
    "valli_sweep": ("shot", -16, {}),
    "valli_aim": ("shot", -19, {}),
    "valli_spray": ("shot", -17, {}),
    "valli_coil": ("shot", -19, {}),
    "valli_lunge": ("shot", -16, {}),
    "valli_crack": ("shot", -13, {"at": 0.58, "len": 0.75}),  # before it, only the strain
    "valli_down": ("shot", -15, {}),
    "eco_rise": ("shot", -18, {}),
    "eco_punch": ("shot", -16, {}),
    "eco_dash": ("shot", -16, {"band": (120, 20000)}),
    "eco_melt": ("shot", -19, {}),
    # Chiodo, a living dog.
    "dog_growl": ("shot", -17, {}),
    "dog_bark": ("shot", -15, {}),
    "dog_yelp": ("shot", -16, {}),
    "dog_whine": ("shot", -19, {}),
    # FIRMWARE's syllables, cut from inside the five held tones of one recording;
    # the same ones lower and dull once it is suspended, thin in the Reparto Bianco.
    "firmware": ("slices", -28, {"src": "elevenlabs/firmware.mp3",
                                 "at": [0.15, 1.15, 2.18, 3.17, 4.19], "len": 0.09}),
    "firmware_off": ("slices", -31, {"src": "elevenlabs/firmware.mp3",
                                     "at": [0.15, 1.15, 2.18, 3.17, 4.19], "len": 0.08,
                                     "pitch": 0.75, "band": (100, 900)}),
    "firmware_white": ("slices", -34, {"src": "elevenlabs/firmware.mp3",
                                       "at": [0.15, 1.15, 2.18, 3.17, 4.19], "len": 0.09,
                                       "band": (1000, 5000)}),
    "music_ala": ("music", -20, {"start": 16.15, "end": 112.16}),  # 120 BPM
    "music_serbatoi": ("music", -20, {"start": 12.64, "end": 115.49}),  # 112 BPM
    "music_serra": ("music", -20, {"start": 21.98, "end": 113.40}),  # 126 BPM
    "music_centralino": ("music", -20, {"start": 6.71, "end": 81.21}),  # 116 BPM, 36 bars
    "music_rianimazione": ("music", -20, {"start": 44.41, "end": 111.63}),  # 100 BPM, 28 bars
    "music_settori": ("music", -20, {"start": 38.99, "end": 108.60}),  # 124 BPM, 36 bars
    # No beat to cut on: cut where harmony and level match. The ward's is nearly silence.
    "music_bianco": ("music", -30, {"start": 29.75, "end": 77.75}),
    "music_ending_gold": ("music", -20, {"start": 9.25, "end": 63.75}),
    "music_ending_white": ("music", -20, {"start": 22.51, "end": 70.50}),  # 120 BPM, 24 bars
    "music_ending_crack": ("music", -23, {"start": 25.50, "end": 74.50, "soft": True}),
}


def decode(path: Path, channels: int) -> np.ndarray:
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", str(path), "-ac", str(channels), "-ar", str(RATE), "-f", "f32le", "-"],
        capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, channels).copy()


def db(x: float) -> float:
    return 20 * np.log10(max(x, 1e-9))


def gain_to(x: np.ndarray, rms_db: float, now_db: float, soft: bool = False) -> np.ndarray:
    g = 10 ** ((rms_db - now_db) / 20)
    if soft:
        a, knee, top = np.abs(x * g), 0.5, 10 ** (-1 / 20)
        return np.sign(x) * np.where(a > knee, knee + (top - knee) * np.tanh((a - knee) / (top - knee)), a)
    peak = np.abs(x).max() * g
    if peak > 10 ** (-1 / 20):
        g *= 10 ** (-1 / 20) / peak
    return x * g


def shot(x: np.ndarray, level: float, soft: bool = False) -> np.ndarray:
    m = x[:, 0]
    on = int(np.argmax(np.abs(m) > np.abs(m).max() * 0.03))
    m = m[max(on - int(0.005 * RATE), 0):].copy()
    fi, fo = int(0.003 * RATE), min(int(0.04 * RATE), len(m) // 3)
    m[:fi] *= np.linspace(0, 1, fi)
    m[-fo:] *= np.linspace(1, 0, fo) ** 2
    win = int(0.1 * RATE)
    loud = max(db(np.sqrt(np.mean(m[i:i + win] ** 2))) for i in range(0, max(len(m) - win, 1), win // 4))
    return gain_to(m, level, loud, soft)[:, None]


def tune(x: np.ndarray, extra: dict) -> np.ndarray:
    """"pitch" and "band" of a MANIFEST entry."""
    if "pitch" in extra:
        t = np.arange(0, len(x) - 1, extra["pitch"])
        x = np.interp(t, np.arange(len(x)), x[:, 0]).astype(np.float32)[:, None]
    if "band" in extra:  # 12 dB/octave outside it, so it does not ring
        lo, hi = extra["band"]
        f = np.maximum(np.fft.rfftfreq(len(x) * 2, 1 / RATE), 1e-3)
        g = 1 / (1 + (lo / f) ** 2) / (1 + (f / hi) ** 2)
        x = np.fft.irfft(np.fft.rfft(x[:, 0], len(x) * 2) * g)[:len(x), None].astype(np.float32)
    return x


def fold(x: np.ndarray, c: int) -> np.ndarray:
    """The last `c` samples blended into the first `c`: x[:-c] then loops cleanly."""
    k = np.linspace(0, 1, c)[:, None]
    y = x[:-c].copy()
    y[:c] = x[:c] * np.sqrt(k) + x[-c:] * np.sqrt(1 - k)
    return y


def music(x: np.ndarray, level: float, start: float, end: float, soft: bool = False) -> np.ndarray:
    s, e, c = int(start * RATE), min(int(end * RATE), len(x)), int(XFADE * RATE)
    if s == 0:
        y = fold(x[:e], c)
    else:  # the tail turns into what comes just before the loop start
        k = np.linspace(0, 1, c)[:, None]
        y = x[:e].copy()
        y[e - c:e] = x[e - c:e] * np.sqrt(1 - k) + x[s - c:s] * np.sqrt(k)
    return gain_to(y, level, db(np.sqrt(np.mean(y ** 2))), soft)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    names = sys.argv[1:] or list(MANIFEST)
    for name in names:
        kind, level, extra = MANIFEST[name]
        if kind == "slices":
            x = decode(ROOT / "assets/source" / extra["src"], 1)
            for i, t in enumerate(extra["at"]):
                a = int((t - 0.03) * RATE)
                write(OUT / f"{name}_{i + 1}.ogg", shot(tune(x[a:a + int(extra["len"] * RATE)], extra), level))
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
            y = shot(tune(x, extra), level, "soft" in extra)
        elif kind == "loop":
            y = fold(decode(src, 2), int(LOOP_XFADE * RATE))
            y = gain_to(y, level, db(np.sqrt(np.mean(y ** 2))))
        else:
            y = music(decode(src, 2), level, extra["start"], extra["end"], "soft" in extra)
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
