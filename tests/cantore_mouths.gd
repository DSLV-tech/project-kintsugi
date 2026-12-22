extends Node
## The Cantore's choir mouths (Cantore.Mouth.frames), shut to wide open, side by
## side and enlarged 6x on the room's dark: user://cantore/mouths.png.
## Run: godot --headless --audio-driver Dummy --path . res://tests/cantore_mouths.tscn

func _ready() -> void:
	var f := Cantore.Mouth.frames()
	var s := Cantore.Mouth.SIZE
	var sheet := Image.create(s.x * f.size(), s.y, false, Image.FORMAT_RGBA8)
	sheet.fill(Palette.BG)
	for i in f.size():
		sheet.blend_rect(f[i].get_image(), Rect2i(Vector2i.ZERO, s), Vector2i(i * s.x, 0))
	sheet.resize(sheet.get_width() * 6, sheet.get_height() * 6, Image.INTERPOLATE_NEAREST)
	DirAccess.make_dir_recursive_absolute("user://cantore")
	sheet.save_png("user://cantore/mouths.png")
	print("mouths: ", ProjectSettings.globalize_path("user://cantore/mouths.png"))
	get_tree().quit()
