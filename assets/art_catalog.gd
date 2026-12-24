class_name ArtCatalog
extends RefCounted
## Finds drawings by name and knows where each one sits around its own origin.
##
## Characters are built from many small drawings. catalog.json stores, for each
## of them, the rectangle it covers in the units it was drawn in, so that
## a drawing can be placed by its joint and not by its corner.

const CATALOG_PATH := "res://assets/art/catalog.json"

static var _entries: Dictionary = {}


static func has(id: StringName) -> bool:
	_load_once()
	return _entries.has(String(id))


static func texture(id: StringName) -> Texture2D:
	return load(_entry(id)["file"])


## The rectangle the drawing covers, relative to its origin, in drawing units.
static func rect(id: StringName) -> Rect2:
	var entry := _entry(id)
	return Rect2(entry["x"], entry["y"], entry["w"], entry["h"])


static func _entry(id: StringName) -> Dictionary:
	_load_once()
	assert(_entries.has(String(id)), "No drawing called '%s'" % id)
	return _entries[String(id)]


static func _load_once() -> void:
	if _entries.is_empty():
		_entries = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
