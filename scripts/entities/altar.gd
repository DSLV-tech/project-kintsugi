class_name Altar
extends Interactable
## Graft altar: grants the ability its room names ("graft" in RoomsData): the
## golden weld (dash) that opens arc barriers, the Filo d'oro (grapple), the pistola a resina (resin),
## the osteotomo (chisel), the Sintonizzatore di soglia (tuner), the Innesco di trincea (trench) or the Coro neurale (chorus: the Overdrive drains at half the rate).

## ability -> [prompt, dialogue played on taking it]
const GRAFTS := {
	"dash": ["Saldatura d'oro", "dash_unlock"],
	"grapple": ["Filo d'oro", "grapple_unlock"],
	"resin": ["Pistola a resina", "resin_unlock"],
	"chisel": ["Osteotomo", "chisel_unlock"],
	"tuner": ["Sintonizzatore di soglia", "tuner_unlock"],
	"trench": ["Innesco di trincea", "trench_unlock"],
	"chorus": ["Coro neurale", "overdrive_upgrade"],
}

var ability := "dash"
var _light: PointLight2D


func _setup() -> void:
	prompt_text = String(GRAFTS[ability][0])
	_light = Fx.make_light(Palette.GOLD, 1.1, 0.9)
	_light.position = Vector2(0, -22)
	add_child(_light)


func can_interact() -> bool:
	return not GameState.has_ability(ability)


func interact(_player: Player) -> void:
	GameState.unlock(ability)
	Sfx.play("unlock", 0.0)
	GameState.shake(0.5)
	Fx.burst(get_parent(), global_position + Vector2(0, -22), Palette.GOLD_HOT, 20, 160)
	Fx.motes(get_parent(), global_position + Vector2(0, -22), Palette.GOLD, 28, 120)
	GameState.request_dialogue(String(GRAFTS[ability][1]))


func _draw() -> void:
	var art := Art.tex("altar")
	if art:
		# The painted altar carries the graft on top: dim it once it is taken.
		var taken := GameState.has_ability(ability)
		Art.draw_at_feet(self, art, Vector2(0, 1 + Art.FLOOR_SINK), Color(0.55, 0.5, 0.5) if taken else Color.WHITE)
		_light.energy = 0.25 if taken else 0.9 + 0.3 * sin(_t * 3.0)
		return
	Sprites.whole(self, Sprites.ALTAR, Sprites.ALTAR_OFFSET)
	if GameState.has_ability(ability):
		_light.energy = 0.25
		return
	_light.energy = 0.9 + 0.3 * sin(_t * 3.0)
	var y := -24.0 + sin(_t * 2.0) * 2.0
	var pts := PackedVector2Array()
	for i in 7:
		pts.append(Vector2(-6 + i * 2, y + (2.0 if i % 2 == 0 else -2.0) * cos(_t * 3.0 + i)))
	draw_polyline(pts, Palette.GOLD_HOT, 1.0)
	draw_circle(Vector2(0, y), 2.0, Palette.GOLD)
