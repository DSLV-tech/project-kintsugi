class_name IntroCard
extends Control
## The opening of a new game, about 11 s. Black, and a heart monitor's flatline;
## then the heart starts again, a beep and a spike at a time. At the third beat
## the screen comes on like an old CRT, on Elia's face in Vasca 12 (the intro art
## at twice the size), while the Institute's firmware boots in the corner: a stray
## signal (ECO) flickers through once before it is filtered. A cut to the whole
## room, the last line, and `done`. The title skips it on a key and calls hush().

signal done

const VIEW := Vector2(640, 360)
## The close-up: the part of the intro art (1280x720) shown at twice the size.
const CLOSE := Rect2(180, 90, 640, 360)
## Timeline, s.
const FLAT_AT := 0.15
const FLAT_UNTIL := 1.8
const BEATS := [2.2, 3.25, 4.25, 5.25, 6.25, 7.3, 8.35, 9.4]
const BPM := ["38", "44", "51", "56", "58", "60", "61", "60"]
const POWER_AT := 4.25  ## the third beat
const POWER_TIME := 0.28
const LOG_AT := 4.7
const LOG_EVERY := 0.42
const WIDE_AT := 7.3
const FINAL_AT := 8.4
const END_AT := 10.8
## The monitor trace: the sweep, and the beat's shape (s from the spike, px up).
const SWEEP_FROM := 0.2
const SWEEP_SPEED := 240.0
const SWEEP_GAP := 24.0  ## cleared ahead of the sweep
const TRACE_Y := 180.0
const QRS := [Vector2(-0.16, 0), Vector2(-0.12, 3), Vector2(-0.08, 0), Vector2(-0.03, 0),
	Vector2(-0.015, -4), Vector2(0.0, 42), Vector2(0.022, -12), Vector2(0.045, 0),
	Vector2(0.14, 0), Vector2(0.2, 7), Vector2(0.27, 0)]
## The boot log: label, status. The ECO line shows its own words first.
const LOG := [["SYSTEM REBOOTING...", ""], ["RESINA CONDUTTIVA", "OK"], ["POMPA CARDIACA", "AVVIATA"],
	["NEURAL LINK", "ACTIVE"], ["SEGNALE ESTRANEO", "FILTRATO"], ["FIRMWARE", "OPERATIVO"]]
const ECO_LINE := 4
const ECO_WORDS := "...c'è qualcuno?"
const ECO_HOLD := 0.7
const FINAL := "VASCA 12 · OSPITE RIATTIVATO"

var _t := 0.0
var _art: Texture2D
var _flat: AudioStreamPlayer
var _beat := -1  ## the last beat that has sounded
var _logged := -1  ## the last log line that has started
var _ended := false


func _ready() -> void:
	size = VIEW
	_art = Art.tex("intro") if Art.tex("intro") else Art.tex("bg_lab")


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
		Sfx.play("monitor", 0.0)
	if was < POWER_AT and _t >= POWER_AT:
		Sfx.play("power_on", 0.0)
	while _logged + 1 < LOG.size() and _t >= _line_at(_logged + 1):
		_logged += 1
		Sfx.play("zap" if _logged == ECO_LINE else "blip", 0.1)
	if was < WIDE_AT and _t >= WIDE_AT:
		Sfx.play("zap", 0.0)
	if _t >= END_AT:
		_ended = true
		done.emit()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color.BLACK)
	if _t < POWER_AT:
		_draw_monitor()
		return
	var pulse := _pulse()
	var tint := Color(1, 1, 1).lerp(Color(1.25, 1.18, 1.05), pulse)
	if _t < WIDE_AT:
		var k := clampf((_t - POWER_AT) / POWER_TIME, 0.0, 1.0)
		var h := roundf(lerpf(2.0, VIEW.y, 1.0 - pow(1.0 - k, 3.0)) * 0.5) * 2.0
		var y0 := (VIEW.y - h) * 0.5
		var flash := Color(1, 1, 1).lerp(Color(2.2, 2.2, 2.2), 1.0 - k)
		draw_texture_rect_region(_art, Rect2(0, y0, VIEW.x, h),
			Rect2(CLOSE.position + Vector2(0, y0), Vector2(CLOSE.size.x, h)), tint * flash)
		for y in range(int(y0), int(y0 + h), 2):  # scanlines on the close-up
			draw_rect(Rect2(0, y, VIEW.x, 1), Color(0, 0, 0, 0.14))
	else:
		var glitch := _t - WIDE_AT < 0.14
		var strips := 6 if glitch else 1
		for s in strips:
			var sy := VIEW.y * s / strips
			var sh := VIEW.y / strips
			var dx := (float((s * 37 + 11) % 13) - 6.0) if glitch else 0.0
			draw_texture_rect_region(_art, Rect2(dx, sy, VIEW.x, sh), Rect2(0, sy * 2.0, 1280, sh * 2.0), tint)
	_draw_log()
	_draw_final()


## The flatline and the first beats, and the face for a blink at each beat.
func _draw_monitor() -> void:
	if _beat >= 0 and _t - BEATS[_beat] < 0.08:
		draw_texture_rect_region(_art, Rect2(Vector2.ZERO, VIEW), CLOSE, Color(0.2, 0.2, 0.22))
	var dim := Color(Palette.FIRMWARE, 0.55)
	_text(Vector2(14, 22), "VASCA 12 · MONITOR OSPITE", dim)
	var bpm: String = "---" if _beat < 0 else BPM[_beat]
	_text(Vector2(VIEW.x - 14 - _width("BPM " + bpm), 22), "BPM " + bpm, dim)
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
		var c := Color(Palette.FIRMWARE, (4.0 - floorf(age * 4.0)) / 4.0)
		if behind < 3.0:
			c = Color("e6fffb")
		var top := y if is_nan(prev) else minf(y, prev)
		var bottom := y if is_nan(prev) else maxf(y, prev)
		draw_rect(Rect2(x, top, 1, bottom - top + 1), c)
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


func _draw_log() -> void:
	var x0 := 14.0
	var x1 := 236.0
	if _logged >= 0:  # a dark panel, so the log reads over the picture
		draw_rect(Rect2(x0 - 6, 11, x1 - x0 + 12, _logged * 13 + 16), Color(0, 0, 0, 0.55))
	for i in _logged + 1:
		var y := 22.0 + i * 13.0
		var since := _t - _line_at(i)
		if i == ECO_LINE:
			if since < ECO_HOLD:
				# The stray signal: ECO's words, shaking, before the firmware filters them.
				var dx := float(int(_t * 30.0) % 3 - 1) * 2.0
				_text(Vector2(x0 + dx, y), ECO_WORDS, Palette.ECO)
				continue
			since -= ECO_HOLD
		var label: String = LOG[i][0]
		var status: String = LOG[i][1]
		var shown := clampi(int(since * 70.0), 0, label.length())
		_text(Vector2(x0, y), label.substr(0, shown), Palette.FIRMWARE)
		if status != "" and shown == label.length() and since > 0.25:
			var sx := x1 - _width(status)
			var dots := ""
			var from := x0 + _width(label) + 4.0
			while from + _width(dots + ".") < sx - 4.0:
				dots += "."
			_text(Vector2(from, y), dots, Color(Palette.FIRMWARE, 0.4))
			_text(Vector2(sx, y), status, Color("e6fffb"))


func _draw_final() -> void:
	if _t < FINAL_AT:
		return
	var shown := clampi(int((_t - FINAL_AT) * 26.0), 0, FINAL.length())
	var size2 := Fonts.BODY * 2
	var w := Fonts.mono().get_string_size(FINAL, HORIZONTAL_ALIGNMENT_LEFT, -1, size2).x
	var at := Vector2(roundf((VIEW.x - w) * 0.5), 322)
	draw_string(Fonts.mono(), at + Vector2(1, 1), FINAL.substr(0, shown), HORIZONTAL_ALIGNMENT_LEFT, -1,
		size2, Color(0, 0, 0, 0.9))
	draw_string(Fonts.mono(), at, FINAL.substr(0, shown), HORIZONTAL_ALIGNMENT_LEFT, -1, size2, Palette.FIRMWARE)


func _text(at: Vector2, s: String, c: Color) -> void:
	draw_string(Fonts.mono(), at + Vector2(1, 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, Color(0, 0, 0, 0.9))
	draw_string(Fonts.mono(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY, c)


func _width(s: String) -> float:
	return Fonts.mono().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.BODY).x
