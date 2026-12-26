class_name LaterPack
extends RefCounted
## On the web the game comes in two packs, so that the title does not wait for all of it:
## index.pck has the first wing, later.pck the backdrops and music of the others and the
## ending's pictures. The page (tools/web/shell.template.html) fetches the second while the
## first is played and leaves it at FILE; what goes in it is tools/web/later_pack.gd's list.
## Everywhere else there is one pack, and nothing here to wait for.

const FILE := "/tmp/later.pck"


## True if `info`'s room can be built now. Mounts the second pack if it has come.
static func ready_for(info: Dictionary) -> bool:
	if not OS.has_feature("web") or ResourceLoader.exists(Art.DIR % String(info["backdrop"])):
		return true
	return FileAccess.file_exists(FILE) and ProjectSettings.load_resource_pack(FILE)
