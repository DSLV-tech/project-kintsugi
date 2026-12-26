extends Node
## Writes the loading page (tools/web/shell.html) from shell.template.html, with the
## title's own logotype inside it: the letters broken along the crack, and the gold apart, which
## the page lets in from the left as the game downloads. Behind it the title's painting, and
## the gold in Elia (its GoldSeams mask, painted) apart, which beats.
## Also, in build/web, the cover of a shared link (condividi.jpg) and the icons of the installed app.
## Run: godot --headless --path . res://tools/web/shell_images.tscn

const DIR := "res://tools/web/"


func _ready() -> void:
	var b := TitleLogo.build()
	var letters: Image = b["upper"]
	letters.blend_rect(b["lower"], Rect2i(Vector2i.ZERO, letters.get_size()), Vector2i.ZERO)
	_cover(letters, b["seam"]).save_jpg("res://build/web/condividi.jpg", 0.88)
	for side in [192, 512]:
		var icon := Image.new()
		icon.load_svg_from_buffer(FileAccess.get_file_as_bytes("res://icon.svg"), side / 128.0)
		icon.save_png("res://build/web/icon-%d.png" % side)
	var page := FileAccess.get_file_as_string(DIR + "shell.template.html")
	page = page.replace("%LETTERS%", _uri(letters)).replace("%SEAM%", _uri(b["seam"]))
	var room := Image.load_from_file("res://assets/art/title.png")
	page = page.replace("%ROOM%", "data:image/webp;base64," + Marshalls.raw_to_base64(room.save_webp_to_buffer(true, 0.8)))
	page = page.replace("%GOLD%", _uri(_gold()))
	page = page.replace("%W%", str(letters.get_width())).replace("%H%", str(letters.get_height()))
	FileAccess.open(DIR + "shell.html", FileAccess.WRITE).store_string(page)
	get_tree().quit()


## The painting, darker on the left, with the logotype three times its size.
func _cover(letters: Image, seam: Image) -> Image:
	var img := Image.load_from_file("res://assets/art/title.png").get_region(Rect2i(0, 24, 1280, 672))
	for x in img.get_width():
		var light := lerpf(0.35, 1.0, smoothstep(0.3, 0.75, float(x) / img.get_width()))
		for y in img.get_height():
			img.set_pixel(x, y, img.get_pixel(x, y) * Color(light, light, light))
	img.convert(Image.FORMAT_RGBA8)
	var logo: Image = letters.duplicate()
	logo.blend_rect(seam, Rect2i(Vector2i.ZERO, seam.get_size()), Vector2i.ZERO)
	logo.resize(logo.get_width() * 3, logo.get_height() * 3, Image.INTERPOLATE_NEAREST)
	img.blend_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), Vector2i(48, (img.get_height() - logo.get_height()) / 2))
	img.convert(Image.FORMAT_RGB8)
	return img


func _gold() -> Image:
	var img := Image.load_from_file("res://assets/art/title_seams.png")
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			img.set_pixel(x, y, Color(Color("ffe3a1"), img.get_pixel(x, y).r))
	return img


func _uri(img: Image) -> String:
	return "data:image/png;base64," + Marshalls.raw_to_base64(img.save_png_to_buffer())
