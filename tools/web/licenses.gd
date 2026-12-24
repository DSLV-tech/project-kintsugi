extends SceneTree
## Writes the licences of Godot and of what it is built with, which must go with every
## copy of the game: the credits page only points at this file.
## Run: godot --headless --path . --script res://tools/web/licenses.gd -- <file>


func _init() -> void:
	var out := PackedStringArray(["Project Kintsugi usa Godot Engine (https://godotengine.org).", "",
		Engine.get_license_text(), "", "Componenti di terze parti dentro Godot", ""])
	for part: Dictionary in Engine.get_copyright_info():
		out.append("- " + String(part["name"]))
		for piece: Dictionary in part["parts"]:
			for who: String in piece["copyright"]:
				out.append("    (c) " + who)
			out.append("    Licenza: " + String(piece["license"]))
	var texts := Engine.get_license_info()
	for id: String in texts:
		out.append_array(["", "=== " + id + " ===", "", String(texts[id])])
	FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE).store_string("\n".join(out) + "\n")
	quit()
