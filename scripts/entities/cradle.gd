class_name Cradle
extends Interactable
## Resin cradle: checkpoint, restores Integrity and Overclock.


func _setup() -> void:
	prompt_text = "Riposa nella culla di resina"
	var l := Fx.make_light(Palette.AMBER, 0.7, 0.7)
	l.position = Vector2(0, -8)
	add_child(l)


func interact(_player: Player) -> void:
	var room := get_parent() as Room
	if room:
		GameState.checkpoint_room = room.id
	GameState.restore_full()
	GameState.add_overclock(GameState.MAX_OVERCLOCK)
	Sfx.play("repair", 0.0)
	Fx.burst(get_parent(), global_position + Vector2(0, -8), Palette.GOLD, 20, 70)
	GameState.toast("Resina assorbita · Integrità ripristinata · checkpoint")
	GameState.story_beat("first_cradle")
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
