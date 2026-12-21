extends Node
## FIRMWARE's mode and the HUD's gold, without the rooms they belong to (the Ala and
## the Reparto Bianco are not built yet): ENFORCED at the start; Elia's «No.»
## (reanimation_wing) suspends it, once; it survives a save; a "white_ward" room
## (prova_bianco) fades the HUD's gold out while the Overclock keeps counting, and
## leaving it brings the gold and the suspended mode back.
## Run: godot --headless --audio-driver Dummy --path . res://tests/firmware_test.tscn

const SAVE := "user://firmware_test_save.json"

var main: Node
var fails := 0
var modes: Array = []


func _ready() -> void:
	_run.call_deferred()


func _check(cond: bool, msg: String) -> void:
	print(("  ok   " if cond else "  FAIL ") + msg)
	if not cond:
		fails += 1


func _steps(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _close_dialogue() -> void:
	for i in 60:
		if not get_tree().paused:
			break
		Input.action_press("interact")
		await _steps(2)
		Input.action_release("interact")
		await _steps(3)


func _run() -> void:
	GameState.save_path = SAVE
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "prova_resina"
	add_child(main)
	await get_tree().create_timer(1.0).timeout
	await _close_dialogue()
	var hud: Hud = main.hud
	GameState.firmware_mode_changed.connect(func(m: int) -> void: modes.append(m))

	print("== Before the «No.»")
	_check(GameState.firmware_mode == GameState.FirmwareMode.ENFORCED, "FIRMWARE starts ENFORCED")
	_check(hud._gold_k == 1.0 and not GameState.gold_suppressed, "the HUD is gold")

	print("== The «No.»")
	GameState.story_beat("reanimation_wing")
	await _steps(2)
	_check(get_tree().paused, "reanimation_wing plays")
	await _close_dialogue()
	_check(GameState.firmware_mode == GameState.FirmwareMode.SUSPENDED, "after it FIRMWARE is SUSPENDED")
	GameState.request_dialogue("reanimation_wing")
	await _close_dialogue()
	_check(modes == [GameState.FirmwareMode.SUSPENDED], "the change is signalled once (%s)" % [modes])

	print("== Saved and loaded")
	GameState.autosave = true
	GameState.checkpoint_room = "lab"
	GameState.save_game()
	GameState.reset_run()
	_check(GameState.firmware_mode == GameState.FirmwareMode.ENFORCED, "a new run is ENFORCED again")
	_check(GameState.load_game() and GameState.firmware_mode == GameState.FirmwareMode.SUSPENDED, "loading the save gives SUSPENDED back")
	GameState.autosave = false

	print("== The Reparto Bianco")
	main._load_room("prova_bianco", "P", false)
	await _steps(4)
	_check(GameState.gold_suppressed and GameState.firmware_mode == GameState.FirmwareMode.WHITE_WARD,
		"a white_ward room suppresses the gold and puts FIRMWARE in WHITE_WARD")
	_check(hud._gold_k > 0.0, "the gold fades, it does not snap (k %.2f)" % hud._gold_k)
	await _steps(int(Hud.GOLD_FADE * 60.0) + 10)
	_check(hud._gold_k == 0.0, "after %.1f s the HUD has no gold left" % Hud.GOLD_FADE)
	_check(is_equal_approx(float(hud._clinical.get_shader_parameter("suppression")), 1.0) and hud.root.material == hud._clinical,
		"the clinical shader is at full strength over the HUD")
	var oc := GameState.overclock
	GameState.add_overclock(20.0)
	await _steps(30)
	_check(GameState.overclock > oc and absf(hud._oc_shown - GameState.overclock) < 1.0,
		"the Overclock still counts and its bar follows (%.0f -> %.0f, bar %.0f)" % [oc, GameState.overclock, hud._oc_shown])

	print("== Out again")
	main._load_room("prova_resina", "P", false)
	await _steps(int(Hud.GOLD_FADE * 60.0) + 10)
	_check(not GameState.gold_suppressed and hud._gold_k == 1.0, "leaving it brings the gold back")
	_check(GameState.firmware_mode == GameState.FirmwareMode.SUSPENDED, "and FIRMWARE back to SUSPENDED")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("\nRESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)
