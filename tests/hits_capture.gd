extends Node
## Every enemy and boss hitting Elia, in its own room, left alone with him: two frames
## of each kind of blow (the impact, then the knockback a few frames on), named by
## what struck (its projectile, or its state at that moment) and the sounds that
## started with it. Output: user://hits (tools/placement_sheet.py-style sheet:
## tools/hits_sheet.py). The window must be visible.

const DIR := "user://hits"
const CROP := Vector2(200, 112)  ## world px around Elia and what struck him
const AFTER := 6  ## physics frames from the impact to the second frame

## [room, enemy class name, Elia's offsets from it (cycled), kinds to catch, seconds, extra]
## extra: "swing" strikes now and then, "echo" also dashes, "cables" cuts them after a hit.
var SCENES := [
	["lab", "Crawler", [36.0], 1, 12.0, ""],
	["galleria", "Crawler(R)", [40.0], 1, 12.0, ""],
	["varco", "Drone", [70.0, -70.0], 1, 20.0, ""],
	["sfioratore", "Hound", [90.0], 1, 12.0, ""],
	["contain", "WardCat(feral)", [50.0, -50.0], 1, 12.0, ""],
	["vasca", "Washer", [90.0, 60.0], 2, 30.0, "acid"],
	["archive", "Custode", [50.0, -50.0], 2, 24.0, ""],
	["recinto", "Gorilla", [70.0, 140.0, -70.0], 3, 30.0, ""],
	["quadro", "Cantore", [110.0, -110.0], 3, 70.0, "cables"],
	["calata", "ModelloUno", [90.0, 30.0, -90.0], 3, 40.0, ""],
	["bonifica", "LavandaioCapo", [80.0, 40.0, -80.0], 2, 30.0, ""],
	["sala_moduli", "Archivista", [110.0, 30.0, -60.0], 3, 40.0, ""],
	["collaudo", "UltimoModello", [200.0, 30.0, -200.0, -30.0], 4, 60.0, "swing"],
	["sala_operatoria", "Valli", [90.0, 40.0, 40.0, -50.0], 3, 60.0, ""],
	["direzione", "Moretti", [90.0, 30.0, -60.0], 3, 40.0, ""],
	["scarti", "EcoZero", [60.0, -40.0], 3, 50.0, "echo"],
]
var main: Node
var p: Player
var log: PackedStringArray = []


func _wait(k: int) -> void:
	for i in k:
		await get_tree().physics_frame
		if get_tree().paused:
			get_tree().paused = false


func _name(e: Node) -> String:
	var n: String = e.get_script().get_global_name()
	if e is Crawler and e.armored:
		n += "(R)"
	if e is WardCat:
		n += "(feral)" if e.feral else "(calm)"
	return n


func _heal() -> void:
	GameState.integrity = GameState.max_integrity
	GameState.integrity_changed.emit()


## The floor under room point `at` (feet height), from a ray straight down.
func _floor_below(at: Vector2) -> float:
	var q := PhysicsRayQueryParameters2D.create(at, at + Vector2(0, 400), Layers.WORLD | Layers.ONEWAY)
	var hit := p.get_world_2d().direct_space_state.intersect_ray(q)
	return at.y if hit.is_empty() else hit.position.y


func _stand(e: Node2D, dx: float) -> void:
	var half: float = e.get_script().get_script_constant_map().get("HALF_H", 0.0)
	var room: Room = main.room
	var x := clampf(e.global_position.x + dx, 40.0, room.pixel_size().x - 40.0)
	var y := _floor_below(Vector2(x, e.global_position.y - half - 8.0 if half > 0.0 else e.global_position.y))
	p.global_position = Vector2(x, y)
	p.velocity = Vector2.ZERO
	p.last_safe = p.global_position
	p.facing = -1 if dx > 0.0 else 1


## What struck: a projectile or wave on him, else the attacker in its current state.
func _what(e: Node) -> String:
	var body := Rect2(p.global_position + Vector2(-14, -40), Vector2(28, 44))
	for n in main.room.find_children("*", "Node2D", true, false):
		if n == e:
			continue
		var kind := ""
		if n is Bolt: kind = "Bolt"
		elif n is Valli.ResinGlob: kind = "ResinGlob"
		elif n is EcoZero.Drop: kind = "Drop"
		elif n is Washer.Glob: kind = "Glob"
		elif n is Washer.Puddle: kind = "Puddle"
		elif n is Cantore.Column: kind = "Column"
		elif n is Cantore.Mouth: kind = "Mouth"
		elif n is Cantore.LatencyWave: kind = "LatencyWave"
		elif n is Gorilla.Shockwave: kind = "Shockwave"
		elif n is Gorilla.Ring: kind = "Ring"
		elif n is LavandaioCapo.AcidWave: kind = "AcidWave"
		if kind != "" and body.grow(10.0).has_point(n.global_position):
			return kind
	if e is EcoZero and e._punch_t > 0.0:
		return "punch"
	var st = e.get("state")
	if st != null:
		var names: Dictionary = e.get_script().get_script_constant_map().get("State", {})
		for k in names:
			if names[k] == st:
				return String(k)
	return "contact"


## Sounds whose players started in the last few frames.
func _sounds() -> String:
	var out: PackedStringArray = []
	var keys: Dictionary = Sfx._sounds
	for pl: AudioStreamPlayer in Sfx._players:
		if pl.playing and pl.get_playback_position() < 0.25:
			for k in keys:
				if keys[k] == pl.stream and not k in out:
					out.append(k)
	return ",".join(out)


func _shot(focus: Vector2, path: String) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_2d()
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	var k := float(img.get_width()) / vp.get_visible_rect().size.x
	var sp := ((focus - cam.get_screen_center_position()) * cam.zoom + vp.get_visible_rect().size * 0.5) * k
	var size := Vector2i(CROP * cam.zoom * k)
	var r := Rect2i(Vector2i(sp) - size / 2, size)
	r.position = r.position.clamp(Vector2i.ZERO, Vector2i(img.get_width(), img.get_height()) - size)
	img.get_region(r).save_png(path)


func _scene(sc: Array, idx: int) -> void:
	var room_id: String = sc[0]
	var doors: Dictionary = RoomsData.ROOMS[room_id]["doors"]
	main._load_room(room_id, doors.keys()[0], false)
	await _wait(2)
	main.hud.visible = false
	var e: Enemy = null
	for n in main.room.get_children():
		if n is Enemy and e == null and _name(n) == sc[1]:
			e = n
	for n in main.room.get_children():
		if n is Enemy and n != e and not (n is Archivista.Relay):
			n.queue_free()
	if e == null:
		log.append("MISSING %s %s" % [room_id, sc[1]])
		return
	var spots: Array = sc[2]
	var want: int = sc[3]
	var got: PackedStringArray = []
	var spot := 0
	await _stand(e, spots[0])
	_heal()
	p.invuln_t = 0.0
	var frames := int(sc[4] * 60.0)
	var since := 0  # frames since Elia was last put on his spot
	var f := 0
	while f < frames and got.size() < want and is_instance_valid(e) and not e._dead:
		f += 1
		since += 1
		if sc[5] == "swing" and since % 50 == 25 or sc[5] == "echo" and f % 70 == 35:
			Input.action_press("attack")
		elif Input.is_action_pressed("attack"):
			Input.action_release("attack")
		# The echo needs dashes to replay (its drops); on the scene's clock, not `since`,
		# which its blows keep resetting.
		if sc[5] == "echo" and f % 90 == 45:
			Input.action_press("dash")
		elif Input.is_action_pressed("dash"):
			Input.action_release("dash")
		# Acid lobbed at him: once a glob has struck, he steps aside so the next lands
		# and spreads into a puddle.
		if sc[5] == "acid" and "Glob" in got:
			for n in main.room.find_children("*", "Area2D", true, false):
				if n is Washer.Glob and not n.has_meta("dodged") and absf(n.global_position.x - p.global_position.x) < 80.0:
					n.set_meta("dodged", true)
					var away := signf(p.global_position.x - e.global_position.x)
					p.global_position.x = clampf(p.global_position.x + away * 48.0, 40.0, main.room.pixel_size().x - 40.0)
		# Something lying on the floor that has not struck yet (acid, a resin drop): onto it.
		if since > 20 and since % 20 == 0:
			for n in main.room.find_children("*", "Area2D", true, false):
				if (n is Washer.Puddle and not "Puddle" in got) or (n is EcoZero.Drop and n.landed and not "Drop" in got):
					p.global_position = Vector2(n.global_position.x, _floor_below(n.global_position + Vector2(0, -8)))
					p.velocity = Vector2.ZERO
					break
		await _wait(1)
		if GameState.integrity < GameState.max_integrity:
			var what := _what(e)
			var snd := _sounds()
			if OS.get_environment("HITS_DEBUG") != "":
				var lying: Array = main.room.find_children("*", "Area2D", true, false).filter(func(n: Node) -> bool: return n is Washer.Puddle or n is EcoZero.Drop or n is Cantore.LatencyWave)
				print("dbg ", sc[1], " ", what, " lying=", lying.map(func(n: Node) -> String: return "%s@%s" % [n.get_script().resource_path.get_file(), n.global_position]), " elia=", p.global_position)
			if not what in got:
				got.append(what)
				var focus := (p.global_position + Vector2(0, -16) + e.global_position) * 0.5
				if focus.distance_to(p.global_position) > CROP.x * 0.4:
					focus = p.global_position + Vector2(0, -16)
				var base := "%s/%02d__%s__%s__%s" % [DIR, idx, sc[1], what, snd.replace(",", "+")]
				_shot(focus, base + "__a.png")
				await _wait(AFTER)
				_shot(focus, base + "__b.png")
				log.append("HIT %-15s %-14s sounds: %s" % [sc[1], what, snd])
				if sc[5] == "cables" and e is Cantore:
					for n in main.room.find_children("*", "Node2D", true, false):
						if n is Cantore.Cable:
							n.open()
			await _wait(40)
			_heal()
			p.invuln_t = 0.0
			spot += 1
			await _stand(e, spots[spot % spots.size()])
			# Something still lying on the floor that has not struck yet: onto it.
			for n in main.room.find_children("*", "Area2D", true, false):
				if (n is Washer.Puddle and not "Puddle" in got) or (n is EcoZero.Drop and not "Drop" in got):
					p.global_position = Vector2(n.global_position.x, _floor_below(n.global_position + Vector2(0, -8)))
					break
			since = 0
		elif since > 240:  # nothing for a while: try the next spot
			spot += 1
			await _stand(e, spots[spot % spots.size()])
			since = 0
	Input.action_release("attack")
	Input.action_release("dash")
	if got.size() < want:
		log.append("ONLY %d/%d %s %s: %s" % [got.size(), want, room_id, sc[1], ", ".join(got)])


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	# HITS_ONLY=2,5 redoes those scenes only, keeping the others' frames.
	var only := OS.get_environment("HITS_ONLY").split(",", false)
	for f in DirAccess.get_files_at(DIR):
		if only.is_empty() or f.get_slice("__", 0).to_int() in Array(only).map(func(x: String) -> int: return x.to_int()):
			DirAccess.remove_absolute(DIR + "/" + f)
	GameState.save_path = "user://hits_capture_save.json"
	for id in RoomsData.DIALOGUES:
		GameState.memories_read[id] = true  # no dialogue in the way
	for id in ["custode_end", "gorilla_end", "cantore_end", "lavandaio_end", "archivista_end", "last_model_end", "boss_defeat", "eco_zero_end", "moretti_end"]:
		GameState.memories_read.erase(id)  # the bosses still spawn
	for a in ["dash", "wire", "chisel", "resin"]:
		GameState.unlock(a)
	main = load("res://scenes/main.tscn").instantiate()
	main.show_title = false
	main.start_room = "lab"
	add_child(main)
	await _wait(30)
	p = main.player
	GameState.max_integrity = 99
	for i in SCENES.size():
		if only.is_empty() or str(i) in only:
			await _scene(SCENES[i], i)
	for l in log:
		print(l)
	print("CAPTURES ", ProjectSettings.globalize_path(DIR))
	get_tree().quit()
