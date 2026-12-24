class_name Cradle
extends Interactable
## Resin cradle: checkpoint, restores Integrity and Overclock. Once it has, it takes Elia
## to any other cradle he has rested in (GameState.cradles).


func _setup() -> void:
	var l := Fx.make_light(Palette.AMBER, 0.7, 0.7)
	l.position = Vector2(0, -8)
	add_child(l)


func _process(delta: float) -> void:
	super(delta)
	prompt_text = "Raggiungi un'altra culla" if _spent() else "Riposa nella culla di resina"


func _spent() -> bool:
	var room := get_parent() as Room
	return room != null and GameState.can_travel_from(room.id) and _beats(room).is_empty()


## What resting here has still to say: the first cradle, the network of them, a voicemail of
## Nora's (once ECO has known her voice at the switchboard) and, in the last one before the
## choice, that too few memories are left to hold the cracks.
func _beats(room: Room) -> Array[String]:
	var beats: Array[String] = ["first_cradle"]
	if GameState.cradles.size() > 1:
		beats.append("cradle_network")
	if room.info.has("message") and GameState.memories_read.has("switchboard"):
		beats.append(String(room.info["message"]))
	if room.info.get("last_cradle", false) and Ending.pick(true) == "ending_white":
		beats.append("missing_pieces")
	return beats.filter(func(id: String) -> bool: return not GameState.memories_read.has(id))


func interact(_player: Player) -> void:
	var room := get_parent() as Room
	if _spent():
		GameState.save_game()
		GameState.cradle_network_opened.emit()
		return
	GameState.rest_at(room.id)
	Sfx.play("repair", 0.0)
	Fx.burst(get_parent(), global_position + Vector2(0, -8), Palette.GOLD, 20, 70)
	GameState.toast("Resina assorbita · Integrità ripristinata · checkpoint")
	for beat in _beats(room):
		GameState.story_beat(beat)
	GameState.save_game()


func _draw() -> void:
	var art := Art.tex("cradle")
	if art:
		# The resin seams breathe: a slow warm pulse over the whole cradle.
		var k := 0.06 * (0.5 + 0.5 * sin(_t * 2.0))
		Art.draw_at_feet(self, art, Vector2(0, 1 + Art.FLOOR_SINK), Color(1.0 + k, 1.0 + k * 0.7, 1.0))
		return
	Sprites.whole(self, Sprites.CRADLE, Sprites.CRADLE_OFFSET)
	var resin := Palette.AMBER
	resin.a = 0.85 + 0.15 * sin(_t * 2.0)
	draw_rect(Rect2(-14, -7, 28, 2), resin)
	draw_rect(Rect2(-12 + fmod(_t * 6.0, 22.0), -7, 3, 1), Palette.GOLD_HOT)
