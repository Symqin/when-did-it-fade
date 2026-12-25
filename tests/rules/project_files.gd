class_name ProjectFiles
extends RefCounted
## Lists the files of the project and tells where something is mentioned.

const ROOT := "res://"
const SKIPPED_FOLDERS: Array[String] = ["res://.godot", "res://export"]
const TEXT_TYPES: Array[String] = ["gd", "tscn", "tres", "json", "gdshader", "gdshaderinc"]
## The catalogue names every drawing, so being in it does not mean being used.
const CATALOG := "res://assets/art/catalog.json"

var _paths: Array[String] = []
var _texts: Dictionary[String, String] = {}


func _init() -> void:
	_collect(ROOT)
	for path in _paths:
		if path.get_extension() in TEXT_TYPES:
			_texts[path] = FileAccess.get_file_as_string(path)
	for settings: String in ["res://project.godot", "res://export_presets.cfg"]:
		_texts[settings] = FileAccess.get_file_as_string(settings)


## All files of these types, for example ["tscn"], in one folder or in the whole project.
func of_type(types: Array[String], folder := ROOT) -> Array[String]:
	return _paths.filter(func(path: String) -> bool:
		return path.get_extension() in types and path.begins_with(folder))


func text_of(path: String) -> String:
	return _texts[path]


## True when the game mentions a file by its path, its uid or its name in quotes.
func is_used(path: String) -> bool:
	var uid := ResourceUID.path_to_uid(path)
	var words: Array[String] = ['"%s"' % path, '*%s"' % path, '"%s"' % path.get_file().get_basename()]
	if uid != path:
		words.append(uid)
	return _is_mentioned(words, path)


## True when another file of the game uses this class.
func is_class_used(name_of_class: String, path: String) -> bool:
	var word := RegEx.create_from_string("\\b%s\\b" % name_of_class)
	return _users(path).any(func(user: String) -> bool: return word.search(_texts[user]) != null)


func _is_mentioned(words: Array[String], path: String) -> bool:
	for user in _users(path):
		for word in words:
			if word in _texts[user]:
				return true
	return false


## What only a test uses is not used by the game.
func _users(path: String) -> Array[String]:
	return _texts.keys().filter(func(user: String) -> bool:
		return user != path and user != CATALOG and not user.begins_with("res://tests/"))


func _collect(folder: String) -> void:
	for file_name in DirAccess.get_files_at(folder):
		_paths.append(folder.path_join(file_name))
	for child in DirAccess.get_directories_at(folder):
		var path := folder.path_join(child)
		if path not in SKIPPED_FOLDERS:
			_collect(path)
