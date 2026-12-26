"""What tools/restage.py shrinks, room by room, in plate texels. Elia is 82 tall; the floor
is at y 660 in the one-screen rooms."""


def rect(x0, y0, x1, y1):
    return ("poly", [(x0, y0), (x1, y0), (x1, y1), (x0, y1)])


def poly(*pts):
    return ("poly", list(pts))


def disc(cx, cy, r):
    return ("disc", (cx, cy, r))


def thing(*shapes, s, at, to=(), wall=(6, 6, 16, 18), cut=False, shade=True, anims=(), keep=False, sure=(), flat=False, peel=False):
    """at: the point of the thing that lands on each of `to` (itself if empty). wall: how far the
    rebuilt wall reaches past it (left, top, right, bottom), to take its painted shadow too.
    cut: find the outline inside the shapes instead of trusting them, but for the `sure` ones.
    peel: take the wall off the edge of a loose shape. keep: nothing is taken away. flat: each copy takes the light of where it lands."""
    return {"shapes": shapes, "s": s, "at": at, "to": to or (at,), "wall": wall, "cut": cut,
            "shade": shade, "anims": anims, "keep": keep, "sure": sure, "flat": flat, "peel": peel}


def pipe(src, dst):
    """A stretch of painted pipe or chain repeated to fill dst (x0, y0, x1, y1)."""
    return {"pipe": (src, dst)}


def stripes(box, period, edge, width, light, dark):
    """Hazard stripes leaning right in box: one ends at x = edge on its top row; colours picked in two rects."""
    return {"stripes": (box, period, edge, width, light, dark)}


def erase(*shapes, wall=(4, 4, 6, 6)):
    return {"erase": shapes, "wall": wall}


def borrow(room, *box):
    """What the thing hid, from a room where nothing stands before it."""
    return {"borrow": box, "room": room}


def line(width, *pts):
    return ("line", (width, list(pts)))


def lamp(y=0, s=0.58):
    """The caged lamp Gemini hung in the same corner of many rooms."""
    return [thing(poly((160, 58 + y), (188, 54 + y), (208, 62 + y), (208, 82 + y), (202, 88 + y), (202, 140 + y),
                       (190, 162 + y), (158, 162 + y), (146, 140 + y), (146, 74 + y)),
                  s=s, at=(174, 116 + y), wall=(12, 0, 12, 12), shade=False),
            pipe((166, 20, 184, 44), (166, 44 + y, 184, 84 + y))]


def neon(x0, x1, y0=37, y1=86, s=0.6, lit=False, anims=()):
    """A tube fixture hung from the ceiling by two rods; lit: the wall under it takes its light."""
    rods = [rect(x - 6, 0, x + 6, y0) for x in (x0 + 56, x1 - 56) if x < 1280]
    feet = [rect(x - 9, y0 - 7, x + 9, y0) for x in (x0 + 56, x1 - 56) if x < 1280]
    body = poly((x0 + 7, y0), (x1 - 7, y0), (x1 - 1, y0 + 10), (x1 - 11, y1), (x0 + 11, y1), (x0 + 1, y0 + 10))
    out = thing(*rods, *feet, body, s=s, at=((x0 + x1) / 2, 0), wall=(6, 0, 6, 14), shade=False, anims=anims)
    return {**out, "beam": (x0, x1, y1)} if lit else out


def stay(*shapes):
    """What hangs before something taken away."""
    return {"stay": shapes}


def tiled(x0, y0, x1, y1, anims=()):
    """A block of small repeated things at half size, four times in its own place."""
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    return thing(rect(x0, y0, x1, y1), s=0.5, at=(x0, y0), to=((x0, y0), (mx, y0), (x0, my), (mx, my)),
                 shade=False, keep=True, flat=True, anims=anims)


def ward(posts, curtains):
    """The curtain rail brought down from five metres to a bed's height, and what hangs on it."""
    drop = 330 - 143
    return [erase(rect(0, 134, 1279, 156), wall=(0, 2, 0, 4)),
            *[pipe((x - 7, 60, x + 7, 118), (x - 7, 118, x + 7, 326)) for x in posts],
            pipe((110, 136, 190, 152), (0, 136 + drop, 1280, 152 + drop)),
            *[thing(poly((x - 6, 134), (x + 38, 140), (x + 46, 180), (x + 44, 420), (x + 50, 664), (x - 8, 664), (x - 6, 420),
                         (x - 8, 170)), s=0.6, at=(x + 18, 143), to=((x + 18, 330),), cut=True, wall=(10, 6, 14, 10), anims=a)
              for x, a in curtains]]


BED = lambda x: thing(rect(x, 386, x + 172, 442), line(7, (x + 28, 440), (x + 30, 470), (x + 45, 488), (x + 60, 470), (x + 60, 440)),
                      line(7, (x + 48, 488), (x + 56, 530)), line(8, (x + 100, 440), (x + 102, 462)), line(5, (x + 126, 440), (x + 126, 452)),
                      line(9, (x + 147, 440), (x + 147, 496)), s=0.55, at=(x + 86, 410), to=((x + 86, 478),))
CAGE_R = thing(poly((1096, 84), (1138, 84), (1142, 110), (1136, 150), (1130, 174), (1108, 174), (1100, 150), (1090, 110)),
               s=0.65, at=(1118, 92), wall=(8, 3, 8, 12), shade=False)
FUSE = [thing(rect(366, 256, 428, 322), s=0.6, at=(402, 258), wall=(4, 2, 8, 10)),
        pipe((438, 264, 446, 304), (416, 264, 438, 304))]
SWITCH = thing(rect(848, 432, 882, 482), s=0.6, at=(865, 432), wall=(4, 0, 8, 8))
JUNCTION = [thing(rect(1114, 416, 1190, 494), s=0.6, at=(1151, 416), wall=(4, 0, 10, 6)),
            pipe((1130, 504, 1174, 540), (1130, 452, 1174, 517))]
def links(x, *tops, end=8):
    """The shapes of a chain from the ceiling: a rod, and the links seen from the front at these heights."""
    return [rect(x - 4, 0, x + 4, tops[-1] + end),
            *[poly((x - 5, y), (x + 5, y), (x + 9, y + 5), (x + 9, y + 18), (x + 5, y + 23), (x - 5, y + 23), (x - 9, y + 18), (x - 9, y + 5)) for y in tops]]


def chain(x, first, n):
    return thing(*links(x, *[first + 30 * i for i in range(n)]), s=0.6, at=(x, 0), wall=(14, 0, 8, 8), shade=False)


# The hook at the end of the chain at 451, in both rooms.
HOOK = [*links(451, 1, 30, 60, 88, end=32), disc(452, 128, 11),
        poly((448, 137), (456, 137), (456, 144), (450, 152), (446, 159), (448, 165), (454, 167), (458, 162), (458, 157), (465, 153), (466, 161),
             (462, 171), (453, 176), (442, 173), (436, 162), (438, 152), (446, 144))]
HOOKS = [chain(77, 7, 9), chain(117, 17, 5)]
BIG_LAMP = [thing(poly((1000, 146), (1036, 100), (1044, 84), (1066, 84), (1074, 100), (1112, 146), (1084, 166), (1078, 202),
                       (1032, 202), (1026, 166)), s=0.55, at=(1055, 160), wall=(10, 4, 10, 12), shade=False),
            pipe((1044, 4, 1066, 34), (1044, 80, 1066, 130))]
# The cables that hang before the chains, in both rooms of that wall.
CABLES = stay(line(11, (0, 82), (50, 78), (70, 75), (87, 70), (117, 57), (143, 42), (163, 27), (183, 5), (187, 0)),
              line(9, (135, 0), (130, 27), (122, 55), (110, 83), (92, 110), (78, 124), (62, 135), (40, 144)),
              line(11, (317, 0), (337, 20), (360, 40), (378, 52), (403, 59), (427, 62), (452, 60), (484, 53)),
              line(8, (383, 25), (400, 43), (417, 60), (447, 73), (462, 74), (486, 68)))
NICHES = ((332, 86, 496, 172), (100, 242, 264, 328), (100, 382, 264, 468), (558, 242, 720, 328), (558, 382, 720, 468),
          (1008, 86, 1172, 172))
BUBBLES = {1: (0.10312, 0.41667), 0: (0.32344, 0.2), 3: (0.5, 0.41667), 4: (0.46094, 0.61111), 5: (0.85156, 0.2)}
# Shelves of tissue: the tube over them, two boards.
RACKS = [thing(rect(x, y, x + 186, y + 246), s=0.55, at=(x + 93, y + 203), to=((x + 42, y + 203), (x + 146, y + 203)), cut=True, anims=a,
               sure=[rect(x + 2, y + b - 4, x + 183, y + b + 5) for b in (113, 203)]
               + [rect(x + c, y + 32, x + c + 10, y + 238) for c in (13, 165)])
         for x, y, a in ((90, 232, ()), (334, 84, [("anim_serra_tessuto_a", 0.30469, 0.24722, 5)]),
                         (546, 232, [("anim_serra_tessuto_b", 0.47344, 0.45833, 5), ("anim_serra_neon", 0.5, 0.34722, 7)]),
                         (762, 84, ()), (1004, 232, [("anim_serra_tessuto_c", 0.83281, 0.45833, 5)]))]


def phones():
    out = []
    more = {(1, 0): [("anim_centralino_spia", 0.09219, 0.36667, 8)], (10, 0): [("anim_centralino_spia", 0.525, 0.36667, 8)],
            (14, 0): [("anim_centralino_spia", 0.71719, 0.36667, 8)], (5, 1): [("anim_centralino_chiamata", 0.28437, 0.63889, 14)],
            (4, 1): [("anim_centralino_ricevitore_a", 0.23906, 0.70556, 10)],
            (6, 1): [("anim_centralino_ricevitore_b", 0.33437, 0.7, 10)]}
    for row, (y0, y1) in enumerate(((222, 364), (380, 516))):
        for i in range(20):
            x = 56 + 61.6 * i
            low = 30 if (i, row) in ((4, 1), (6, 1), (9, 1), (16, 1)) else 8 if (i, row) in ((2, 0), (13, 0)) else 0
            out.append(thing(rect(x - 6, y0, x + 7, y0 + 22), rect(x - 24, y0 + 18, x + 24, y0 + 88),
                             poly((x - 19, y0 + 88), (x + 14, y0 + 88), (x + 14, y1 + low), (x - 19, y1 + low)) if not low else
                             poly((x - 8, y0 + 88), (x + 14, y0 + 88), (x + 14, y1 + low), (x - 8, y1 + low)),
                             s=0.6, at=(x, y0), wall=(3, 0, 6, 6), shade=False, peel=True,
                             anims=more.get((i, row), ())))
    return out


def cam(mirror=0, wires=False, anims=()):
    """A camera on its bracket; mirror: the sum of an x and its mirror image's."""
    pts = [(140, 150), (152, 144), (190, 157), (191, 174), (178, 182), (166, 176), (158, 188), (150, 196), (132, 196), (132, 170), (141, 169)]
    f = lambda q: [(mirror - x, y) if mirror else (x, y) for x, y in q]
    more = [line(8, *f([(158, 188), (161, 212)]))] if wires else []
    return thing(poly(*f(pts)), *more, s=0.62, at=f([(140, 190)])[0], wall=(8, 2, 3, 2) if mirror else (4, 2, 8, 2), peel=True, shade=False, anims=anims)


def cabinet(shape, anims=(), low=18, right=12):
    """A box fed by a wire from above, two pipes on its left and two below: they reach it again."""
    return [erase(rect(333, 296, 356, 310), wall=(0, 0, 0, 0)), thing(*shape, s=0.55, at=(407, 300), wall=(6, 6, right, low), anims=anims),
            pipe((398, 207, 415, 217), (398, 217, 415, 263)),
            pipe((389, 364, 402, 372), (389, 316, 402, 374)), pipe((405, 364, 417, 372), (405, 316, 417, 374)),
            pipe((328, 281, 334, 294), (334, 281, 372, 294)), pipe((328, 300, 329, 312), (332, 300, 372, 312))]


# Kept things the rebuilt wall must not repeat.
AVOID = {
    "quadro": [rect(0, 0, 1279, 118), rect(110, 140, 372, 520), rect(910, 140, 1172, 520), rect(356, 60, 438, 480), rect(436, 376, 520, 470), rect(484, 226, 830, 520),
               rect(760, 60, 930, 480)],
    "centralino": [rect(40, 130, 1240, 490), rect(0, 40, 1279, 72)],
    "pozzo": [rect(60, 0, 1170, 420), rect(460, 340, 680, 640), rect(190, 0, 250, 719), rect(0, 390, 240, 440), rect(1000, 0, 1279, 100)],
    "smistamento": [rect(0, 190, 1279, 530)],
    "recinto": [rect(594, 388, 710, 478), rect(86, 232, 266, 520), rect(530, 230, 690, 490), rect(40, 30, 72, 420), rect(276, 30, 306, 350),
                rect(0, 30, 1279, 58)],
    "sfioratore": [rect(486, 90, 794, 334), rect(296, 0, 386, 719), rect(956, 0, 1010, 719), rect(160, 0, 190, 60)],
    "camera_stagna": [rect(270, 0, 312, 250), rect(0, 210, 300, 250), rect(0, 290, 160, 520), rect(340, 0, 880, 60), rect(484, 230, 880, 520), rect(610, 0, 670, 260), rect(934, 0, 986, 360),
                      rect(980, 0, 1279, 140), rect(780, 0, 880, 400), rect(296, 0, 340, 360), rect(0, 180, 1279, 220)],
    "rianimazione": [rect(480, 0, 1120, 178), rect(0, 40, 1279, 72), rect(456, 0, 486, 160)],
    "linee": [rect(0, 0, 1279, 70), rect(0, 204, 1279, 234), rect(0, 362, 1279, 402), rect(0, 0, 160, 200), rect(1100, 0, 1279, 200)],
    "corsia": [rect(40, 40, 82, 400), rect(560, 0, 602, 400), rect(456, 0, 486, 160), rect(1084, 0, 1114, 160), rect(0, 40, 1279, 110)],
    "workshop": [rect(60, 0, 450, 719), rect(470, 215, 550, 290), rect(340, 0, 600, 90), rect(590, 0, 616, 110), rect(610, 90, 920, 122), rect(896, 0, 936, 122), rect(850, 0, 1010, 95), rect(690, 0, 780, 50), rect(655, 0, 676, 190), rect(655, 160, 980, 192), rect(780, 0, 800, 150),
                 rect(950, 0, 980, 185), rect(820, 184, 890, 200), rect(860, 180, 900, 490), rect(1040, 40, 1279, 80),
                 rect(1160, 0, 1279, 719), rect(440, 460, 580, 520), rect(990, 80, 1120, 270)],
    "scarti": [rect(0, 0, 600, 96), rect(590, 0, 616, 110), rect(610, 90, 920, 122), rect(896, 0, 936, 122), rect(850, 0, 1010, 95), rect(690, 0, 780, 50), rect(200, 20, 335, 145), rect(20, 410, 120, 520), rect(270, 460, 390, 560), rect(1040, 40, 1279, 80), rect(1020, 170, 1279, 330)],
    "vasca": [rect(760, 200, 1000, 240), rect(0, 200, 114, 240), rect(1208, 200, 1279, 240), rect(150, 100, 730, 520)],
    "lab": [rect(700, 215, 810, 350), rect(380, 330, 560, 520), rect(780, 340, 850, 400), rect(0, 0, 190, 180), rect(310, 0, 560, 110), rect(340, 160, 860, 192), rect(390, 0, 426, 260), rect(486, 0, 530, 310),
            rect(780, 0, 1010, 230), rect(930, 190, 1040, 719), rect(850, 380, 940, 432), rect(60, 350, 372, 719), rect(570, 200, 710, 500),
            rect(0, 200, 140, 490), rect(1100, 160, 1279, 719), rect(340, 170, 370, 380), rect(226, 210, 280, 370), rect(1010, 0, 1040, 330)],
    "contain": [rect(0, 200, 140, 490), rect(250, 200, 390, 490), rect(570, 200, 710, 490), rect(890, 200, 1030, 490), rect(1100, 160, 1279, 719),
                rect(310, 0, 560, 110), rect(340, 160, 860, 192), rect(486, 0, 530, 310), rect(780, 0, 1010, 200), rect(0, 0, 200, 80),
                rect(380, 300, 440, 330), rect(1140, 0, 1175, 110)],
    "ducts": [rect(180, 0, 1110, 130), rect(180, 120, 400, 192), rect(340, 170, 372, 380), rect(790, 120, 1040, 719), rect(680, 90, 722, 540),
              rect(390, 160, 800, 188), rect(710, 230, 800, 340), rect(226, 260, 296, 360), rect(630, 280, 650, 330), rect(0, 340, 340, 420),
              rect(400, 340, 530, 470)],
    "archive": [rect(0, 90, 240, 216), rect(1000, 90, 1046, 300), rect(1030, 0, 1279, 200), rect(0, 0, 560, 170), rect(200, 380, 214, 520)],
    "varco": [rect(140, 170, 434, 422), rect(30, 0, 72, 719), rect(100, 0, 172, 520), rect(486, 0, 530, 318), rect(528, 90, 560, 212), rect(780, 0, 866, 160),
              rect(970, 0, 1020, 719)],
    "vivaio": [rect(284, 0, 330, 310), rect(40, 0, 72, 420), rect(950, 0, 1012, 400), rect(1020, 0, 1279, 100), rect(540, 80, 732, 216),
               rect(284, 360, 470, 520), rect(835, 395, 982, 512), rect(716, 360, 1010, 400), rect(160, 0, 190, 60)],
    "colture": [rect(280, 0, 310, 260), rect(280, 230, 550, 500), rect(480, 140, 570, 320), rect(516, 330, 780, 500), rect(740, 0, 942, 480),
                rect(890, 0, 1064, 500), rect(1196, 0, 1228, 440), rect(100, 320, 320, 495), rect(160, 0, 190, 60)],
    "pompe": [rect(0, 180, 1279, 250), rect(0, 0, 1279, 100), rect(1090, 0, 1140, 320), rect(56, 0, 80, 460), rect(1200, 0, 1226, 460), rect(796, 0, 828, 460), rect(452, 0, 484, 460)],
    "bonifica": [rect(1060, 180, 1279, 480), rect(960, 30, 1070, 200), rect(1200, 0, 1226, 480), rect(730, 280, 976, 480)],
    "calata": [rect(630, 0, 652, 410), rect(796, 0, 828, 460), rect(452, 0, 484, 460), rect(0, 200, 610, 320), rect(284, 40, 318, 280)],
    "dorsale": [rect(0, 0, 1279, 312), rect(184, 404, 612, 470), rect(706, 404, 1134, 460), rect(520, 260, 612, 440), rect(96, 260, 140, 390),
                rect(616, 260, 662, 390), rect(1136, 260, 1182, 390)],
}

# Walls so plain that each row can just go on across the hole.
PLAIN = ("sala_operatoria", "atrio_bianco", "settori", "avamposto", "ascensore", "sala_moduli")
# A clean piece of the same plaster.
PLASTER = {"scarti": ("workshop", (584, 250, 750, 312)), "workshop": ("workshop", (584, 250, 750, 312)), "ducts": ("workshop", (584, 250, 750, 312))}

# Windows, tanks, cloths: no guide to the light on the wall around them.
WINDOWS = [rect(480, 220, 1279, 342), rect(0, 220, 70, 340)]
UNLIT = {"settori": WINDOWS, "avamposto": [*WINDOWS, rect(884, 40, 1152, 390)],
         "lab": [rect(0, 200, 70, 490), rect(570, 200, 710, 490), rect(1210, 200, 1279, 490), rect(706, 222, 806, 345),
                 rect(388, 330, 538, 465), rect(0, 90, 80, 160), rect(1190, 480, 1279, 500), rect(1090, 430, 1210, 512)],
         "contain": [rect(0, 200, 70, 490), rect(570, 200, 710, 490), rect(1210, 200, 1279, 490)],
         "varco": [rect(140, 170, 434, 412)], "archive": [rect(640, 0, 960, 90)], "recinto": [rect(86, 232, 266, 520)]}

# Tiled walls: where the joints run (x, y). What is taken off these is filled a whole tile at a time.
JOINTS = {
    "archive": ([round(52 + 53.41 * i) for i in range(-1, 24)], [255, 307, 359, 412, 464, 517]),
    "lab": ([round(52 + 53.41 * i) for i in range(-1, 24)], [45, 99, 151, 203, 255, 307, 359, 412, 464, 517]),
    "vasca": ([40 * i - 1 for i in range(33)], [40 * i - 1 for i in range(1, 14)]),
}

# Rooms painted on the same wall, texel for texel: what one hides another shows (bare() in restage.py).
# For each room the walls to look at, in order; True: with this room's own GRID laid over.
TILED = ("linee", "quadro", "centralino", "dorsale", "corsia", "rianimazione")
CONCRETE = ("sfioratore", "pozzo", "varco", "vivaio", "camera_stagna", "colture", "smistamento")
TANK = ("pompe", "calata", "bonifica")
WALLS = {**{r: ((TILED, False), (CONCRETE, True)) for r in TILED},
         **{r: ((CONCRETE, False),) for r in (*CONCRETE, "recinto")},
         **{r: ((TANK, False),) for r in TANK},
         "studio_valli": ((CONCRETE, True),),
         "scarti": ((("workshop",), False),), "workshop": ((("scarti",), False),)}
# What only that room has: its switchboard's frame, its wainscot, its hazard stripes.
OWN = {"centralino": [rect(58, 140, 1224, 443)], "studio_valli": [rect(0, 512, 1279, 719)], "varco": [rect(0, 360, 1279, 444)]}
GRID = {**{r: ((40, 40), (0, 24, 1280, 516)) for r in TILED}, "studio_valli": ((40, 40), (0, 24, 1280, 512))}

# Plates painted on the same wall, less crowded.
DONORS = {
    "corsia": ("rianimazione", "linee"), "rianimazione": ("linee",), "linee": ("rianimazione",), "dorsale": ("rianimazione",),
    "recinto": ("sfioratore",), "vivaio": ("sfioratore",), "colture": ("camera_stagna", "sfioratore"), "varco": ("sfioratore",),
    "camera_stagna": ("sfioratore",), "sfioratore": ("recinto",),
}

SPEC = {
    "studio_valli": [
        thing(rect(88, 168, 362, 720), s=0.36, at=(225, 720), to=((112, 700), (212, 700), (312, 700)), wall=(8, 8, 20, 0)),
        thing(rect(434, 190, 590, 422), s=0.42, at=(512, 306), to=((486, 350),)),
        thing(rect(605, 234, 760, 467), s=0.42, at=(682, 350), to=((580, 358),)),
        thing(poly((805, 203), (838, 200), (872, 168), (876, 168), (914, 192), (941, 188), (953, 294), (817, 311)),
              s=0.45, at=(874, 172), to=((760, 312),), anims=[("anim_centralino_diploma", 0.68594, 0.33611, 6)]),
        thing(rect(798, 342, 972, 472), s=0.5, at=(885, 404), to=((880, 372),)),
        thing(poly((1056, 172), (1080, 166), (1098, 176), (1116, 228), (1100, 232), (1098, 246), (1072, 248), (1068, 232), (1053, 228)),
              s=0.7, at=(1084, 200), wall=(6, 4, 8, 6), shade=False),
        thing(poly((1040, 343), (1117, 343), (1118, 456), (1052, 458), (1052, 490), (1066, 496), (1068, 516), (1058, 522),
                   (1060, 552), (1074, 566), (1070, 586), (1050, 584), (1034, 540), (1036, 506), (1022, 494), (1022, 390), (1040, 380)),
              s=0.42, at=(1079, 400), to=((1079, 420),), anims=[("anim_centralino_cornetta", 0.825, 0.75, 10)]),
    ],
    "smistamento": [
        thing(disc(908, 117, 52), s=0.55, at=(908, 117), anims=[("anim_centralino_lancetta", 0.70469, 0.16389, 16)]),
        neon(234, 558, y0=38, lit=True, anims=[("anim_centralino_tubo", 0.375, 0.09444, 8)]),
    ],
    "recinto": [
        *lamp(),
        thing(poly((350, 250), (516, 250), (516, 340), (484, 400), (484, 446), (380, 446), (380, 400), (350, 340)),
              s=0.55, at=(431, 436), cut=True, sure=[rect(381, 408, 482, 420), rect(386, 418, 400, 445), rect(464, 418, 478, 445)], wall=(6, 6, 14, 20), anims=[("anim_serra_palma_a", 0.33906, 0.43333, 6)]),
        thing(poly((798, 264), (948, 264), (948, 350), (924, 400), (924, 446), (820, 446), (820, 400), (798, 340)),
              s=0.55, at=(872, 436), cut=True, sure=[rect(822, 408, 923, 420), rect(826, 418, 840, 445), rect(904, 418, 918, 445)], wall=(6, 6, 14, 20), anims=[("anim_serra_palma_b", 0.68125, 0.44722, 6)]),
    ],
    "scarti": [
        *HOOKS, CABLES, pipe((756, 92, 804, 118), (676, 92, 730, 118)), pipe((756, 92, 804, 118), (806, 92, 868, 118)),
        chain(178, 20, 5),
        thing(rect(360, 0, 398, 248), s=0.6, at=(379, 0), wall=(4, 0, 12, 10), cut=True),
        thing(poly((444, 172), (459, 172), (459, 225), (500, 248), (512, 300), (512, 396), (484, 396), (470, 380), (440, 364), (408, 330),
                   (404, 290), (410, 250), (444, 228)), s=0.6, at=(450, 0), peel=True, shade=False, wall=(14, 0, 16, 14), sure=HOOK,
              anims=[("anim_risveglio_busto", 454 / 1280, 286 / 720, 8)]),
        thing(poly((548, 148), (569, 148), (574, 160), (612, 185), (624, 250), (624, 362), (592, 362), (590, 325), (530, 325), (506, 250),
                   (506, 190), (543, 165)), s=0.6, at=(558, 0), peel=True, shade=False, wall=(14, 0, 16, 14),
              sure=[*links(558, 15, 44, 71, 100, end=34), disc(558, 142, 11)]),
        thing(poly((692, 146), (712, 146), (714, 178), (752, 200), (752, 250), (738, 292), (696, 324), (676, 300), (650, 268), (650, 208),
                   (688, 182)), s=0.6, at=(701, 0), peel=True, shade=False, wall=(14, 0, 16, 14), sure=links(702, 14, 43, 70, 100, 129, end=20)),
        thing(poly((822, 170), (848, 170), (852, 215), (892, 235), (898, 300), (896, 360), (872, 360), (866, 386), (818, 386), (790, 310),
                   (788, 240), (820, 220)), s=0.6, at=(836, 0), peel=True, shade=False, wall=(14, 0, 16, 14), sure=[*links(836, 14, 43, 70, 99, 127, end=34), disc(836, 163, 10)],
              anims=[("anim_risveglio_busto2", 842 / 1280, 266 / 720, 8)]),
        thing(rect(124, 262, 364, 510), rect(194, 510, 214, 532), s=0.55, at=(244, 474), wall=(6, 6, 16, 8), to=((178, 474), (312, 474)), cut=True,
              sure=[r for y in (322, 402, 474) for r in (rect(126, y - 6, 361, y + 6), rect(142, y, 154, y + 34), rect(330, y, 342, y + 34))],
              anims=[("anim_risveglio_dita", 212 / 1280, 330 / 720, 9)]),
        thing(poly((549, 394), (562, 368), (616, 368), (626, 344), (690, 342), (750, 350), (778, 372), (782, 394), (782, 409), (549, 409)),
              rect(565, 409, 580, 439), rect(757, 409, 772, 439), rect(582, 409, 690, 430), s=0.55, at=(666, 402), to=((600, 402), (732, 402)), peel=True, shade=False),
        thing(poly((627, 468), (640, 452), (670, 434), (762, 434), (770, 452), (775, 416), (796, 408), (848, 412), (848, 466), (859, 468), (859, 482), (627, 482)),
              rect(640, 482, 658, 511), rect(834, 482, 850, 511), s=0.55, at=(743, 474), to=((678, 474), (808, 474)), peel=True, shade=False),
        thing(rect(912, 332, 1120, 409), rect(927, 409, 946, 443), rect(1086, 409, 1105, 443), s=0.55, at=(1016, 402), to=((956, 402), (1076, 402)), peel=True, shade=False),
        *[thing(rect(*r), s=0.52, at=((r[0] + r[2]) / 2, r[3]), peel=True) for r in ((142, 188, 214, 262), (428, 418, 538, 492))],
        thing(poly((1165, 319), (1176, 305), (1190, 313), (1222, 302), (1231, 310), (1227, 320), (1230, 333), (1229, 381), (1172, 381),
                   (1166, 372)), s=0.52, at=(1199, 384)),
        thing(poly((1148, 433), (1149, 420), (1165, 410), (1175, 428), (1198, 430), (1208, 412), (1226, 416), (1230, 434), (1226, 487),
                   (1156, 487), (1150, 478)), s=0.52, at=(1189, 490)),
        # Their shadows on the wall.
        erase(rect(548, 342, 784, 442), rect(626, 412, 862, 514), rect(912, 332, 1122, 448)),
        *BIG_LAMP,
    ],
    "workshop": [
        *HOOKS, CABLES,
        thing(rect(360, 0, 398, 246), s=0.6, at=(379, 0), wall=(4, 0, 12, 10), cut=True,
              anims=[("anim_risveglio_gancio", 380 / 1280, 126 / 720, 8)]),
        thing(*HOOK, s=0.6, at=(452, 0), wall=(14, 0, 8, 8), shade=False,
              anims=[("anim_risveglio_gancio2", 452 / 1280, 122 / 720, 8)]),
        thing(rect(566, 314, 714, 404), s=0.62, at=(640, 359), anims=()),
        thing(rect(762, 145, 820, 208), s=0.6, at=(791, 176), wall=(2, 2, 2, 4), shade=False,
              anims=[("anim_risveglio_contatore", 790 / 1280, 166 / 720, 8)]),
        pipe((830, 158, 860, 188), (800, 158, 824, 188)), pipe((744, 162, 758, 188), (758, 162, 784, 188)),
        pipe((784, 100, 796, 130), (784, 142, 796, 164)),
        thing(rect(1164, 294, 1234, 386), s=0.6, at=(1198, 340), wall=(3, 3, 8, 4), shade=False),
        pipe((1180, 240, 1218, 280), (1180, 290, 1218, 320)), pipe((1180, 400, 1218, 440), (1180, 360, 1218, 392)),
        pipe((1246, 316, 1270, 360), (1214, 316, 1246, 360)),
        thing(rect(860, 433, 896, 482), s=0.6, at=(878, 433), wall=(4, 0, 8, 8)),
        thing(rect(962, 364, 1076, 418), s=0.68, at=(1018, 392), peel=True, shade=False),
        *BIG_LAMP,
    ],
    "lab": [
        thing(poly((108, 118), (150, 118), (172, 108), (180, 80), (208, 56), (240, 60), (306, 78), (314, 112), (288, 146), (200, 168),
                   (178, 150), (152, 160), (152, 180), (108, 180)), s=0.62, at=(130, 180), wall=(6, 6, 8, 6), shade=False),
        stay(poly((708, 297), (714, 290), (716, 280), (727, 266), (727, 328), (716, 306))),
        # The tanks, from five metres to a man and a half; the pipes run on to them.
        thing(rect(572, 200, 708, 490), s=0.6, at=(640, 488), anims=[("anim_risveglio_pelo", 642 / 1280, 290 / 720, 8)]),
        thing(rect(0, 200, 68, 490), s=0.6, at=(0, 488), wall=(0, 6, 4, 18)), thing(rect(1212, 200, 1280, 490), s=0.6, at=(1280, 488), wall=(4, 6, 0, 18)),
        *[pipe((100, y - 9, 102, y + 10), (38, y - 9, 78, y + 10)) for y in (325, 370, 408)],
        pipe((1186, 330, 1188, 350), (1206, 330, 1242, 350)),
        # The bricks laid bare behind the box and the tank: whole tiles again.
        erase(rect(1120, 413, 1212, 516), rect(1196, 352, 1212, 413),
              poly((163, 112), (165, 84), (204, 56), (240, 54), (300, 66), (300, 84), (200, 84)), wall=(0, 0, 0, 0)),
        CAGE_R, *FUSE, SWITCH, *JUNCTION,
    ],
    "contain": [
        thing(poly((146, 82), (186, 82), (190, 118), (182, 150), (174, 172), (150, 172), (142, 150), (136, 120)),
              s=0.65, at=(162, 90), wall=(8, 3, 8, 12), shade=False),
        # Behind the box: the window's frame, the stripes, the wall under them.
        pipe((361, 334, 385, 350), (361, 254, 385, 334)), pipe((385, 334, 438, 346), (385, 308, 438, 334)),
        stripes((385, 256, 438, 308), 48, 438, 23, (466, 257, 475, 261), (442, 257, 452, 261)),
        CAGE_R, *FUSE, SWITCH, *JUNCTION,
    ],
    "ducts": [
        pipe((404, 167, 418, 184), (420, 167, 459, 184)), pipe((502, 167, 516, 184), (459, 167, 500, 184)), pipe((839, 199, 840, 222), (844, 199, 920, 222)),
        *[thing(poly((x - 6, 126), (x + 6, 126), (x + 34, 156), (x + 34, 166), (x + 22, 180), (x + 12, 208), (x - 12, 208), (x - 22, 180),
                     (x - 34, 166), (x - 34, 156)), s=0.62, at=(x, 126), wall=(4, 0, 4, 5), shade=False) for x in (459, 881)],
        thing(rect(366, 258, 428, 324), s=0.6, at=(397, 290)),
        thing(rect(1114, 418, 1190, 492), s=0.6, at=(1152, 455)),
        thing(disc(778, 427, 62), s=0.6, at=(778, 427)),
    ],
    "archive": [
        tiled(264, 294, 586, 466),
        thing(poly((1004, 304), (1060, 304), (1066, 294), (1134, 296), (1136, 350), (1158, 358), (1158, 400), (1132, 422), (1118, 450),
                   (1100, 444), (1040, 432), (1022, 446), (1002, 428), (986, 408), (980, 374), (988, 334)), s=0.55, at=(1020, 304), peel=True, shade=False,
              wall=(6, 0, 16, 14),
              anims=[("anim_risveglio_schermi", 1066 / 1280, 360 / 720, 6)]),
        thing(rect(722, 340, 756, 386), s=0.6, at=(739, 344), anims=[("anim_risveglio_foglio", 740 / 1280, 366 / 720, 8)]),
        *[thing(rect(*r), s=0.6, at=((r[0] + r[2]) / 2, r[1])) for r in ((76, 344, 116, 398), (150, 360, 184, 386),
                                                                          (128, 406, 164, 460), (756, 382, 786, 422))],
        thing(rect(136, 160, 192, 218), s=0.62, at=(164, 190), wall=(2, 2, 8, 8)),
        pipe((158, 110, 178, 140), (158, 156, 178, 180)), pipe((90, 168, 130, 206), (130, 168, 152, 206)),
        pipe((198, 184, 222, 206), (176, 184, 198, 206)),
    ],
    "corsia": [
        *ward((471, 1098), ((226, [("anim_rianimazione_tenda_a", 0.192188, 0.575, 14)]), (493, ()), (754, ()),
                            (1014, [("anim_rianimazione_tenda_b", 0.809375, 0.575, 14)]))),
        *[BED(x) for x in (30, 293, 555, 818, 1080)],
        pipe((56, 200, 70, 300), (56, 380, 70, 462)), pipe((573, 200, 587, 300), (573, 380, 587, 462)),
        neon(150, 420, lit=True), neon(662, 930, anims=[("anim_rianimazione_tubo", 0.576563, 0.091667, 9)]),
        thing(rect(1220, 0, 1232, 37), rect(1217, 30, 1235, 37), poly((1177, 37), (1280, 37), (1280, 86), (1181, 86), (1171, 47)), s=0.6,
              at=(1280, 0), wall=(6, 0, 0, 14), shade=False),
        *[pipe((110, 50, 146, 70), d) for d in ((140, 50, 440, 70), (640, 50, 950, 70), (1150, 50, 1280, 70))],
        pipe((56, 200, 70, 300), (56, 126, 70, 200)), pipe((573, 200, 587, 300), (573, 134, 587, 200)),
    ],
    "rianimazione": [
        *ward((471, 1098), ((493, ()),)),
        stay(line(9, (971, 96), (976, 130), (979, 138), (984, 150), (989, 160), (995, 170)), line(9, (1033, 96), (1028, 130), (1026, 138), (1022, 150), (1016, 160), (1009, 170))),
        thing(rect(1045, 134, 1061, 164), s=0.6, at=(1053, 143), to=((1053, 330),), cut=False, shade=False,
              anims=[("anim_rianimazione_flebo", 0.821875, 0.447222, 8, True)]),
        thing(poly((692, 238), (866, 238), (866, 388), (854, 400), (842, 440), (822, 440), (814, 402), (742, 402), (734, 440), (716, 440),
                   (704, 400), (692, 386)), s=0.55, at=(780, 400), to=((780, 474),),
              anims=[("anim_rianimazione_piatta", 0.571875, 0.430556, 1), ("anim_rianimazione_spazzola", 0.564063, 0.433333, 1),
                     ("anim_rianimazione_battito", 0.571875, 0.430556, 19)]),
        thing(rect(572, 336, 672, 478), s=0.5, at=(622, 407), to=((640, 470),)),
        thing(rect(884, 336, 986, 478), s=0.5, at=(935, 407), to=((920, 470),)),
        neon(150, 420, lit=True), neon(662, 930),
        *[pipe((110, 50, 146, 70), d) for d in ((140, 50, 462, 70), (644, 50, 950, 70))],
    ],
    "linee": [*phones(), pipe((700, 365, 760, 380), (840, 365, 884, 380)), pipe((700, 365, 760, 380), (156, 365, 206, 380))],
    "centralino": [
        *[thing(line(9, (x - 28, 470), (x - 31, 450), (x - 26, 430), (x - 14, 416), (x, 411), (x + 14, 416), (x + 26, 430), (x + 31, 450),
                     (x + 28, 470)), rect(x - 6, 405, x + 7, 425),
                *[poly(*((x + k * a, b) for a, b in ((31, 462), (18, 456), (6, 485), (12, 491), (30, 489)))) for k in (-1, 1)],
                line(7, (x - 18, 488), (x - 15, 515), (x - 16, 560), (x - 8, 574), (x, 577), (x + 10, 574), (x + 17, 560), (x + 17, 515), (x + 15, 488)),
                line(5, (x + 20, 488), (x + 10, 500), (x, 503)), s=0.5, at=(x, 410), wall=(6, 4, 12, 12), shade=False,
                anims=[("anim_centralino_cuffia", 0.5, 0.7611, 10)] if x == 640 else ()) for x in (91, 640, 1187)],
        # The switchboard's frame behind them.
        *[pipe((672, 398, 684, 443), (a, 398, b, 443)) for a, b in ((62, 124), (604, 678), (1146, 1218))],
        pipe((57, 370, 62, 390), (57, 390, 62, 443)), pipe((1218, 370, 1224, 390), (1218, 390, 1224, 443)),
    ],
    "quadro": [
        *[thing(poly((x - 12, 64), (x + 12, 64), (x + 22, 84), (x + 18, 124), (x + 8, 142), (x - 8, 142), (x - 18, 124), (x - 22, 84)),
                s=0.65, at=(x, 72), wall=(3, 0, 4, 4), shade=False) for x in (90, 1190)],
    ],
    "varco": [
        neon(150, 420, lit=True),
        thing(rect(556, 106, 790, 238), s=0.55, at=(556, 188),
              anims=[("anim_rianimazione_neve", 0.465625, 0.188889, 14), ("anim_rianimazione_neve", 0.526563, 0.188889, 14),
                     ("anim_rianimazione_neve", 0.5875, 0.188889, 14), ("anim_rianimazione_neve", 0.465625, 0.280556, 14),
                     ("anim_rianimazione_neve", 0.526563, 0.280556, 14), ("anim_rianimazione_neve", 0.5875, 0.280556, 14),
                     ("anim_rianimazione_sagoma", 0.526563, 0.280556, 18)]),
        pipe((800, 138, 830, 160), (676, 138, 800, 160)),
        thing(rect(441, 290, 475, 347), s=0.6, at=(475, 312), wall=(6, 6, 0, 16)),
    ],
    "sala_operatoria": [
        borrow("atrio_bianco", 960, 200, 1180, 440),
        thing(poly((586, 70), (694, 70), (694, 100), (735, 130), (772, 185), (772, 248), (742, 252), (736, 290), (700, 318), (582, 318),
                   (544, 290), (526, 248), (528, 215), (548, 175), (606, 148), (620, 122), (586, 100)), s=0.62, at=(640, 70),
              wall=(3, 0, 3, 4), shade=False),
        thing(poly((250, 228), (302, 228), (302, 304), (250, 304), (204, 302), (222, 328), (246, 318), (262, 350), (278, 418), (266, 420),
                   (222, 392), (150, 306), (142, 288), (152, 272), (250, 246)), s=0.6, at=(276, 266), wall=(20, 4, 10, 16), shade=False,
              anims=[("anim_bianco_braccio_a", 0.19609, 0.51667, 12)]),
        thing(poly((978, 228), (1030, 228), (1030, 246), (1110, 270), (1134, 292), (1120, 312), (1056, 388), (1008, 392), (1000, 428),
                   (988, 428), (1002, 360), (1018, 332), (1050, 332), (1076, 304), (1030, 304), (978, 304)), s=0.6, at=(1003, 266),
              wall=(4, 4, 10, 16), shade=False, anims=[("anim_bianco_braccio_b", 0.79453, 0.52917, 12)]),
        thing(rect(314, 318, 446, 420), s=0.6, at=(380, 369), shade=False, wall=(4, 4, 8, 10),
              anims=[("anim_bianco_battito", 0.29844, 0.50556, 12)]),
    ],
    "bonifica": [
        thing(rect(768, 160, 882, 258), s=0.5, at=(825, 209)),
        thing(poly((1122, 64), (1150, 64), (1166, 88), (1160, 140), (1148, 164), (1124, 164), (1112, 140), (1106, 88)), s=0.6,
              at=(1136, 118), wall=(3, 0, 4, 4), shade=False),
        pipe((1130, 10, 1143, 50), (1130, 50, 1143, 90)),
    ],
    "pompe": [
        thing(poly((148, 82), (199, 82), (199, 98), (197, 98), (197, 145), (186, 162), (163, 162), (150, 145), (150, 98), (148, 98)), s=0.6,
              at=(174, 80), wall=(3, 0, 3, 3), shade=False),
        *[thing(disc(x, 162, 22), rect(x - 7, 180, x + 8, 201), s=0.64, at=(x, 201), wall=(3, 3, 8, 0), shade=False,
                anims=[(f"anim_serbatoi_ago_{i + 1}", u, 162 / 720, 12)])
          for i, (x, u) in enumerate(((463, 462 / 1280), (741, 740 / 1280), (1023, 1022 / 1280)))],
        thing(rect(1050, 314, 1180, 531), s=0.55, at=(1121, 314), wall=(4, 3, 12, 14)),
    ],
    "settori": [
        *cabinet([rect(342, 234, 462, 330)], [("anim_settori_video", 0.3203, 0.3861, 12)]),
        cam(anims=[("anim_settori_camera_a", 0.1297, 0.2264, 15)]), pipe((1174, 139, 1186, 141), (1174, 141, 1186, 194)), cam(1306, anims=[("anim_settori_camera_b", 0.8906, 0.2264, 15)]),
    ],
    "avamposto": [
        *cabinet([poly((350, 236), (460, 236), (526, 248), (526, 350), (458, 342), (354, 336)), line(5, (382, 330), (380, 368)),
                  line(5, (430, 330), (432, 368))], low=2),
        borrow("settori", 474, 214, 560, 346), erase(rect(204, 383, 217, 390), rect(180, 418, 440, 516), wall=(0, 0, 0, 0)), pipe((300, 389, 340, 414), (205, 389, 300, 414)),
        thing(poly((190, 460), (190, 436), (210, 432), (212, 404), (280, 402), (282, 430), (310, 418), (356, 418), (358, 436), (414, 438),
                   (416, 470), (430, 470), (430, 484), (410, 486), (408, 510), (396, 510), (392, 484), (212, 484), (206, 510), (194, 510),
                   (190, 484), (178, 484), (178, 470), (190, 468)), s=0.6, at=(302, 476), to=((228, 476), (384, 476)), peel=True, shade=False),
        thing(poly((140, 330), (150, 302), (160, 282), (178, 282), (198, 318), (198, 345), (180, 374), (160, 366), (142, 352)), s=0.6, at=(170, 330), wall=(6, 6, 8, 12), peel=True, shade=False),
        thing(poly((500, 458), (524, 436), (548, 430), (567, 436), (560, 470), (567, 492), (540, 506), (512, 500), (504, 476)), s=0.6, at=(534, 468), peel=True, shade=False),
        cam(wires=True), cam(966, wires=True),
        thing(poly((744, 384), (772, 384), (782, 420), (774, 460), (764, 474), (752, 474), (742, 460), (738, 420)), s=0.65,
              at=(758, 390), wall=(3, 0, 4, 4), shade=False),
    ],
    "ascensore": [
        *cabinet([rect(352, 234, 450, 350)]),
        thing(rect(738, 266, 794, 348), s=0.6, at=(766, 348), wall=(6, 6, 14, 0)),
        pipe((822, 307, 840, 323), (782, 307, 822, 323)),
        *[thing(poly((x - 8, 130), (x + 8, 130), (x + 18, 155), (x + 14, 195), (x + 6, 206), (x - 6, 206), (x - 14, 195), (x - 18, 155)),
                s=0.7, at=(x, 132), wall=(3, 0, 4, 4), shade=False) for x in (176, 817, 1087)],
        thing(rect(558, 150, 722, 192), s=0.62, at=(640, 171), wall=(4, 2, 6, 3), anims=[("anim_settori_piani", 0.5, 0.2375, 7)]),
        pipe((632, 194, 648, 196), (632, 150, 648, 195)),
    ],
    "sala_moduli": [
        thing(rect(640, 200, 994, 518), s=0.5, at=(640, 200), shade=False, keep=True, flat=True,
              to=((640, 200), *((640 - 177.5 * k, y) for y in (200, 359) for k in range(5))),
              anims=[("anim_settori_cassetto_a", 0.5703, 0.3833, 13)]),
        thing(rect(817, 200, 1172, 518), s=0.5, at=(817, 200), shade=False, keep=True, flat=True,
              to=((995, 359), *((817.5 + 177.5 * k, y) for y in (200, 359) for k in range(3))),
              anims=[("anim_settori_cassetto_b", 0.8930, 0.6056, 13)]),
        thing(poly((362, 314), (400, 312), (450, 244), (480, 236), (508, 246), (562, 300), (574, 350), (580, 370), (622, 374), (626, 400),
                   (532, 430), (520, 406), (548, 384), (538, 350), (490, 292), (440, 350), (440, 396), (362, 396)), s=0.62,
              at=(400, 355), cut=True, keep=True),
        cam(), pipe((1174, 139, 1186, 141), (1174, 141, 1186, 194)), cam(1306, anims=[("anim_settori_camera_c", 0.8906, 0.2264, 15)]),
    ],
    "dorsale": [
        *[thing(rect(x - 33, 389, x + 29, 471), poly((x + 29, 392), (x + 69, 386), (x + 69, 474), (x + 29, 468)),
                s=0.6, at=(x - 4, 388), wall=(3, 0, 10, 10),
                anims=[("anim_centralino_fili", 0.5, 0.67222, 10)] if x == 642 else ()) for x in (120, 642, 1164)],
        *[erase(rect(x - 26, 470, x + 25, 502)) for x in (120, 642, 1164)], erase(rect(1200, 400, 1240, 486)),
        *[pipe((a, y0, a + 2, y1), (x0, y0, x1, y1)) for a, x0, x1, y0, y1 in (
            (203, 160, 203, 415, 447), (203, 160, 203, 452, 465), (590, 592, 622, 410, 448), (590, 592, 622, 452, 465),
            (724, 680, 724, 416, 447), (1112, 1114, 1145, 416, 448))],
        thing(poly((772, 278), (788, 278), (802, 306), (796, 342), (784, 354), (772, 354), (762, 342), (756, 306)), s=0.65, at=(779, 282),
              wall=(3, 0, 4, 4), shade=False),
    ],
    "colture": [
        *lamp(),
        *[tiled(*r, anims=[("anim_serra_bolle", *BUBBLES[i], 12)] if i in BUBBLES else ()) for i, r in enumerate(NICHES)],
        thing(rect(320, 282, 474, 470), s=0.6, at=(395, 424), anims=[("anim_serra_oblo", 0.30781, 0.49444, 9)]),
        pipe((302, 400, 318, 424), (318, 400, 354, 424)), pipe((476, 412, 490, 436), (436, 412, 476, 436)),
        thing(rect(1020, 282, 1174, 470), s=0.6, at=(1096, 424)),
        pipe((990, 412, 1016, 436), (1016, 412, 1054, 436)), pipe((1178, 412, 1194, 434), (1138, 412, 1178, 434)),
        thing(rect(550, 94, 732, 186), s=0.55, at=(640, 146), to=((590, 146), (694, 146)), cut=True,
              sure=[rect(552, 140, 729, 151), rect(562, 146, 576, 182), rect(704, 146, 718, 182)]),
    ],
    "vivaio": [*lamp(), *RACKS],
    "camera_stagna": lamp(),
    "sfioratore": lamp(),
    "pozzo": [thing(poly((384, 10), (404, 10), (416, 32), (412, 70), (402, 86), (386, 86), (376, 70), (372, 32)), s=0.65, at=(394, 14),
                    wall=(3, 0, 4, 4), shade=False)],
    "vasca": [neon(842, 1104, y0=51, y1=94, lit=True), thing(disc(1120, 278, 66), s=0.6, at=(1120, 278))],
    "calata": [
        *lamp(),
        thing(poly((706, 410), (720, 412), (742, 410), (764, 412), (778, 410), (780, 432), (778, 452), (802, 454), (804, 562), (784, 568),
                   (778, 590), (776, 608), (708, 608), (710, 590), (700, 562), (694, 558), (694, 460), (704, 452), (706, 436)), s=0.7,
              at=(748, 606), anims=[("anim_serbatoi_spia", 708 / 1280, 498 / 720, 5)]),
    ],
    "atrio_bianco": [
        thing(poly((186, 520), (186, 292), (206, 268), (356, 268), (376, 292), (376, 520)), rect(146, 372, 176, 424), rect(146, 468, 176, 498),
              rect(388, 372, 424, 424), s=0.62, at=(281, 519), wall=(3, 3, 3, 0), shade=False,
              anims=[("anim_bianco_camera", 0.3168, 0.5424, 17)]),
    ],
}
