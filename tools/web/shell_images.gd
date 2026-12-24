extends Node
## Writes the loading page (tools/web/shell.html) from shell.template.html, with the
## title's own logotype inside it: the letters broken along the crack, and the gold apart, which
## the page lets in from the left as the game downloads.
## Run: godot --headless --path . res://tools/web/shell_images.tscn

const DIR := "res://tools/web/"


func _ready() -> void:
	var b := TitleLogo.build()
	var letters: Image = b["upper"]
	letters.blend_rect(b["lower"], Rect2i(Vector2i.ZERO, letters.get_size()), Vector2i.ZERO)
	var page := FileAccess.get_file_as_string(DIR + "shell.template.html")
	page = page.replace("%LETTERS%", _uri(letters)).replace("%SEAM%", _uri(b["seam"]))
	page = page.replace("%W%", str(letters.get_width())).replace("%H%", str(letters.get_height()))
	FileAccess.open(DIR + "shell.html", FileAccess.WRITE).store_string(page)
	get_tree().quit()


func _uri(img: Image) -> String:
	return "data:image/png;base64," + Marshalls.raw_to_base64(img.save_png_to_buffer())
