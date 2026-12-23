class_name HitFx
extends Node2D
## The mark a blow leaves where it lands on Elia, for the attacks that have no painted
## effect of their own (the Custode, the Gorilla, the Cantore, the Archivista and the
## Lavandai have theirs). Drawn on the texel grid like the code-drawn placeholders, a
## few frames long; during the hitstop it holds, so it reads as the frame of impact.
## Kinds:
##   "grab"  a Rigetto's fingers: four short rays and a cross, rust and hot white
##   "claw"  three diagonal rakes (hound, cat), drawn in and fading
##   "punch" a star flash and a ring of texels running out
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
	fx.z_index = 5  # over Elia and the attacker
	parent.add_child(fx)
	fx.global_position = (at * Art.SCALE).round() / Art.SCALE
	Sfx.play(SOUND[what], 0.1)
	Fx.burst(parent, at, tint, 6, 70.0)


func _process(delta: float) -> void:
	_t += delta
	if _t >= float(LIFE[kind]):
		queue_free()
		return
	queue_redraw()


## One texel at texel coordinates (x mirrored by `side`).
func _px(x: int, y: int, c: Color) -> void:
	Art.texel(self, Vector2i(int(x * side), y), c)


func _line(a: Vector2i, b: Vector2i, c: Color) -> void:
	for p in Art.texel_line(a, b):
		_px(p.x, p.y, c)


func _draw() -> void:
	var k: float = _t / float(LIFE[kind])  # 0 → 1 over its life
	var fade := Color(1, 1, 1, 1.0 - k * k)
	var hot := HOT * fade
	var tint := color * fade
	match kind:
		"grab":
			var r := 6 + int(k * 10.0)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				_line(d * 4, d * r, tint)
				_line(d * 4 + Vector2i(d.y, d.x), d * r + Vector2i(d.y, d.x), tint)
			if k < 0.5:
				for o in [0, 1]:
					_line(Vector2i(-5 + o, -5), Vector2i(5 + o, 5), hot)
					_line(Vector2i(-5 + o, 5), Vector2i(5 + o, -5), hot)
		"claw":
			# Already most of the way in at the impact (the hitstop holds that frame), then fade.
			var drawn := 0.65 + 0.35 * minf(k / 0.3, 1.0)
			for i in 3:
				var a := Vector2i(-12 + i * 8, -18)
				var b := a + Vector2i(roundi(18 * drawn), roundi(32 * drawn))
				_line(a + Vector2i(2, 0), b + Vector2i(2, 0), tint)
				_line(a, b, hot if k < 0.6 else tint)
				_line(a + Vector2i(1, 0), b + Vector2i(1, 0), hot if k < 0.6 else tint)
		"punch", "ram":
			if kind == "ram":
				for i in 4:  # the charge's trail, behind the point of impact
					var y := -12 + i * 8
					var run := 16 + (i % 2) * 12
					var back := 10 + int(k * 20.0)
					_line(Vector2i(-back - run, y), Vector2i(-back, y), tint)
			var star := 12 if k < 0.35 else 6
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				_line(Vector2i.ZERO, d * star, hot)
				_line(Vector2i(d.y, d.x), d * star + Vector2i(d.y, d.x), hot)
			for d in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
				_line(d * 2, d * (int(star / 2.0) + 2), hot)
			var ring: float = 8.0 + k * 22.0  # a ring of texels running out
			for i in 28:
				var p: Vector2 = Vector2.from_angle(i * TAU / 28.0) * ring
				_px(roundi(p.x), roundi(p.y), tint)
		"slash":
			var reach := 0.6 + 0.4 * minf(k / 0.4, 1.0)  # the arc, most of it there at the impact, sweeps on through
			# Every texel between the two radii, once: no gaps along the arc.
			for y in range(-30, 31):
				for x in range(-10, 31):
					var r := roundi(Vector2(x, y).length())
					if r < 27 or r > 30:
						continue
					var ang := atan2(y, x)
					if ang >= -1.9 and ang <= lerpf(-1.9, 0.9, reach):
						_px(x - 18, y, hot if (r == 28 or r == 29) and k < 0.6 else tint)
