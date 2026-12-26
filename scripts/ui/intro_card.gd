class_name IntroCard
extends Control
## The opening of a new game, about 13 s, told by the gold in Elia (GoldSeams):
##   1. a heart monitor's flatline, a man lying there hardly seen behind it; then the heart
##      starts again, and at every beat the gold in him lights him up;
##   2. at the third beat the screen comes on like an old CRT; the picture runs from his
##      hand up to his face (the intro art at twice the size) while the Institute's
##      firmware boots in the corner;
##   3. a stray signal: ECO speaks, close on the face, and is filtered;
##   4. the whole room, the last line, then the light goes and the gold after it: `done`.
## The title skips it on a key and calls hush().

signal done

const VIEW := Vector2(640, 360)
## Parts of the intro art, texels. Shown at whole multiples only, so its pixels stay even.
const HAND := Vector2(420, 187)  ## where the run to the face starts and ends, 640x360
const FACE := Vector2(180, 90)
const NEAR := Rect2(290, 128, 320, 180)  ## at four times the size
const WIDE := Rect2(0, 88, 1280, 458)  ## the painted band, without its own borders
## Timeline, s.
const FLAT_AT := 0.15
const FLAT_UNTIL := 1.8
const BEATS := [2.2, 3.3, 4.3, 5.25, 6.2, 7.15, 8.1, 9.05, 10.0, 11.0, 12.0]
const BPM := ["38", "44", "51", "56", "58", "60", "61", "60", "61", "60", "60"]
const POWER_AT := 4.3  ## the third beat
const POWER_TIME := 0.28
const DRIFT_FROM := Vector2(300, 150)  ## behind the monitor the picture drifts from here to the face
const RUN_AT := 4.5  ## from the hand to the face
const RUN_TIME := 1.8
const LOG_AT := 4.7
const LOG_EVERY := 0.42
const WIDE_AT := 9.05  ## a beat
const FINAL_AT := 9.6
const DARK_AT := 12.0  ## the last beat: the room goes, the gold stays a little longer
const DARK_TIME := 0.7
const END_AT := 13.0
const GLITCH := 0.14  ## s, at each cut
## The monitor trace: the sweep, and the beat's shape (s from the spike, px up).
const SWEEP_FROM := 0.2
const SWEEP_SPEED := 240.0
const SWEEP_GAP := 24.0  ## cleared ahead of the sweep
const TRACE_Y := 190.0
const GRID := 20
const QRS := [Vector2(-0.16, 0), Vector2(-0.12, 4), Vector2(-0.08, 0), Vector2(-0.03, 0),
	Vector2(-0.015, -6), Vector2(0.0, 64), Vector2(0.022, -18), Vector2(0.045, 0),
	Vector2(0.14, 0), Vector2(0.2, 10), Vector2(0.27, 0)]
## The boot log: label, status. The ECO line is held back while ECO speaks.
const LOG := [["SYSTEM REBOOTING...", ""], ["RESINA CONDUTTIVA", "OK"], ["POMPA CARDIACA", "AVVIATA"],
	["NEURAL LINK", "ACTIVE"], ["SEGNALE ESTRANEO", "FILTRATO"], ["FIRMWARE", "OPERATIVO"]]
const ECO_LINE := 4
const ECO_WORDS := "...c'è qualcuno?"
const ECO_HOLD := 1.5
const FINAL := "VASCA 12 · OSPITE RIATTIVATO"
const SKIP_AT := 0.8  ## when the line that says it can be skipped shows

var _t := 0.0
var _art: Texture2D
var _seams: GoldSeams
var _ink: Control  ## the writing, over the gold
var _flat: AudioStreamPlayer
var _beat := -1  ## the last beat that has sounded
var _logged := -1  ## the last log line that has started
var _ended := false


func _ready() -> void:
	size = VIEW
	_art = Art.tex("intro") if Art.tex("intro") else Art.tex("bg_lab")
	_seams = GoldSeams.new("intro")
	add_child(_seams)
	_ink = Control.new()
	_ink.size = VIEW
	_ink.draw.connect(_draw_ink)
	add_child(_ink)


## Stops the flatline at once (a skip, while the screen fades out).
func hush() -> void:
	if _flat and _flat.stream == Sfx.sounds().get("flatline"):
		_flat.stop()
	_ended = true


func _process(delta: float) -> void:
	if _ended:
		return
	var was := _t
	_t += delta
	if was < FLAT_AT and _t >= FLAT_AT:
		_flat = Sfx.play("flatline", 0.0)
	if was < FLAT_UNTIL and _t >= FLAT_UNTIL and _flat and _flat.stream == Sfx.sounds().get("flatline"):
		_flat.stop()
	if _beat + 1 < BEATS.size() and _t >= BEATS[_beat + 1]:
		_beat += 1
		_seams.beat()
		Sfx.play("monitor", 0.0)
	if was < POWER_AT and _t >= POWER_AT:
		Sfx.play("power_on", 0.0)
	while _logged + 1 < LOG.size() and _t >= _line_at(_logged + 1):
		_logged += 1
		Sfx.play("zap" if _logged == ECO_LINE else "blip", 0.1)
	for cut: float in [_line_at(ECO_LINE) + ECO_HOLD, WIDE_AT]:
		if was < cut and _t >= cut:
			Sfx.play("zap", 0.0)
	if _t >= END_AT:
		_ended = true
		done.emit()
	_seams.steady = 0.0 if _t < POWER_AT else 0.25 * (1.0 - _dark(0.4))
	_seams.place(_shot()[0], _shot()[1])
	queue_redraw()
	_ink.queue_redraw()


## ECO is speaking: close on the face.
func _near() -> bool:
	return _t >= _line_at(ECO_LINE) and _t < _line_at(ECO_LINE) + ECO_HOLD


## The room's light going at the end, 0..1, `late` seconds after DARK_AT.
func _dark(late := 0.0) -> float:
	return clampf((_t - DARK_AT - late) / DARK_TIME, 0.0, 1.0)


## What is framed now: where on the screen, which part of the art.
func _shot() -> Array[Rect2]:
	if _t >= WIDE_AT:
		var h := WIDE.size.y * 0.5
		return [Rect2(0, roundf((VIEW.y - h) * 0.5), VIEW.x, h), WIDE]
	if _near():
		return [Rect2(Vector2.ZERO, VIEW), NEAR]
	var at := DRIFT_FROM.lerp(FACE, _t / POWER_AT).round()
	if _t >= POWER_AT:
		at = HAND.lerp(FACE, smoothstep(0.0, 1.0, (_t - RUN_AT) / RUN_TIME)).round()
	return [Rect2(Vector2.ZERO, VIEW), Rect2(at, VIEW)]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color.BLACK)
	if _t < POWER_AT:
		_draw_monitor()
		return
	var shot := _shot()
	var dst := shot[0]
	var src := shot[1]
	var tint := Color.WHITE.lerp(Color(1.25, 1.18, 1.05), _pulse())
	if _t - POWER_AT < POWER_TIME:  # the tube opens from a line
		var k := (_t - POWER_AT) / POWER_TIME
		var h := roundf(lerpf(2.0, VIEW.y, 1.0 - pow(1.0 - k, 3.0)) * 0.5) * 2.0
		var y0 := (VIEW.y - h) * 0.5
		dst = Rect2(0, y0, VIEW.x, h)
		src = Rect2(src.position + Vector2(0, y0), Vector2(src.size.x, h))
		tint *= Color(2.2, 2.2, 2.2).lerp(Color.WHITE, k)
	var light := 1.0 - _dark()
	tint *= Color(light, light, light)
	var strips := 6 if _since_cut() < GLITCH else 1
	for s in strips:
		var dx := float((s * 37 + 11) % 13) - 6.0 if strips > 1 else 0.0
		var part := Vector2(1.0, 1.0 / strips)
		draw_texture_rect_region(_art, Rect2(dst.position + Vector2(dx, dst.size.y * s / strips), dst.size * part),
			Rect2(src.position + Vector2(0, src.size.y * s / strips), src.size * part), tint)
	if _t < WIDE_AT:  # still on the monitor: scanlines
		for y in range(int(dst.position.y), int(dst.end.y), 2):
			draw_rect(Rect2(0, y, VIEW.x, 1), Color(0, 0, 0, 0.14))


## Seconds since the picture last cut to another.
func _since_cut() -> float:
	var since := 99.0
	for cut: float in [_line_at(ECO_LINE), _line_at(ECO_LINE) + ECO_HOLD, WIDE_AT]:
		if _t >= cut:
			since = minf(since, _t - cut)
	return since


## The flatline and the first beats, on a ruled screen; the gold beats behind it.
func _draw_monitor() -> void:
	var k := 0.26 * smoothstep(0.0, 0.7, _t)
	if _beat >= 0:
		k += 0.4 * exp(-(_t - BEATS[_beat]) / 0.3)
	draw_texture_rect_region(_art, _shot()[0], _shot()[1], Color(k, k, k * 1.1))
	var rule := Color(Palette.FIRMWARE, 0.07)
	for x in range(0, int(VIEW.x), GRID):
		draw_rect(Rect2(x, 0, 1, VIEW.y), rule)
	for y in range(int(TRACE_Y) % GRID, int(VIEW.y), GRID):
		draw_rect(Rect2(0, y, VIEW.x, 1), rule)


func _draw_ink() -> void:
	if _t < POWER_AT:
		_ink_monitor()
	elif _near():
		_ink_eco()
	elif _t < WIDE_AT:
		_ink_log()
	_ink_final()
	if _t >= SKIP_AT and _t < DARK_AT:
		var skip := "%s Salta" % Keys.go()
		_text(Vector2(VIEW.x - 14 - _width(skip, _k()), 348), skip,
			Palette.TEXT if _t >= POWER_AT and _t < WIDE_AT else Palette.TEXT_DIM, _k())


## Small writing is twice as large for a finger's screen (Fonts.reading).
func _k() -> int:
	return Fonts.reading() / Fonts.BODY


func _ink_monitor() -> void:
	_text(Vector2(14, 14 + 8 * _k()), "VASCA 12 · MONITOR OSPITE", Color(Palette.FIRMWARE, 0.7), _k())
	var alive := _beat >= 0
	_text(Vector2(14, 14 + 22 * _k()), "RITMO RILEVATO" if alive else "RITMO ASSENTE",
		Palette.FIRMWARE if alive else Palette.HOSTILE, _k())
	var bpm := "BPM " + (String(BPM[_beat]) if alive else "---")
	_text(Vector2(VIEW.x - 14 - _width(bpm, 2), 30), bpm, Palette.FIRMWARE, 2)
	if _t < SWEEP_FROM:
		return
	var head := (_t - SWEEP_FROM) * SWEEP_SPEED
	var prev := NAN
	for x in int(VIEW.x):
		var behind := fposmod(head - x, VIEW.x)  # px since the sweep passed x
		var written := _t - behind / SWEEP_SPEED
		if behind > VIEW.x - SWEEP_GAP or written < SWEEP_FROM:
			prev = NAN
			continue
		var y := roundf(TRACE_Y - _trace(written))
		var age := behind / VIEW.x
		var a := (4.0 - floorf(age * 4.0)) / 4.0
		var c := Color("e6fffb") if behind < 3.0 else Color(Palette.FIRMWARE, a)
		var top := y if is_nan(prev) else minf(y, prev)
		var bottom := y if is_nan(prev) else maxf(y, prev)
		_ink.draw_rect(Rect2(x, top - 2, 1, bottom - top + 6), Color(Palette.FIRMWARE, 0.16 * a))  # the phosphor's glow
		_ink.draw_rect(Rect2(x, top, 1, bottom - top + 2), c)
		prev = y


func _trace(t: float) -> float:
	for b: float in BEATS:
		var dt := t - b
		if dt > QRS[0].x and dt < QRS[-1].x:
			for i in QRS.size() - 1:
				var a: Vector2 = QRS[i]
				var c: Vector2 = QRS[i + 1]
				if dt <= c.x:
					return lerpf(a.y, c.y, (dt - a.x) / (c.x - a.x))
	return 0.0


## Each beat brightens the picture a little, warm, like the gold in him.
func _pulse() -> float:
	if _beat < 0:
		return 0.0
	return exp(-(_t - BEATS[_beat]) / 0.12) * 0.6


## When log line i starts: the ECO line holds the ones after it back while it flickers.
func _line_at(i: int) -> float:
	return LOG_AT + i * LOG_EVERY + (ECO_HOLD if i > ECO_LINE else 0.0)


## The stray signal: ECO's words, shaking, before the firmware filters them.
func _ink_eco() -> void:
	var dx := float(int(_t * 30.0) % 3 - 1) if _since_cut() < 0.5 else 0.0
	_ink.draw_rect(Rect2(0, 292, VIEW.x, 40), Color(0, 0, 0, 0.55))
	_text(Vector2(roundf((VIEW.x - _width(ECO_WORDS, 2)) * 0.5) + dx, 318), ECO_WORDS, Palette.ECO, 2)


func _ink_log() -> void:
	var x0 := 14.0
	var k := _k()
	var x1 := x0 + 222.0 * k
	if _logged >= 0:  # a dark panel, so the log reads over the picture
		_ink.draw_rect(Rect2(x0 - 6, 9, x1 - x0 + 12, _logged * 13 * k + 7 + 13 * k), Color(0, 0, 0, 0.7))
	for i in _logged + 1:
		var y := 14.0 + 8.0 * k + i * 13.0 * k
		var since := _t - _line_at(i) - (ECO_HOLD if i == ECO_LINE else 0.0)
		var label: String = LOG[i][0]
		var status: String = LOG[i][1]
		var shown := clampi(int(since * 70.0), 0, label.length())
		_text(Vector2(x0, y), label.substr(0, shown), Palette.FIRMWARE, k)
		if status != "" and shown == label.length() and since > 0.25:
			var sx := x1 - _width(status, k)
			var dots := ""
			var from := x0 + _width(label, k) + 4.0
			while from + _width(dots + ".", k) < sx - 4.0:
				dots += "."
			_text(Vector2(from, y), dots, Color(Palette.FIRMWARE, 0.4), k)
			_text(Vector2(sx, y), status, Color("e6fffb"), k)


func _ink_final() -> void:
	if _t < FINAL_AT:
		return
	var shown := clampi(int((_t - FINAL_AT) * 26.0), 0, FINAL.length())
	_text(Vector2(roundf((VIEW.x - _width(FINAL, 2)) * 0.5), 326), FINAL.substr(0, shown),
		Color(Palette.FIRMWARE, 1.0 - _dark()), 2)


func _text(at: Vector2, s: String, c: Color, times := 1) -> void:
	var px := Fonts.BODY * times
	_ink.draw_string(Fonts.mono(), at + Vector2(1, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(0, 0, 0, 0.9 * c.a))
	_ink.draw_string(Fonts.mono(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)


func _width(s: String, times := 1) -> float:
	return Fonts.mono().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY * times).x
