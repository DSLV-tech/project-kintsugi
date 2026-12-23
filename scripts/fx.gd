class_name Fx
## Small shared visual helpers: the pixel-art light texture and particle bursts.

static var _light_tex: Texture2D


static func light_texture() -> Texture2D:
	# Banded radial light with ordered dithering between the bands, the way pixel
	# art paints a glow, instead of a smooth gradient. Used for lights and glows.
	if _light_tex == null:
		const N := 64
		const BANDS := 5
		var bayer := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
		var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
		for y in N:
			for x in N:
				var d := Vector2(x + 0.5 - N * 0.5, y + 0.5 - N * 0.5).length() / (N * 0.5)
				var v := clampf(1.0 - d, 0.0, 1.0)
				v = v * v * BANDS
				var level := floorf(v)
				if v - level > (bayer[(y % 4) * 4 + x % 4] + 0.5) / 16.0:
					level += 1.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(level / BANDS, 0.0, 1.0)))
		_light_tex = ImageTexture.create_from_image(img)
	return _light_tex


static func make_light(color: Color, energy: float, scale: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = light_texture()
	l.color = color
	l.energy = energy
	l.texture_scale = scale
	return l


static func burst(parent: Node, pos: Vector2, color: Color, amount: int, speed: float = 90.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = 0.6
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 260)
	p.scale_amount_min = 1.0  # one world pixel: chunky, like the sprites
	p.scale_amount_max = 1.0
	p.color = color
	p.position = pos
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(1.0, false).timeout.connect(p.queue_free)
