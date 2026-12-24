class_name HitFx
extends Node2D
## The mark a blow leaves where it lands on Elia, for the attacks that have no painted
## effect of their own (the Custode, the Gorilla, the Cantore, the Archivista and the
## Lavandai have theirs). Drawn on the texel grid like the code-drawn placeholders, a
## few frames long; during the hitstop it holds, so it reads as the frame of impact.
## Kinds:
##   "grab"  a Rigetto's fingers: four hooked fingers closing, rust and hot white
##   "claw"  three bowed rakes (hound, cat), drawn in and coming apart
##   "punch" a flash leaning with the blow and an arc running out ahead of it
##   "slash" a crescent swept in front of the attacker (Valli's arms)
##   "ram"   speed lines trailing the charge, then the star (dashes, lunges)
## `side` is the way the blow travels (+1 to the right). Each kind has its sound.

const LIFE := {"grab": 0.18, "claw": 0.22, "punch": 0.24, "slash": 0.22, "ram": 0.26}
const SOUND := {"grab": "grab", "claw": "claw", "punch": "punch", "slash": "slash", "ram": "punch"}
const HOT := Color("fff4dc")
## How high on Elia it lands, px above his feet: a grip at the waist, rakes across
## the body, fists, charges and arms at the chest.
const HEIGHT := {"grab": 14.0, "claw": 18.0, "punch": 24.0, "slash": 22.0, "ram": 22.0}

var kind := "punch"
var side := 1.0
var color := Palette.HOSTILE
var _t := 0.0


static func play(parent: Node, at: Vector2, what: String, dir: float, tint: Color) -> void:
	if parent == null or not parent.is_inside_tree() or not LIFE.has(what):
		return
	var fx := HitFx.new()
	fx.kind = what
	fx.side = 1.0 if dir >= 0.0 else -1.0
	fx.color = tint
	fx.material = Fx.unlit()
	fx.z_index = 5  # over Elia and the attacker
	parent.add_child(fx)
	fx.global_position = (at * Art.SCALE).round() / Art.SCALE
	Sfx.play(SOUND[what], 0.1)
	Fx.burst(parent, at, tint, 6, 70.0, Vector2(fx.side, -0.3))


func _process(delta: float) -> void:
	_t += delta
	if _t >= float(LIFE[kind]):
		queue_free()
		return
	queue_redraw()


## One texel at texel coordinates (x mirrored by `side`). Past half its life the mark comes
## apart by ordered dither: it is never see-through.
func _px(x: int, y: int, c: Color) -> void:
	if Fx.bayer(x, y) >= (_t / float(LIFE[kind]) - 0.5) * 2.0:
		Art.texel(self, Vector2i(int(x * side), y), c)


## Half the width of a circle at row `y`, so that a ring is not looked for in its hole.
static func _across(radius: float, y: int) -> int:
	return int(sqrt(maxf(radius * radius - y * y, 0.0)))


func _draw() -> void:
	var k: float = _t / float(LIFE[kind])  # 0 → 1 over its life
	match kind:
		"grab":
			# Two hands of hooked fingers closing on him, a small flash between them.
			var r := lerpf(15.0, 9.0, minf(k / 0.4, 1.0))
			for y in range(-16, 17):
				for x in range(-16, 17):
					var d := Vector2(x, y).length()
					if d > r or d <= r - 4.0:
						continue
					var off := absf(atan2(y, absf(x))) / 1.05  # 0 at the palms, 1 at the tips
					if off < 1.0 and d <= r and d > r - 4.0 * (1.0 - off * off):
						_px(x, y, HOT if d > r - 1.5 else color)
			if k < 0.5:
				Fx.star(self, Vector2i.ZERO, 5, 0 if k < 0.25 else 2, HOT, color)
		"claw":
			# Three bowed rakes, wide in the middle and thin at the ends. Already most of the
			# way in at the impact (the hitstop holds that frame).
			var drawn := 0.65 + 0.35 * minf(k / 0.3, 1.0)
			for i in 3:
				var length := 34 - absi(i - 1) * 6
				for y in int(length * drawn):
					var u := float(y) / length
					var belly := sin(u * PI)
					var x := -13 + i * 9 + roundi(u * 15.0 + belly * 3.0)
					var wide := 1 + roundi(belly * 2.0)
					for w in wide:
						_px(x + w, y - length / 2, HOT if w < wide - 1 and k < 0.6 else color)
		"punch", "ram":
			if kind == "ram":
				for i in 5:  # the charge's trail, behind the point of impact, thinning out
					var y := -14 + i * 7
					var run := 18 + (i * 7) % 5 * 5
					var back := 8 + int(k * 20.0)
					for x in run:
						_px(-back - x, y, HOT if x < run / 4 else color)
						if x < run / 2:
							_px(-back - x, y + 1, color)
			if k < 0.7:
				Fx.star(self, Vector2i.ZERO, 12 if k < 0.35 else 15, 0 if k < 0.35 else 7, HOT, color, int(side) * (8 if kind == "ram" else 4))
			# The push of it: an arc running out the way the blow goes, thinner and thinner.
			var ring := 17.0 + k * 20.0
			for y in range(-26, 27):
				for x in range(maxi(8, _across(ring - 4.0, y)), _across(ring, y) + 1):
					var r := Vector2(x, y).length()
					if r > ring or r <= ring - 4.0:
						continue
					var off := absf(atan2(y, x)) / 0.65
					if off < 1.0 and r <= ring and r > ring - 4.0 * (1.0 - off * off) * (1.0 - k * 0.6):
						_px(x, y, color)
		"slash":
			# A crescent, thick where the arm passed last: most of it there at the impact, then
			# its tail follows.
			var to := lerpf(-1.9, 0.9, 0.6 + 0.4 * minf(k / 0.4, 1.0))
			var from := lerpf(-1.9, 0.5, maxf(k - 0.3, 0.0) / 0.7)
			for y in range(-31, 32):
				for x in range(-12 if absi(y) > 21 else _across(24.5, y), _across(30.5, y) + 1):
					var r := Vector2(x, y).length()
					if r > 30.5 or r <= 24.5:
						continue
					var ang := atan2(y, x)
					if ang < from or ang > to:
						continue
					var thick := 6.0 * sin(clampf((ang - from) / (to - from), 0.0, 1.0) * PI * 0.8)
					if r <= 30.5 and r > 30.5 - thick:
						_px(x - 18, y, HOT if r > 30.5 - thick * 0.6 and k < 0.6 else color)
