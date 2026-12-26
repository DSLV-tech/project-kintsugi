extends Node
## Writes build/web/later.pck, the half of the game that is downloaded while the first wing is
## played (scripts/later_pack.gd), and keeps it out of index.pck: its list goes into the "Web"
## preset's exclude_filter. Run by tools/export_web.sh, before the export.
## Run: godot --headless --path . res://tools/web/later_pack.tscn

const OUT := "res://build/web/later.pck"
const PRESETS := "res://export_presets.cfg"
const NEVER := "tests/*, tools/*, docs/*, assets/source/*"  ## in neither pack
## The rooms that can be reached before another wing: they are in index.pck.
const FIRST := ["lab", "ducts", "contain", "workshop", "archive"]


func _ready() -> void:
	var files := _list()
	var packer := PCKPacker.new()
	var err := packer.pck_start(OUT)
	for path in files:
		err = err if err else packer.add_file(path + ".import", path + ".import")
		var import := ConfigFile.new()
		err = err if err else import.load(path + ".import")
		var made := String(import.get_value("remap", "path", ""))
		err = err if err else packer.add_file(made, made)
	err = err if err else packer.flush()
	var presets := ConfigFile.new()
	err = err if err else presets.load(PRESETS)
	for section in presets.get_sections():
		if presets.get_value(section, "name", "") == "Web":
			var kept_out := ", ".join(files).replace("res://", "")
			presets.set_value(section, "exclude_filter", NEVER + ", " + kept_out)
	err = err if err else presets.save(PRESETS)
	if err:
		push_error("later.pck: " + error_string(err))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OUT))
	print("later.pck: %d files" % files.size())
	get_tree().quit(1 if err else 0)


## Every backdrop, music and room tone, less those of the first wing, and the ending's
## pictures (Ending, PastCards).
func _list() -> PackedStringArray:
	var first := ["music_ala", "amb_ala"]
	for id: String in FIRST:
		first.append(RoomsData.ROOMS[id]["backdrop"])
	var out := PackedStringArray()
	for from: Array in [["res://assets/art/", ["bg_", "past_", "ending_"]], ["res://assets/audio/", ["music_", "amb_"]]]:
		for file in DirAccess.get_files_at(from[0]):
			if file.get_extension() in ["png", "ogg"] and not file.get_basename() in first \
					and from[1].any(func(kind: String) -> bool: return file.begins_with(kind)):
				out.append(from[0] + file)
	return out
