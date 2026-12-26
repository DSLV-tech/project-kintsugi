# /// script
# requires-python = ">=3.10"
# dependencies = ["Pillow>=10,<14", "numpy>=1.26", "scipy>=1.11"]
# ///
"""Turn Gemini images in assets/source/gemini/ into game-ready art in assets/art/.

Run from the project root:  uv run tools/process_gemini.py [name ...]  (no names: all)

The game keeps its logic at 640x360 and renders at full window resolution (stretch
mode canvas_items, camera zoom 2), so art is authored at ART_SCALE texels per world
unit and drawn with nearest filtering: every texel stays a crisp square pixel.
Gemini paints "pixels" 4-5 image pixels wide; everything is reduced back to that
grid and to a limited palette so it reads as true pixel art.

Sprite sheets: the flat dark background is keyed out (flood fill from the borders,
so dark pixels inside a character survive), poses are split on empty columns,
scaled to a target height and packed into a strip of equal cells with a shared
bottom-centre anchor. Backgrounds are cover-cropped to 1920x1080.
The manifest at the bottom says what each source file becomes; scripts/art.gd
mirrors the output names and cell sizes.
"""

from __future__ import annotations

import json
import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageFilter, ImageOps
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "source" / "gemini"
OUT = ROOT / "assets" / "art"
ART_SCALE = 2

# Water painted in bg_ducts (UV boxes on the plate): the falling-water sprites are
# recoloured to it, so drops and streams read as the same water as the painting.
WATER_BOXES = [(0.352, 0.503, 0.377, 0.556), (0.244, 0.278, 0.256, 0.514)]  # gush, left trickle
# Falling water is foreground now, the same water as the pit: it takes the pit's tones.
PIT_BOXES = [(0.0, 0.0, 1.0, 1.0)]
# The pool on the ducts floor plus the lit gush above it: pit water takes these tones.
POOL_BOXES = [(0.2, 0.91, 0.44, 0.99), (0.56, 0.91, 0.8, 0.99), (0.352, 0.503, 0.377, 0.556)]


# name: (source file, kind, options)
MANIFEST = {
    # Characters are baked at their on-screen size (hitbox x 1.25) so they draw at
    # scale 1: a fractional draw scale makes texels 2 or 3 px wide and they crawl.
    # give: pose 4's left hand rests on pose 3's knee in the painting (the fingertips reach y 782,
    # the knee's own tear starts at y 779 left of x 966).
    "hero": ("hero.png", "strip", {"frames": 8, "height": 41 * ART_SCALE, "give": [(948, 672, 1014, 772, 3), (955, 770, 966, 779, 3), (966, 770, 1000, 788, 3)]}),
    # Scaled by frame 7 (standing up again) so Elia keeps his height across sheets.
    "hero_jump": ("hero_jump.png", "strip", {"frames": 7, "height": 39 * ART_SCALE, "ref_frame": 6}),
    # Hit reactions, from "hero" as reference: flinch, knocked up, falling back, landed on a knee,
    # getting up, electrocuted, collapsing, lying. Scaled by the flinch against "hero"'s guard pose.
    "hero_hurt": ("hero_hurt.png", "strip", {"frames": 8, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # Hanging from the Filo d'oro. The stance painted beside it only sets the scale (hero_jump's last pose).
    "hero_hang": ("hero_hang.png", "strip", {"frames": 2, "height": 39 * ART_SCALE, "ref_frame": 0,
                                             "groups": {"hero_hang": (1, 2)}}),
    "hero_run": ("hero_run.png", "strip", {"frames": 8, "height": 40 * ART_SCALE, "per_frame_height": False}),
    "reject": ("reject.png", "strip", {"frames": 7, "height": 39 * ART_SCALE}),
    # The cuirass of the armoured one, painted on a 20-pixel grid: any other width blurs it.
    # Its blue is turned down to gunmetal.
    "plate": ("plate.png", "single", {"width": 20, "cold": 0.4, "light": 0.88}),
    # The armoured one ('R'): "reject" as it is in the game with "plate" on its chest. The same seven
    # poses painted in a cuirass (reject_armor.png) only say where it sits and what stays in front.
    "reject_armor": ("reject_armor.png", "worn", {"frames": 7, "height": 39 * ART_SCALE, "on": "reject", "piece": "plate"}),
    "warden": ("warden.png", "strip", {"frames": 6, "height": 28 * ART_SCALE, "per_frame_height": False}),
    # Scaled by the first walk frame: the raised lance of the wind-up stands above it.
    "washer": ("washer.png", "strip", {"frames": 7, "height": 42 * ART_SCALE, "ref_frame": 0}),
    # Knee-high to Elia, scaled by the sitting pose.
    "ward_cat": ("ward_cat.png", "strip", {"frames": 6, "height": 15 * ART_SCALE, "ref_frame": 0}),
    # Waist-high, scaled by the standing, sniffing pose.
    "hound": ("hound.png", "strip", {"frames": 6, "height": 21 * ART_SCALE, "ref_frame": 0}),
    # Chiodo, the companion (painted facing right): sitting, trot A, trot B, growling, leaping bite,
    # yelping. Scaled by the first trot step, as tall as the hound; his kintsugi seams kept gold.
    "dog": ("dog.png", "strip", {"frames": 6, "height": 21 * ART_SCALE, "ref_frame": 1, "gold": True}),
    # His second sheet, drawn from the first; the standing pose holds its head higher than the trot: standing, lying, lying
    # with eyes shut, sniffing, barking, recoiling.
    "dog_b": ("dog_b.png", "strip", {"frames": 6, "height": 25 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # His jump, drawn from the first: crouch, take-off, rising, apex, coming down, landing. Scaled by the trot of `dog`.
    "dog_jump": ("dog_jump.png", "strip", {"frames": 6, "height": 17 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # Second sheets of the plain enemies, drawn from the first (more idle, run, landing poses),
    # scaled like the first so the frames mix.
    "ward_cat_b": ("ward_cat_b.png", "strip", {"frames": 6, "height": 15 * ART_SCALE, "ref_frame": 0}),
    "hound_b": ("hound_b.png", "strip", {"frames": 6, "height": 21 * ART_SCALE, "ref_frame": 0}),
    "warden_b": ("warden_b.png", "strip", {"frames": 6, "height": 28 * ART_SCALE, "per_frame_height": False, "mirror": True}),
    "choir": ("choir.png", "strip", {"frames": 6, "height": 46 * ART_SCALE, "per_frame_height": False}),
    # Boss: scaled by the hunched idle pose, about 1.6x Elia; the raised fists stand above it.
    # The cat taking a blow: reeling, thrown, upside down, on the floor, broken open, switched off. Gemini would not work from
    # the first sheet, so it takes the first one's colours here.
    "ward_cat_c": ("ward_cat_c.png", "strip", {"frames": 6, "height": 17 * ART_SCALE, "ref_frame": 0, "colours_of": "ward_cat"}),
    "gorilla": ("gorilla.png", "strip", {"frames": 6, "height": 66 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # Its second sheet (breathing in, walk, roar, leap, the seams taking a blow, lying beaten), drawn from the first.
    "gorilla_b": ("gorilla_b.png", "strip", {"frames": 6, "height": 66 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # Beaten, drawn from the first: staggering, on its knees, down on its knuckles, sitting, sitting with eyes open, getting up.
    "gorilla_c": ("gorilla_c.png", "strip", {"frames": 6, "height": 78 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # The pistola a resina in Elia's hand (full, just fired, empty) and its shots: out of the nozzle, flying, opening on
    # what it hits, spread, dripping, loose drops.
    "resin_gun": ("resin_gun.png", "strip", {"frames": 3, "height": 10 * ART_SCALE, "ref_frame": 0}),
    "resin_fx": ("resin_fx.png", "strip", {"frames": 6, "height": 16 * ART_SCALE, "ref_frame": 2, "middle": True}),
    # Boss of the Centralino, hanging: scaled by the singing pose (no cables), about 1.85x Elia
    # (38 px at first, then 57: the author found both too small).
    "cantore": ("cantore.png", "strip", {"frames": 6, "height": 76 * ART_SCALE, "ref_frame": 2}),
    # Its second sheet (idle loop on the cables, tell, hit, lying beaten), drawn from the first.
    "cantore_b": ("cantore_b.png", "strip", {"frames": 6, "height": 76 * ART_SCALE, "ref_frame": 3}),
    # Boss of the Archivio Clinico, flying: scaled by the hovering pose, about 1.5x Elia with the arms.
    "custode": ("custode.png", "strip", {"frames": 6, "height": 60 * ART_SCALE, "ref_frame": 0}),
    # Its second sheet (hover, arms-up tell, pull-up, dazed, falling, wrecked), drawn from the first.
    "custode_b": ("custode_b.png", "strip", {"frames": 6, "height": 60 * ART_SCALE, "ref_frame": 0}),
    # Optional boss of the Serbatoi: scaled by the first walk pose, about 2x Elia.
    "lavandaio_capo": ("lavandaio_capo.png", "strip", {"frames": 6, "height": 80 * ART_SCALE, "ref_frame": 0, "shift_gold": 24}),
    # Its second sheet (idle, passing step, boot raised, kneeling and venting, collapsing, lying beaten).
    "lavandaio_capo_b": ("lavandaio_capo_b.png", "strip", {"frames": 6, "height": 80 * ART_SCALE, "ref_frame": 0, "shift_gold": 24}),
    # Boss of the Sala dei Moduli (Act IV): scaled by the standing pose, about 1.5x Elia.
    # A: standing, gliding step, light cone, stamp down, scalpel slash, hit.
    "archivista": ("archivista.png", "strip", {"frames": 6, "height": 62 * ART_SCALE, "ref_frame": 0}),
    # B: standing (head tilted), second step, lens warming, stamp raised, staggering, collapsed.
    "archivista_b": ("archivista_b.png", "strip", {"frames": 6, "height": 62 * ART_SCALE, "ref_frame": 0}),
    # C: two more gliding steps, leaning into the lens, pulling at the stuck stamp, the scalpel
    # reaching further, looking round.
    "archivista_c": ("archivista_c.png", "strip", {"frames": 6, "height": 62 * ART_SCALE, "ref_frame": 5}),
    # Boss of the Sala di Collaudo (Act IV): Elia's copy, his height in its fighting stance.
    # A: stance, run, dash with afterimage, punch, turrets firing, hit.
    "ultimo_modello": ("ultimo_modello.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # B: stance, second run, jump, fist drawn back, kneeling cracked, shattered.
    "ultimo_modello_b": ("ultimo_modello_b.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # Boss of the Camera di Calata (Act II), the Androide Modello 1: Elia's height standing.
    # A: standing, run, run, blade unfolding, lunge, hit.
    "android": ("android.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # B: standing, crouched to leap, in the air, blade stuck in the floor, blade drawn back, slash.
    "android_b": ("android_b.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # C: two strides, overreached, pulled by the wire, kneeling, lying. Scaled by the first
    # stride, as tall as sheet A's (79 texels where the standing pose is 82).
    "android_c": ("android_c.png", "strip", {"frames": 6, "height": 79, "ref_frame": 0}),
    # Its run cycle: passing, wide stride, passing, stride; scaled by the wide stride.
    "android_run": ("android_run.png", "strip", {"frames": 4, "height": 79, "ref_frame": 1}),
    # Final boss, Valli (Act V): a little taller than Elia standing, hands clasped.
    # A: standing, arms unfolding, scalpel sweep, resin spray, lunge, hit.
    "valli_boss": ("valli_boss.png", "strip", {"frames": 6, "height": 46 * ART_SCALE, "ref_frame": 0}),
    # B: standing, walking, crouched coiled (lunge tell), nozzle aimed (spray tell), staggered, kneeling.
    "valli_boss_b": ("valli_boss_b.png", "strip", {"frames": 6, "height": 46 * ART_SCALE, "ref_frame": 0}),
    # The last boss, Ettore Moretti, in his office: three bodies, one sheet each, painted with
    # ElevenLabs (raw/kintsugi_eleven_moretti_*.png) and laid out here in one row, facing left.
    # The man, a little taller than Elia: standing, walking, blade drawn back, thrust, pointing, torn.
    "moretti_uomo": ("moretti_uomo.png", "strip", {"frames": 6, "height": 45 * ART_SCALE, "ref_frame": 0}),
    # The model: stance, run, crouched, in the air, dash, staggered (gold in the chest), second run.
    "moretti_modello": ("moretti_modello.png", "strip", {"frames": 7, "height": 44 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # Every version at once, about 2x Elia: standing, fists raised, fists down, sweeping arm,
    # on one knee with the gold bare, a heap.
    "moretti_versioni": ("moretti_versioni.png", "strip", {"frames": 6, "height": 84 * ART_SCALE, "ref_frame": 0, "gold": True}),
    # Brando (Soggetto 13), a head taller than Elia, painted facing right: standing, walking,
    # crouched over a charge, looking back.
    "brando": ("saboteur.png", "strip", {"frames": 4, "height": 50 * ART_SCALE, "ref_frame": 0}),
    # Secret boss Eco-0, Elia's resin double: his height, scaled by its swaying idle.
    # A: idle, run, jump, punch, dash dripping, hit. B: idle, second run, falling, punch drawn back,
    # melting to its knees, a puddle with shards.
    "eco_zero": ("eco_zero.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    "eco_zero_b": ("eco_zero_b.png", "strip", {"frames": 6, "height": 41 * ART_SCALE, "ref_frame": 0}),
    # The Centralino's floor sockets: lit, lit dim, just cut (sparks), dead. Scaled by the tallest (stub up): 26 px.
    # The Cantore's choir mouths, shut to screaming, three-quarter view turned right (the
    # front view tried first is raw/cantore_mouth_front.png): scaled by the widest open one (20 px tall),
    # centred on one row (middle) so they open about their middle as they fly.
    "cantore_mouth": ("cantore_mouth.png", "strip", {"frames": 5, "height": 20 * ART_SCALE, "per_frame_height": False,
                                                      "middle": True}),
    "cantore_socket": ("cantore_socket.png", "strip", {"frames": 4, "height": 26 * ART_SCALE, "per_frame_height": False}),
    "props": ("props.png", "items", {"names": ["cradle", "altar", "terminal", "barrier", "fragments"],
                                     "heights": {"cradle": 30, "altar": 40, "terminal": 38,
                                                 "barrier": 48, "fragment": 14}}),
    "ui_icons": ("ui_icons.png", "items", {"names": ["ui_brain", "ui_overdrive", "ui_dash", "ui_fragment"],
                                           "heights": {"ui_brain": 17, "ui_overdrive": 9, "ui_dash": 8, "ui_fragment": 9}}),
    # The Lavandai's acid: the spat glob, the puddle it leaves, the Capo's jet (a segment
    # repeated along it) and the wave his stomp sends along the floor (front on the right).
    "fx_acid": ("fx_acid.png", "items", {"names": ["acid_glob", "acid_puddle", "acid_beam", "acid_wave"],
                                         "heights": {"acid_glob": 5, "acid_puddle": 4, "acid_beam": 5,
                                                     "acid_wave": 10}}),
    # The Filo d'oro and pistola a resina slots, drawn from "ui_icons" as reference.
    "ui_icons_b": ("ui_icons_b.png", "items", {"names": ["ui_grapple", "ui_resin"],
                                               "heights": {"ui_grapple": 9, "ui_resin": 9}}),
    # The Guanto d'acido, Sintonizzatore di soglia and Innesco di trincea slots.
    "ui_icons_c": ("ui_icons_c.png", "items", {"names": ["ui_glove", "ui_tuner", "ui_trench"],
                                               "heights": {"ui_glove": 9, "ui_tuner": 9, "ui_trench": 8}}),
    # Standalone props drawn flat-bottomed, side-on; they replace the sheet's versions.
    "terminal": ("terminal.png", "single", {"height": 40 * ART_SCALE}),
    "pipes": ("pipes.png", "items", {"names": ["pipe_pour", "pipe_drip"],
                                     "heights": {"pipe_pour": 40, "pipe_drip": 30}}),
    "catwalk_strip": ("catwalk_strip.png", "single", {"height": 20 * ART_SCALE}),
    # One catwalk per wing, painted from catwalk_strip; room.gd measures each one (CATWALKS).
    "catwalk_serbatoi": ("catwalk_serbatoi.png", "single", {"height": 44}),  # plates 40 px; algae hang below
    "catwalk_serra": ("catwalk_serra.png", "single", {"height": 50}),  # plates 40 px; roots hang below
    "catwalk_centralino": ("catwalk_centralino.png", "single", {"height": 46}),  # plates 40 px; cables sag below
    "catwalk_rianimazione": ("catwalk_rianimazione.png", "single", {"height": 20 * ART_SCALE}),
    "catwalk_settori": ("catwalk_settori.png", "single", {"height": 20 * ART_SCALE}),
    "catwalk_bianco": ("catwalk_bianco.png", "single", {"height": 20 * ART_SCALE}),
    "terrain": ("terrain.png", "single", {"height": 64 * ART_SCALE}),
    # The wall the osteotomo breaks: two tiles wide, four tall; a lower one shows its top rows.
    "cracked_wall": ("cracked_wall.png", "single", {"width": 32 * ART_SCALE, "gold": True}),
    "pipe_elbow": ("pipe_elbow.png", "single", {"height": 44 * ART_SCALE}),
    "barrier_ends": ("barrier_ends.png", "items", {"names": ["barrier_floor", "barrier_ceiling"],
                                                   "heights": {"barrier_floor": 20, "barrier_ceiling": 19}}),
    "fragments": ("fragments.png", "strip", {"frames": 6, "height": 14 * ART_SCALE, "per_frame_height": False}),
    "memory": ("memory.png", "strip", {"frames": 6, "height": 14 * ART_SCALE, "per_frame_height": False}),
    "altar": ("altar.png", "single", {"height": 34 * ART_SCALE}),
    "cradle": ("cradle.png", "single", {"height": 34 * ART_SCALE}),
    # Chiodo's kennel in the Sfioratore; the polished floor he will not step on (4 tiles wide).
    "kennel": ("kennel.png", "single", {"height": 40 * ART_SCALE}),
    "floor_polish": ("floor_polish.png", "single", {"width": 64 * ART_SCALE}),
    # Pistola a resina: the drop in flight (facing right), the hardened step (the wall on its
    # right), the splat that glues a foe.
    "resin": ("resin.png", "items", {"names": ["resin_drop", "resin_step", "resin_glue"],
                                     "heights": {"resin_drop": 6, "resin_step": 8, "resin_glue": 6}}),
    # Boss-room shutter, as tall as a doorway (3 tiles): lamp lit, lamp off.
    "shutter": ("shutter.png", "strip", {"frames": 2, "height": 48 * ART_SCALE, "per_frame_height": False}),
    # Flood valve: the handwheel at 0, 30, 60, 90 degrees (three spokes repeat every 120).
    "valve": ("valve.png", "strip", {"frames": 4, "height": 24 * ART_SCALE, "per_frame_height": False}),
    # The Filo d'oro's ring (dull, aimed at, held) and its rod. A first breastplate, too detailed
    # for its size, is wiped from the working copy (raw/kintsugi_gemini_wire_props.png has it).
    "wire_props": ("wire_props.png", "items", {"names": ["ring", "ring_aim", "ring_held", "ring_rod"],
                                               "heights": {"ring": 9, "ring_aim": 9, "ring_held": 9, "ring_rod": 42}}),
    # Three tiles wide, like every 'ggg' run in the layouts.
    "pontoon": ("pontoon.png", "single", {"width": 48 * ART_SCALE}),
    # Effects. fx_shock is painted on black and drawn additively.
    "fx_acid_jet": ("fx_acid_jet.png", "items", {"names": ["acid_jet_a", "acid_jet_b", "acid_jet_splash", "acid_jet_muzzle", "acid_jet_dribble"],
                                               "heights": {"acid_jet_a": 9, "acid_jet_b": 9, "acid_jet_splash": 26,
                                                           "acid_jet_muzzle": 14, "acid_jet_dribble": 10}}),
    "fx_archivista": ("fx_archivista.png", "items", {"names": ["arch_cone_a", "arch_cone_b", "arch_laser", "arch_spot_a", "arch_spot_b"],
                                                   "heights": {"arch_cone_a": 40, "arch_cone_b": 40, "arch_laser": 3,
                                                               "arch_spot_a": 14, "arch_spot_b": 14}}),
    # A shaft of the Soglia's filter, two frames, floor to ceiling (19 tiles). The pool of light at its
    # foot hid Chiodo: blacked out in the working copy.
    "fx_soglia": ("fx_soglia.png", "strip", {"frames": 2, "height": 308 * ART_SCALE, "per_frame_height": False}),
    "fx_shock": ("fx_shock.png", "strip", {"frames": 6, "height": 60 * ART_SCALE, "per_frame_height": False}),
    # Gorilla: impact growing (3), the shockwave's crest (2), the gold seams' flash; one scale, the impact 40 px tall.
    "fx_gorilla": ("fx_gorilla.png", "strip", {"frames": 6, "height": 40 * ART_SCALE, "per_frame_height": False}),
    # Cantore: two current columns, two floor ripples, a cut cable; one scale, the column 100 px. The painted
    # dotted warning (frame 3 of the raw sheet) is blacked out in the working copy: its dashes split apart.
    "fx_cantore": ("fx_cantore.png", "strip", {"frames": 5, "height": 100 * ART_SCALE, "per_frame_height": False,
                                               "groups": {"fx_cantore_column": (0, 2), "fx_cantore_wave": (2, 4),
                                                          "fx_cantore_cut": (4, 5)}}),
    "fx_pit": ("fx_pit.png", "bands", {"frames": 4, "height": 16 * ART_SCALE, "trim": 4}),
    "fx_arc": ("fx_arc.png", "strip", {"frames": 4, "height": 84 * ART_SCALE, "per_frame_height": False,
                                       "translucent": [(0.2, 0.45), (0.6, 0.72), (1.0, 0.92)]}),
    "fx_pour": ("fx_pour.png", "strip", {"frames": 4, "height": 68 * ART_SCALE, "per_frame_height": False}),
    "fx_water": ("fx_water.png", "strip", {"frames": 10, "height": 64 * ART_SCALE, "ref_frame": 0,
                                           "groups": {"fx_stream": (0, 4), "fx_splash": (4, 10)},
                                           "recolor": ("fx_pit", PIT_BOXES)}),
    "bg_lab": ("bg_lab.png", "background", {"glow": [(940, 20, 1279, 330)]}),
    "bg_ducts": ("bg_ducts.png", "background", {}),
    "bg_contain": ("bg_contain.png", "background", {"glow": [(20, 30, 370, 246), (930, 30, 1279, 246)]}),
    "bg_workshop": ("bg_workshop.png", "background", {"glow": [(880, 60, 1279, 420)]}),
    "bg_archive": ("bg_archive.png", "background", {}),
    # Serbatoi della Piena (Act II).
    "bg_sfioratore": ("bg_sfioratore.png", "background", {}),
    "bg_vasca": ("bg_vasca.png", "background", {}),
    "bg_pompe": ("bg_pompe.png", "background", {"glow": [(60, 60, 470, 340), (1050, 320, 1180, 400)]}),
    "bg_bonifica": ("bg_bonifica.png", "background", {"glow": [(960, 20, 1075, 140), (1075, 20, 1279, 340)]}),
    "bg_calata": ("bg_calata.png", "background", {}),
    "bg_scarti": ("bg_scarti.png", "background", {"glow": [(880, 60, 1279, 400)]}),
    "bg_galleria": ("bg_galleria.png", "background", {}),
    "bg_cisterna": ("bg_cisterna.png", "background", {}),
    "bg_camera_stagna": ("bg_camera_stagna.png", "background", {}),
    "bg_vivaio": ("bg_vivaio.png", "background", {}),
    "bg_colture": ("bg_colture.png", "background", {}),
    "bg_pozzo": ("bg_pozzo.png", "background", {}),
    "bg_recinto": ("bg_recinto.png", "background", {}),
    "bg_varco": ("bg_varco.png", "background", {}),
    "bg_corsia": ("bg_corsia.png", "background", {}),
    "bg_rianimazione": ("bg_rianimazione.png", "background", {}),
    "bg_settori": ("bg_settori.png", "background", {}),
    "bg_avamposto": ("bg_avamposto.png", "background", {"glow": [(560, 330, 960, 600)]}),
    "bg_sala_moduli": ("bg_sala_moduli.png", "background", {}),
    "bg_ascensore": ("bg_ascensore.png", "background", {"glow": [(50, 20, 460, 400), (560, 110, 1279, 400)]}),
    "bg_collaudo": ("bg_collaudo.png", "background", {}),
    "bg_atrio_bianco": ("bg_atrio_bianco.png", "background", {}),
    "bg_soglia": ("bg_soglia.png", "background", {}),
    "bg_sala_operatoria": ("bg_sala_operatoria.png", "background", {}),
    "bg_direzione": ("bg_direzione.png", "background", {}),
    "bg_dorsale": ("bg_dorsale.png", "background", {}),
    "bg_smistamento": ("bg_smistamento.png", "background", {}),
    "bg_studio_valli": ("bg_studio_valli.png", "background", {}),
    "bg_centralino": ("bg_centralino.png", "background", {}),
    "bg_linee": ("bg_linee.png", "background", {}),
    "bg_quadro": ("bg_quadro.png", "background", {"glow": [(0, 20, 230, 270), (1050, 20, 1279, 270)]}),
    "title": ("title.png", "background", {}),
    "intro": ("intro.png", "background", {}),
    # Moretti's office, after the Modello 1: the "_off" one has Elia's monitor dead. After its card.
    "owner_office": ("owner_office.png", "card", {"colors": 96, "hue": 2.3}),  # the gold cracks, the green terminal, skin
    "owner_office_off": ("owner_office_off.png", "empty_card", {"of": "owner_office"}),
    # What the endings remember, in order: the gift, the false signatures, the sluice, the cup,
    # the knocks on the glass, the collapse.
    "past_shop": ("past_shop.png", "card", {}),
    "past_signatures": ("past_signatures.png", "card", {}),
    "past_sluice": ("past_sluice.png", "card", {}),
    "past_cup": ("past_cup.png", "card", {}),
    "past_tanks": ("past_tanks.png", "card", {}),
    "past_collapse": ("past_collapse.png", "card", {}),
    # The same places with nobody left in them (the white ending). After their cards.
    "past_shop_empty": ("past_shop_empty.png", "empty_card", {"of": "past_shop"}),
    "past_signatures_empty": ("past_signatures_empty.png", "empty_card", {"of": "past_signatures"}),
    "past_sluice_empty": ("past_sluice_empty.png", "empty_card", {"of": "past_sluice"}),
    "past_cup_empty": ("past_cup_empty.png", "empty_card", {"of": "past_cup"}),
    "past_tanks_empty": ("past_tanks_empty.png", "empty_card", {"of": "past_tanks"}),
    "past_collapse_empty": ("past_collapse_empty.png", "empty_card", {"of": "past_collapse"}),
    # The endings' two cards (Ending): out of the Aurea, then the shop.
    "ending_gold_out": ("ending_gold_out.png", "card", {"hue": 3.0}),
    "ending_gold": ("ending_gold.png", "card", {"hue": 3.0}),
    "ending_white_out": ("ending_white_out.png", "card", {"hue": 3.0}),
    "ending_white": ("ending_white.png", "card", {"hue": 3.0}),
    "ending_crack_out": ("ending_crack_out.png", "card", {"hue": 3.0, "keep": ["#656946", "#56593b", "#474b2d", "#373a1d"]}),
    "ending_crack": ("ending_crack.png", "card", {"hue": 3.0, "keep": ["#5e6446", "#565b3e", "#494f35", "#373d27"]}),
}


def border_fill(passable: np.ndarray) -> np.ndarray:
    """Cells of `passable` connected to the image border (4-neighbour flood fill)."""
    h, w = passable.shape
    seen = np.zeros((h, w), bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if passable[y, x] and not seen[y, x]:
                seen[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if passable[y, x] and not seen[y, x]:
                seen[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for ny, nx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= ny < h and 0 <= nx < w and passable[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True
                q.append((ny, nx))
    return seen


def grow(mask: np.ndarray, r: int, value: bool) -> np.ndarray:
    """Dilate (value=True) or erode (value=False) by r pixels with a 3x3 step."""
    m = mask.copy()
    for _ in range(r):
        p = np.pad(m, 1, constant_values=not value)
        stack = [p[1 + dy:p.shape[0] - 1 + dy, 1 + dx:p.shape[1] - 1 + dx]
                 for dy in (-1, 0, 1) for dx in (-1, 0, 1)]
        m = np.logical_or.reduce(stack) if value else np.logical_and.reduce(stack)
    return m


def key_background(img: Image.Image, tol: float = 13.0, seal: int = 8) -> np.ndarray:
    """RGBA array with the border-connected background made transparent.

    Dark clothes are almost the background colour, so a plain flood fill leaks into
    them through gaps in the outline. The silhouette is closed by `seal` pixels
    (about two painted pixels) before the outside is flood-filled, and the original
    flood only decides the edge pixels the closing added.
    """
    a = np.asarray(img.convert("RGBA")).astype(np.int16)
    corners = np.concatenate([a[:8, :8, :3].reshape(-1, 3), a[:8, -8:, :3].reshape(-1, 3),
                              a[-8:, :8, :3].reshape(-1, 3), a[-8:, -8:, :3].reshape(-1, 3)])
    bg = np.median(corners, axis=0)
    if bg[0] > 180 and bg[2] > 180 and bg[1] < 90:
        return key_magenta(a)
    if bg.max() < 24:
        # Glowing effects painted on black: drawn additively in game, so black is
        # already "nothing"; only the dark haze around the glow is cut away.
        out = a.astype(np.uint8)
        out[:, :, 3] = np.where(a[:, :, :3].max(axis=2) > 34, 255, 0)
        return out
    close = np.sqrt(((a[:, :, :3] - bg) ** 2).sum(axis=2)) < tol
    outside = border_fill(close)
    figure = ~outside
    sealed = grow(grow(figure, seal, True), seal, False)
    outside_sealed = border_fill(~sealed)
    # Keep everything inside the sealed silhouette; on its rim keep only real figure pixels.
    rim = grow(sealed, 1, False) ^ sealed
    keep = ~outside_sealed & ~(rim & outside)
    out = a.astype(np.uint8)
    out[~keep, 3] = 0
    return out


def key_magenta(a: np.ndarray) -> np.ndarray:
    """Chroma key for sheets painted on #FF00FF: no colour in the art is near it,
    so every magenta-dominant pixel goes, including the pink fringe on the edges."""
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    magenta = (r - g > 70) & (b - g > 70) & (np.abs(r - b) < 90)
    out = a.astype(np.uint8)
    out[magenta, 3] = 0
    # Despill: edge pixels tinted by the backdrop lose the pink cast.
    edge = grow(magenta, 2, True) & ~magenta
    pink = edge & (r > g + 25) & (b > g + 25)
    out[pink, 0] = np.minimum(r[pink], g[pink] + 20).astype(np.uint8)
    out[pink, 2] = np.minimum(b[pink], g[pink] + 20).astype(np.uint8)
    # The painter tints shadows with the backdrop: pull any magenta cast back to neutral.
    cast = np.clip(np.minimum(out[:, :, 0], out[:, :, 2]).astype(np.int16) - out[:, :, 1], 0, None)
    out[:, :, 0] = np.clip(out[:, :, 0] - cast * 0.85, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip(out[:, :, 2] - cast * 0.85, 0, 255).astype(np.uint8)
    return out


def split_columns(rgba: np.ndarray, count: int) -> list[tuple[int, int]]:
    """Split into `count` horizontal spans separated by the widest empty gaps."""
    occ = (rgba[:, :, 3] > 0).sum(axis=0) > 1
    spans, start = [], None
    for x, v in enumerate(occ):
        if v and start is None:
            start = x
        elif not v and start is not None:
            spans.append([start, x])
            start = None
    if start is not None:
        spans.append([start, len(occ)])
    spans = [s for s in spans if s[1] - s[0] > 3]  # drop stray specks
    # Merge across the smallest gaps until the expected number of poses remains.
    while len(spans) > count:
        gaps = [spans[i + 1][0] - spans[i][1] for i in range(len(spans) - 1)]
        i = int(np.argmin(gaps))
        spans[i] = [spans[i][0], spans[i + 1][1]]
        del spans[i + 1]
    # Poses that touch: cut the widest span at its thinnest column (middle half only).
    counts = (rgba[:, :, 3] > 0).sum(axis=0)
    while len(spans) < count:
        i = max(range(len(spans)), key=lambda j: spans[j][1] - spans[j][0])
        a, b = spans[i]
        q = (b - a) // 4
        cut = a + q + int(np.argmin(counts[a + q:b - q]))
        spans[i:i + 1] = [[a, cut], [cut, b]]
    return [tuple(s) for s in spans]


def split_figures(rgba: np.ndarray, count: int, give=()) -> list[np.ndarray]:
    """Separate poses as connected shapes, not columns: a punch can reach into the
    next pose's columns without touching it. The `count` largest shapes are the
    bodies; every smaller piece (a loose fist, a boot tip) joins the body whose
    bounding box is nearest. Returns one RGBA crop per pose, left to right."""
    solid = rgba[:, :, 3] > 0
    labels, n = ndimage.label(solid, structure=np.ones((3, 3)))
    if n < count:
        return [crop_alpha(rgba[:, a:b]) for a, b in split_columns(rgba, count)]
    # Two poses that touch form one shape twice as wide as the others. A straight
    # cut would slice a limb and hand it to the wrong pose, so erode the shape until
    # it falls apart into two bodies, then grow each body back through the shape:
    # every pixel returns to the body it is connected to.
    for _ in range(count):
        sizes = ndimage.sum(solid, labels, range(1, n + 1))
        boxes = ndimage.find_objects(labels)
        top = np.argsort(sizes)[::-1][:count]
        widths = np.array([boxes[i][1].stop - boxes[i][1].start for i in top])
        wide = int(np.argmax(widths))
        if widths[wide] < 1.6 * np.median(widths):
            break
        i = int(top[wide])
        ys, xs = boxes[i]
        region = labels[ys, xs] == i + 1
        seeds = None
        for r in range(1, 40):
            core, k = ndimage.label(ndimage.binary_erosion(region, iterations=r))
            if k >= 2:
                cs = ndimage.sum(core > 0, core, range(1, k + 1))
                big = np.argsort(cs)[::-1][:2]
                if cs[big[1]] > 0.15 * cs[big[0]]:
                    seeds = np.where(core == big[0] + 1, 1, np.where(core == big[1] + 1, 2, 0))
                    break
        if seeds is None:
            break
        owner = seeds.copy()
        while True:
            grown = ndimage.grey_dilation(owner, size=(3, 3))
            fill = region & (owner == 0) & (grown > 0)
            if not fill.any():
                break
            owner[fill] = grown[fill]
        n += 1
        sub = labels[ys, xs]
        sub[region & (owner == 2)] = n
    sizes = ndimage.sum(solid, labels, range(1, n + 1))
    boxes = ndimage.find_objects(labels)
    order = np.argsort(sizes)[::-1]
    bodies = sorted(order[:count], key=lambda i: boxes[i][1].start)
    owner = {int(b): k for k, b in enumerate(bodies)}
    # `give`: (x0, y0, x1, y1, pose) boxes of the source whose skin pixels belong to
    # `pose`, where two poses overlap and no split can tell (a hand on a knee).
    for x0, y0, x1, y1, k in give:
        box = np.zeros_like(solid)
        box[y0:y1, x0:x1] = True
        r, g, b = (rgba[:, :, c].astype(int) for c in range(3))
        # Skin and its warm brown outline; the trousers under it are grey.
        skin = (((r > 140) & (r > g + 15) & (g > b)) | ((r > g + 8) & (r > b + 8))) & solid & box
        labels[skin] = bodies[k] + 1
    # A loose piece joins the body whose pixels are nearest, not whose box is: a
    # hand reaching back can sit inside the previous pose's box (hero.png 3 and 4).
    dist = [ndimage.distance_transform_edt(labels != b + 1) for b in bodies]
    for i in order[count:]:
        if sizes[i] < 6:
            continue  # speck
        piece = labels == i + 1
        owner[int(i)] = int(np.argmin([d[piece].min() for d in dist]))
    poses = []
    for k in range(count):
        ids = [i + 1 for i, o in owner.items() if o == k]
        mask = np.isin(labels, ids)
        part = rgba.copy()
        part[~mask, 3] = 0
        poses.append(crop_alpha(part))
    return poses


def crop_alpha(rgba: np.ndarray) -> np.ndarray:
    ys, xs = np.nonzero(rgba[:, :, 3])
    return rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def scale_to(arr: np.ndarray, factor: float) -> Image.Image:
    """BOX downscale to the texel grid with hard alpha. Colours are left for the
    caller to quantize, so all frames of a sheet can share one palette."""
    img = Image.fromarray(arr, "RGBA")
    w, h = max(1, round(img.width * factor)), max(1, round(img.height * factor))
    s = np.asarray(img.resize((w, h), Image.BOX)).copy()
    solid = s[:, :, 3] > 110
    # Orphan texels (fewer than 2 solid neighbours) read as dirt when the sprite moves;
    # pinholes (4 solid neighbours) read as flicker.
    pad = np.pad(solid, 1)
    n4 = pad[:-2, 1:-1].astype(int) + pad[2:, 1:-1] + pad[1:-1, :-2] + pad[1:-1, 2:]
    n8 = n4 + pad[:-2, :-2] + pad[:-2, 2:] + pad[2:, :-2] + pad[2:, 2:]
    solid &= n8 >= 2
    holes = ~solid & (n4 == 4)
    if holes.any():
        blur = np.asarray(Image.fromarray(s).filter(__import__("PIL.ImageFilter", fromlist=["x"]).BoxBlur(1)))
        s[holes, :3] = blur[holes, :3]
        solid |= holes
    s[:, :, 3] = np.where(solid, 255, 0)
    return Image.fromarray(s, "RGBA")


def shared_palette(frames: list[Image.Image], colors: int = 64) -> list[Image.Image]:
    """Quantize every frame with one palette so colours don't shift between frames."""
    strip = Image.new("RGB", (sum(f.width for f in frames), max(f.height for f in frames)))
    x = 0
    for f in frames:
        strip.paste(f.convert("RGB"), (x, 0), f)
        x += f.width
    pal = strip.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    out = []
    for f in frames:
        q = f.convert("RGB").quantize(palette=pal, dither=Image.Dither.NONE).convert("RGBA")
        q.putalpha(f.getchannel("A"))
        out.append(q)
    return out


def quantize(rgb: np.ndarray, colors: int, accent_share: float = 0.3, min_chroma: int = 24) -> np.ndarray:
    """Limited palette, no dithering: flat clusters like hand-placed pixels.

    Median cut weighs colours by pixel count, so on a plate that is mostly grey
    wall the small saturated accents (monitor glow, lamps, rust, red LEDs) lose
    their own entries and turn grey. Saturated pixels are given at least
    `accent_share` of the weight when the palette is chosen; every pixel then
    takes its nearest palette colour."""
    flat = np.ascontiguousarray(rgb).reshape(-1, 3)
    chroma = flat.max(1).astype(np.int16) - flat.min(1)
    accent = flat[chroma >= min_chroma]
    sample = flat
    if len(accent):
        reps = round((accent_share * len(flat) - len(accent)) / ((1 - accent_share) * len(accent)))
        if reps > 0:
            sample = np.concatenate([flat, np.repeat(accent, reps, axis=0)])
    pal = Image.fromarray(sample[None], "RGB").quantize(
        colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pal_rgb = np.array(pal.getpalette()[:colors * 3], np.int32).reshape(-1, 3)
    out = np.empty_like(flat)
    step = 65536
    for i in range(0, len(flat), step):
        c = flat[i:i + step].astype(np.int32)
        out[i:i + step] = pal_rgb[((c[:, None, :] - pal_rgb[None]) ** 2).sum(2).argmin(1)]
    return out.reshape(rgb.shape)


def relight(rgb: np.ndarray, flat: np.ndarray, boxes: list, colors: int = 20) -> np.ndarray:
    """`flat` (rgb in a limited palette) with its lamps lit again: a bulb and its halo are too few
    texels to win entries of their own, and turn into a grey disc. In `boxes` (x0, y0, x1, y1),
    drawn wide round each halo, the tones worst served get `colors` more."""
    near = np.zeros(rgb.shape[:2], bool)
    for x0, y0, x1, y1 in boxes:
        near[y0:y1, x0:x1] = True
    want = rgb[near]
    lost = want[np.abs(want.astype(int) - flat[near]).max(1) > 16]
    pal = Image.fromarray(lost[None], "RGB").quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    more = np.array(pal.getpalette()[:colors * 3], np.uint8).reshape(-1, 3)
    pal = np.unique(np.concatenate([flat.reshape(-1, 3), more]), axis=0)
    out = flat.copy()
    out[near] = pal[nearest(oklab(want), oklab(pal))]
    return out


# Palette.GOLD and its shadow / GOLD_HOT: the kintsugi seams of anything repaired like Elia.
GOLD_RAMP = np.array([[0xa8, 0x74, 0x2a], [0xf2, 0xb8, 0x4b], [0xff, 0xe2, 0xa1]])


def force_gold(raw: list[Image.Image], frames: list[Image.Image]) -> list[Image.Image]:
    """Quantizing pulls painted gold toward orange-bronze and shares its few entries
    with dust, mouths and warm highlights. Pick the seams on the unquantized frames
    (`raw`), where gold is still a saturated yellow-orange, and snap only those texels
    of `frames` to the game's gold ramp by brightness rank (shared by all frames)."""
    masks, lums = [], []
    for r_img in raw:
        a = np.asarray(r_img.convert("RGBA")).astype(np.float32)
        c = a[:, :, :3]
        mx, mn = c.max(2), c.min(2)
        sat = (mx - mn) / np.maximum(mx, 1)
        r, g, b = c[:, :, 0], c[:, :, 1], c[:, :, 2]
        # Hue 25-60 degrees: green between blue and red, well clear of both.
        hue_ok = (r >= g) & (g - b >= 0.45 * (mx - mn))
        masks.append((a[:, :, 3] > 0) & (sat >= 0.5) & (mx >= 110) & hue_ok)
        lums.append(c @ np.array([0.3, 0.59, 0.11]))
    vals = np.sort(np.concatenate([l[m] for l, m in zip(lums, masks)]))
    if not len(vals):
        return frames
    lo, hi = vals[int(len(vals) * 0.3)], vals[int(len(vals) * 0.85)]
    out = []
    for f, m, l in zip(frames, masks, lums):
        a = np.asarray(f).copy()
        m &= a[:, :, 3] > 0
        tone = np.where(l <= lo, 0, np.where(l < hi, 1, 2))
        a[m, :3] = GOLD_RAMP[tone[m]]
        out.append(Image.fromarray(a, "RGBA"))
    return out


def shift_gold(frames: list[Image.Image], degrees: float) -> list[Image.Image]:
    """Turns the painted golds (hue 25-55 degrees, saturated) towards acid yellow-green:
    gold is the hero's and the repairs' colour only."""
    out = []
    for f in frames:
        a = np.array(f.convert("RGBA"))
        hsv = np.array(Image.fromarray(a[:, :, :3]).convert("HSV")).astype(np.int16)
        h = hsv[:, :, 0] * 360 / 255
        gold = (h >= 25) & (h <= 55) & (hsv[:, :, 1] > 70) & (a[:, :, 3] > 0)
        hsv[:, :, 0] = np.where(gold, (hsv[:, :, 0] + int(degrees * 255 / 360)) % 256, hsv[:, :, 0])
        rgb = np.array(Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB"))
        a[:, :, :3] = rgb
        out.append(Image.fromarray(a, "RGBA"))
    return out


def anchor_x(f: Image.Image) -> int:
    """Body centre: mass centroid of the solid texels. A bounding-box centre jumps
    whenever an arm reaches out; the centroid barely moves."""
    al = np.asarray(f.getchannel("A")) > 0
    xs = np.nonzero(al)[1]
    return int(round(xs.mean())) if len(xs) else f.width // 2


def pack(frames: list[Image.Image], anchored: bool = False, middle: bool = False) -> tuple[Image.Image, int, int]:
    """middle: frames centred on the cell's middle row instead of standing on its bottom."""
    ch = max(f.height for f in frames) + 1
    if anchored:
        ax = [anchor_x(f) for f in frames]
        half = max(max(a for a in ax), max(f.width - a for f, a in zip(frames, ax))) + 1
        cw = half * 2
        xs = [half - a for a in ax]
    else:
        cw = max(f.width for f in frames) + 2
        xs = [(cw - f.width) // 2 for f in frames]
    sheet = Image.new("RGBA", (cw * len(frames), ch), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        sheet.alpha_composite(f, (i * cw + xs[i], (ch - f.height) // 2 if middle else ch - f.height))
    return sheet, cw, ch


def make_strip(name: str, src: Image.Image, opts: dict) -> dict:
    rgba = key_background(src)
    poses = split_figures(rgba, opts["frames"], opts.get("give", ()))
    ref = max(p.shape[0] for p in poses) if opts.get("per_frame_height", True) is False \
        else poses[0].shape[0]
    if "ref_frame" in opts:
        ref = poses[opts["ref_frame"]].shape[0]
    factor = opts["height"] / ref
    raw = [scale_to(p, factor) for p in poses]
    frames = shared_palette(raw)
    if opts.get("gold"):
        frames = force_gold(raw, frames)
    if "colours_of" in opts:
        frames = dress(frames, OUT / f"{opts['colours_of']}.png")
    if "shift_gold" in opts:
        frames = shift_gold(frames, opts["shift_gold"])
    if "groups" in opts:
        # One painting, several sheets at the same scale (e.g. streams + splashes).
        info = {}
        ramp = painted_ramp(*opts["recolor"]) if "recolor" in opts else None
        if ramp is not None:
            frames = [recolor(f, ramp) for f in frames]
        for out, (i0, i1) in opts["groups"].items():
            sheet, cw, ch = pack(frames[i0:i1], anchored=True)
            sheet.save(OUT / f"{out}.png")
            info[out] = {"cell": [cw, ch], "frames": i1 - i0}
        return info
    if opts.get("mirror"):  # Gemini painted it facing the other way: each pose turned round
        frames = [ImageOps.mirror(f) for f in frames]
    sheet, cw, ch = pack(frames, anchored=True, middle=opts.get("middle", False))
    sheet.save(OUT / f"{name}.png")
    return {"cell": [cw, ch], "frames": opts["frames"]}


def make_items(src: Image.Image, opts: dict) -> dict:
    rgba = key_background(src)
    names = opts["names"]
    info = {}
    for nm, (a, b) in zip(names, split_columns(rgba, len(names))):
        if nm == "fragments":
            # The shards touch each other: cut the block into 4 equal columns.
            step = (b - a) / 4
            parts = [crop_alpha(rgba[:, round(a + i * step):round(a + (i + 1) * step)]) for i in range(4)]
            k = opts["heights"]["fragment"] * ART_SCALE / max(p.shape[0] for p in parts)
            sheet, cw, ch = pack(shared_palette([scale_to(p, k) for p in parts]))
            sheet.save(OUT / "fragments.png")
            info[nm] = {"cell": [cw, ch], "frames": 4}
            continue
        part = crop_alpha(rgba[:, a:b])
        img = shared_palette([scale_to(part, opts["heights"][nm] * ART_SCALE / part.shape[0])])[0]
        img.save(OUT / f"{nm}.png")
        info[nm] = [img.width, img.height]
    return info


def make_single(name: str, src: Image.Image, opts: dict) -> dict:
    """One prop: the largest shape plus anything near it (cables), specks dropped,
    trimmed so its lowest solid row is the bottom edge it stands on."""
    rgba = key_background(src)
    part = split_figures(rgba, 1)[0]
    # "width" instead of "height" for props whose width is fixed by the level grid.
    k = opts["width"] / part.shape[1] if "width" in opts else opts["height"] / part.shape[0]
    raw = [scale_to(part, k)]
    img = shared_palette(raw)[0]
    if opts.get("gold"):
        img = force_gold(raw, [img])[0]
    if "cold" in opts:
        a = np.asarray(img).astype(np.float32)
        lum = (a[:, :, :3] @ np.array([0.3, 0.59, 0.11], np.float32))[:, :, None]
        calm = (lum + (a[:, :, :3] - lum) * opts["cold"]) * opts["light"]
        a[:, :, :3] = np.where(a[:, :, 2:3] > a[:, :, :1], calm, a[:, :, :3])
        img = Image.fromarray(a.round().astype(np.uint8))
    img = img.crop(img.getbbox())
    img.save(OUT / f"{name}.png")
    return [img.width, img.height]


def dress(frames: list[Image.Image], like: Path, tones: int = 14) -> list[Image.Image]:
    """The frames in the colours of another sprite: by brightness, dark for dark; what is red stays red."""
    def split(a):
        c = a[a[:, :, 3] > 0][:, :3].astype(np.float32)
        red = c[:, 0] > 1.7 * np.maximum(c[:, 1], 24)
        return c, red, c @ np.array([0.3, 0.59, 0.11], np.float32)
    c, red, lum = split(np.asarray(Image.open(like).convert("RGBA")))
    ramp = [np.array([np.median(k, axis=0) for k in np.array_split(c[m][np.argsort(lum[m])], n)])
            for m, n in ((~red, tones), (red, 3))]
    sets = [split(np.asarray(f)) for f in frames]
    out = []
    for f, (_, red, lum) in zip(frames, sets):
        a = np.asarray(f).copy()
        rgb = np.zeros((len(lum), 3))
        for m, r, k in ((~red, ramp[0], 0), (red, ramp[1], 1)):
            every = np.sort(np.concatenate([s[2][s[1] if k else ~s[1]] for s in sets]))
            rank = np.searchsorted(every, lum[m]) / max(len(every), 1)
            rgb[m] = r[np.clip((rank * len(r)).astype(int), 0, len(r) - 1)]
        a[a[:, :, 3] > 0, :3] = rgb.astype(np.uint8)
        out.append(Image.fromarray(a))
    return out


def make_worn(name: str, src: Image.Image, opts: dict) -> dict:
    """The strip `on` wearing the sprite `piece`: `src` is the same strip repainted with it on (cold
    steel), and tells pose by pose where it lies and what of the body stays in front of it."""
    poses = split_figures(key_background(src), opts["frames"])
    factor = opts["height"] / poses[0].shape[0]
    base = np.asarray(Image.open(OUT / f"{opts['on']}.png")).copy()
    piece = np.asarray(Image.open(OUT / f"{opts['piece']}.png"))
    ph, pw = piece.shape[:2]
    cw = base.shape[1] // opts["frames"]
    for i, pose in enumerate(poses):
        cell = base[:, i * cw:(i + 1) * cw]
        c = pose[:, :, :3].astype(np.int16)
        cold = (pose[:, :, 3] > 0) & (c[:, :, 2] - c[:, :, 0] > 12)
        blobs, _ = ndimage.label(ndimage.binary_closing(cold, iterations=2))
        steel = blobs == np.argmax(np.bincount(blobs.ravel())[1:]) + 1
        steel = ndimage.binary_fill_holes(ndimage.binary_closing(steel, iterations=5))
        steel = ndimage.binary_dilation(steel, iterations=3) & (pose[:, :, 3] > 0)
        # Where this pose lies in its cell: the shift that covers the plain figure best.
        solid = np.asarray(scale_to(pose, factor))[:, :, 3] > 0
        h, w = solid.shape
        y0, x0 = max(((y, x) for y in range(max(cell.shape[0] - h - 2, 0), cell.shape[0] - h + 1) for x in range(cw - w + 1)),
                     key=lambda at: (solid & (cell[at[0]:at[0] + h, at[1]:at[1] + w, 3] > 0)).sum())
        worn = np.zeros(cell.shape[:2], bool)
        worn[y0:y0 + h, x0:x0 + w] = np.asarray(Image.fromarray((steel * 255).astype(np.uint8)).resize((w, h), Image.BOX)) > 110
        # And the piece on the painted one, by its left and lower edges, where nothing covers it.
        ys, xs = np.nonzero(worn)
        top, left = ys.max() + 1 - ph, xs.min()
        here = np.s_[top:top + ph, left:left + pw]
        rows, cols = np.mgrid[:ph, :pw]
        bare = (rows > ph * 0.5) & (cols < pw * 0.6) | (rows > ph * 0.28) & (cols < pw * 0.2)
        seen = (worn[here] | bare) & (piece[:, :, 3] > 0)
        cell[here][seen] = piece[seen]
    Image.fromarray(base).save(OUT / f"{name}.png")
    return {"cell": [cw, base.shape[0]], "frames": opts["frames"]}


def painted_ramp(src: str, boxes, n: int = 5) -> np.ndarray | None:
    """n colours from dark to light, sampled inside `boxes` (UV) of an image: a
    processed sprite in OUT ("fx_*", only its opaque texels, evenly by brightness),
    or a painted plate in SRC/raw (only its brightest third, where the water is,
    plus two dark tones for outlines)."""
    sprite = src.startswith("fx_")
    path = (OUT if sprite else SRC / "raw") / f"{src}.png"
    if not path.exists():
        return None
    a = np.asarray(Image.open(path).convert("RGBA")).astype(np.float32)
    h, w = a.shape[:2]
    px = np.concatenate([a[int(y0 * h):int(y1 * h), int(x0 * w):int(x1 * w)].reshape(-1, 4)
                         for x0, y0, x1, y1 in boxes])
    px = px[px[:, 3] > 0][:, :3]
    px = px[np.argsort(px @ np.array([0.3, 0.59, 0.11]))]
    if sprite:
        chunks = np.array_split(px, n)
    else:
        chunks = np.array_split(px[: len(px) // 3], 2) + np.array_split(px[2 * len(px) // 3:], n - 2)
    return np.array([c.mean(axis=0) for c in chunks])


def recolor(img: Image.Image, ramp: np.ndarray) -> Image.Image:
    """Map each opaque texel by its brightness rank onto the ramp, then clean the
    clusters: a texel with no 4-neighbour of its own tone takes its neighbours' most
    common tone, so the result has solid shapes and no single-pixel speckle."""
    a = np.asarray(img).copy()
    solid = a[:, :, 3] > 0
    lum = a[:, :, :3].astype(np.float32) @ np.array([0.3, 0.59, 0.11])
    vals = np.sort(lum[solid])
    idx = np.full(solid.shape, -1)
    rank = np.searchsorted(vals, lum[solid]) / max(len(vals) - 1, 1)
    idx[solid] = np.clip((rank * len(ramp)).astype(int), 0, len(ramp) - 1)
    for _ in range(2):
        pad = np.pad(idx, 1, constant_values=-1)
        nb = np.stack([pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]])
        lonely = solid & ~(nb == idx).any(axis=0)
        for y, x in zip(*np.nonzero(lonely)):
            v = nb[:, y, x][nb[:, y, x] >= 0]
            if len(v):
                idx[y, x] = np.bincount(v).argmax()
    a[solid, :3] = ramp[idx[solid]].round().astype(np.uint8)
    return Image.fromarray(a, "RGBA")


def make_bands(name: str, src: Image.Image, opts: dict) -> dict:
    """Frames painted as horizontal strips stacked top to bottom (a tiling water
    surface): cut at the empty rows, crop all strips to one box, and pack them
    side by side like any other strip."""
    # The strips run off the image edges, so the corners can't be trusted to show
    # the backdrop: this kind is always painted on magenta.
    rgba = key_magenta(np.asarray(src.convert("RGBA")).astype(np.int16))
    rows = rgba[:, :, 3].max(axis=1) > 0
    spans, y = [], 0
    while y < len(rows):
        if rows[y]:
            y0 = y
            while y < len(rows) and rows[y]:
                y += 1
            if y - y0 > 8:
                spans.append((y0, y))
        y += 1
    spans = sorted(spans, key=lambda s: s[1] - s[0], reverse=True)[:opts["frames"]]
    spans.sort()
    cols = np.nonzero(rgba[:, :, 3].max(axis=0) > 0)[0]
    x0, x1 = cols.min() + opts.get("trim", 0), cols.max() + 1 - opts.get("trim", 0)
    h = max(b - a for a, b in spans)
    bands = []
    for a, _ in spans:
        band = rgba[a:a + h, x0:x1].copy()
        band[:, :, 3] = np.where(rgba[a:a + h, x0:x1, 3] > 0, 255, 0)
        bands.append(band)
    factor = opts["height"] / h
    frames = shared_palette([scale_to(b, factor) for b in bands])
    ramp = painted_ramp(*opts["recolor"]) if "recolor" in opts else None
    if ramp is not None:
        frames = [recolor(f, ramp) for f in frames]
    sheet, cw, ch = pack(frames)
    sheet.save(OUT / f"{name}.png")
    return {"cell": [cw, ch], "frames": len(frames)}


def make_background(name: str, src: Image.Image, opts: dict) -> dict:
    # 2 texels per world pixel, like the sprites: drawn at half scale in game.
    w, h = opts.get("size", (640 * ART_SCALE, 360 * ART_SCALE))
    img = src.convert("RGB")
    s = max(w / img.width, h / img.height)
    img = img.resize((round(img.width * s), round(img.height * s)), Image.BOX)
    x, y = (img.width - w) // 2, (img.height - h) // 2
    img = img.crop((x, y, x + w, y + h))
    if not opts.get("all_colors"):
        flat = quantize(np.asarray(img), 64)
        img = Image.fromarray(relight(np.asarray(img), flat, opts["glow"]) if "glow" in opts else flat)
    painted = SRC.parent / "plates" / f"{name}.png"
    if painted.exists():  # its things go back in scale before the game sees it
        img.save(painted)
        return {"size": [w, h], "then": f"tools/restage.py {name.removeprefix('bg_')}"}
    img.save(OUT / f"{name}.png")
    return {"size": [w, h]}


CARD = (640, 360)  # one texel per view pixel: on screen as big as the sprites' texels


def oklab(rgb: np.ndarray) -> np.ndarray:
    """Colours (N, 3) where equal distances look equally different."""
    c = rgb.astype(np.float64) / 255
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    lms = np.cbrt(c @ np.array([[0.41222147, 0.21190350, 0.08830246], [0.53633254, 0.68069955, 0.28171884],
                                [0.05144599, 0.10739696, 0.62997870]]))
    return lms @ np.array([[0.21045426, 1.97799850, 0.02590404], [0.79361779, -2.42859221, 0.78277177],
                           [-0.00407205, 0.45059371, -0.80867577]])


def nearest(points: np.ndarray, palette: np.ndarray) -> np.ndarray:
    out = np.empty(len(points), int)
    for i in range(0, len(points), 20000):
        out[i:i + 20000] = ((points[i:i + 20000, None] - palette[None]) ** 2).sum(2).argmin(1)
    return out


def card_rgb(src: Image.Image) -> np.ndarray:
    return np.asarray(ImageOps.fit(src.convert("RGB"), CARD, Image.BOX).filter(ImageFilter.UnsharpMask(1, 60, 0)))


def make_empty_card(name: str, src: Image.Image, opts: dict) -> dict:
    """The same card once its people are gone (the white ending). Only the places where they stood
    are taken from the new painting, in the first card's own colours: the rest cannot flicker."""
    full = np.asarray(Image.open(OUT / f"{opts['of']}.png").convert("RGB"))
    before = card_rgb(Image.open(SRC / MANIFEST[opts["of"]][0])).astype(np.float64)
    after = card_rgb(src)
    diff = np.abs(before - after).mean(2)
    gone = ndimage.gaussian_filter(diff, 2.0) > opts.get("least", 9.0)
    blobs, n = ndimage.label(ndimage.binary_closing(gone, iterations=3))
    sizes = ndimage.sum(np.ones_like(diff), blobs, range(1, n + 1))
    keep = np.isin(blobs, 1 + np.flatnonzero(sizes >= opts.get("blob", 60)))
    keep = ndimage.binary_dilation(ndimage.binary_fill_holes(keep), iterations=2)
    pal = np.unique(full.reshape(-1, 3), axis=0)
    idx = nearest(oklab(after.reshape(-1, 3)), oklab(pal)).reshape(diff.shape)
    Image.fromarray(np.where(keep[..., None], pal[idx], full)).save(OUT / f"{name}.png")
    return {"size": list(CARD), "changed": round(float(keep.mean()), 3)}


def make_card(name: str, src: Image.Image, opts: dict) -> dict:
    """A full-screen story card with people in it. The backgrounds' median cut turns skin and
    plaster to grey-green blotches; here the palette is picked by how different colours look
    (k-means in OKLab, hue counting more than light, saturated texels weighing more, so gold and
    skin keep entries of their own; a higher `hue` where a small coloured thing counts, as Elia's
    green jacket in the brown shop, and `keep` for colours too few to win an entry). Then the lone specks it leaves go to the colour around them."""
    w, h = CARD
    n = opts.get("colors", 64)
    rgb = card_rgb(src).reshape(-1, 3)
    lab = oklab(rgb)
    lab[:, 1:] *= opts.get("hue", 1.6)
    chroma = np.hypot(lab[:, 1], lab[:, 2])
    weight = 1 + 0.6 * chroma / max(chroma.mean(), 1e-9)
    rng = np.random.default_rng(1)  # the same card every time
    pal = lab[rng.choice(len(lab), 1)]
    dist = ((lab - pal[0]) ** 2).sum(1)
    for _ in range(n - 1):
        p = dist * weight
        pick = lab[rng.choice(len(lab), p=p / p.sum())]
        pal = np.vstack([pal, pick])
        dist = np.minimum(dist, ((lab - pick) ** 2).sum(1))
    for _ in range(14):
        idx = nearest(lab, pal)
        total = np.maximum(np.bincount(idx, weight, n), 1e-9)
        pal = np.stack([np.bincount(idx, weight * lab[:, c], n) / total for c in range(3)], 1)
    keep = np.array([ImageColor.getrgb(c) for c in opts.get("keep", [])], np.uint8).reshape(-1, 3)
    if len(keep):  # in place of the least used
        kept = oklab(keep)
        kept[:, 1:] *= opts.get("hue", 1.6)
        pal[np.argsort(np.bincount(nearest(lab, pal), minlength=n))[:len(keep)]] = kept
    idx = nearest(lab, pal)
    count = np.maximum(np.bincount(idx, minlength=n), 1)
    colors = np.stack([np.bincount(idx, rgb[:, c], n) / count for c in range(3)], 1).round().astype(np.uint8)
    grid = idx.reshape(h, w)
    for _ in range(2):
        pad = np.pad(grid, 1, mode="edge")
        around = np.stack([pad[y:y + h, x:x + w] for y in range(3) for x in range(3) if (y, x) != (1, 1)])
        votes = np.stack([(around == a).sum(0) for a in around])
        best = np.take_along_axis(around, votes.argmax(0)[None], 0)[0]
        close = np.sqrt(((pal[grid] - pal[best]) ** 2).sum(2)) < 0.09  # a spark or a glint stays
        grid = np.where(((around == grid).sum(0) <= 1) & (votes.max(0) >= 3) & close, best, grid)
    Image.fromarray(colors[grid]).save(OUT / f"{name}.png")
    return {"size": [w, h]}


def make_translucent(path: Path, alphas) -> None:
    """Water: by brightness rank of its opaque texels, the darkest part (the
    painted outline and deep body) lets the wall show through, the highlights
    stay solid. `alphas` = [(rank_upto, alpha), ...] from dark to light."""
    a = np.asarray(Image.open(path).convert("RGBA")).copy()
    op = a[:, :, 3] > 0
    lum = a[:, :, :3].astype(np.float32) @ np.array([0.3, 0.59, 0.11])
    vals = np.sort(lum[op])
    alpha = np.full(lum.shape, 255, np.uint8)
    lo = -1.0
    for upto, al in alphas:
        hi = vals[min(len(vals) - 1, int(upto * len(vals)))]
        alpha[(lum > lo) & (lum <= hi)] = int(al * 255)
        lo = hi
    a[:, :, 3] = np.where(op, alpha, 0)
    Image.fromarray(a, "RGBA").save(path)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    report = json.loads((OUT / "report.json").read_text()) if (OUT / "report.json").exists() else {}
    names = sys.argv[1:] or list(MANIFEST)
    for name in names:
        file, kind, opts = MANIFEST[name]
        path = SRC / file
        if not path.exists():
            print(f"skip   {name:12s} (missing {file})")
            continue
        src = Image.open(path)
        if kind == "strip":
            report[name] = make_strip(name, src, opts)
        elif kind == "worn":
            report[name] = make_worn(name, src, opts)
        elif kind == "items":
            report[name] = make_items(src, opts)
        elif kind == "bands":
            report[name] = make_bands(name, src, opts)
        elif kind == "single":
            report[name] = make_single(name, src, opts)
        elif kind == "card":
            report[name] = make_card(name, src, opts)
        elif kind == "empty_card":
            report[name] = make_empty_card(name, src, opts)
        else:
            report[name] = make_background(name, src, opts)
        if opts.get("translucent"):
            make_translucent(OUT / f"{name}.png", opts["translucent"])
        print(f"ok     {name:12s} {report[name]}")
    (OUT / "report.json").write_text(json.dumps(report, indent=1))


if __name__ == "__main__":
    main()
