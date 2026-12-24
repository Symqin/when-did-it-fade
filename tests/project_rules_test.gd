class_name ProjectRulesTest
extends RefCounted
## Keeps the project clean: the house rules of docs/ARCHITECTURE.md that a program can check.

## Scripts that may paint by hand, and why no node can do it for them.
const MAY_DRAW: Dictionary[String, String] = {
	"res://ui/theme/ink_box.gd": "a StyleBox of the Theme; Godot asks it to draw, it is no node",
	"res://ui/theme/ruled_box.gd": "a StyleBox of the Theme; Godot asks it to draw, it is no node",
}
## Scripts that may make nodes in code, and why a scene cannot hold them.
const MAY_MAKE_NODES: Dictionary[String, String] = {}
const SCENE_FOLDERS: Array[String] = ["res://stage/", "res://ui/"]
const ASSET_TYPES: Array[String] = ["webp", "png", "svg", "ogg", "wav", "ttf"]
const PORTRAIT := "res://assets/art/portraits/portrait_%s_"

var _check: Check
var _files := ProjectFiles.new()


func run(check: Check) -> void:
	_check = check
	for scene in _files.of_type(["tscn"]):
		_test_scene(scene)
	for path in _files.of_type(["tscn", "tres"]):
		_test_links(path)
	for folder in SCENE_FOLDERS:
		for script in _files.of_type(["gd"], folder):
			_test_uses_scenes(script)
	var style := ScriptStyle.new()
	for script in _files.of_type(["gd"]):
		for problem in style.problems_in(_files.text_of(script)):
			_report(script, problem)
	_test_nothing_is_left_over()
	_test_allow_lists_are_needed()


func _test_scene(path: String) -> void:
	var scene := load(path) as PackedScene
	_check.is_true(scene != null and scene.can_instantiate(), path + " can be opened")
	if scene != null and scene.can_instantiate():
		scene.instantiate().free()
	for found in _find_all('\\[node name="([^"]+)"', _files.text_of(path)):
		if _find_all("^[A-Z][A-Za-z0-9]*$", found.get_string(1)).is_empty():
			_report(path, "has a node whose name is not in PascalCase: " + found.get_string(1))


func _test_links(path: String) -> void:
	for link in ResourceLoader.get_dependencies(path):
		var target := link.get_slice("::", 2) if "::" in link else link
		_check.is_true(ResourceLoader.exists(target), "%s needs %s" % [path, target])


func _test_uses_scenes(path: String) -> void:
	var text := _files.text_of(path)
	if "\nfunc _draw(" in text and not MAY_DRAW.has(path):
		_report(path, "paints with _draw; use nodes in a scene")
	if MAY_MAKE_NODES.has(path):
		return
	for found in _find_all("\\b([A-Z]\\w*)\\.new\\(", text):
		if _is_node_class(found.get_string(1)):
			_report(path, "makes a %s in code; put it into a scene" % found.get_string(1))


func _test_nothing_is_left_over() -> void:
	for asset in _files.of_type(ASSET_TYPES):
		_check.is_true(_files.is_used(asset) or _is_face_of_a_speaker(asset), asset + " is not used")
	for script in _files.of_type(["gd"]):
		if script.begins_with("res://tests/"):
			continue
		var names := _find_all("(?m)^class_name (\\w+)", _files.text_of(script))
		var is_used := _files.is_used(script) or (
				not names.is_empty() and _files.is_class_used(names[0].get_string(1), script))
		_check.is_true(is_used, script + " is not used")


## An exception that nobody needs any more would hide the next mistake.
func _test_allow_lists_are_needed() -> void:
	for path in MAY_DRAW:
		_check.is_true(
				FileAccess.file_exists(path) and "\nfunc _draw(" in _files.text_of(path),
				path + " does not draw and can leave the allow-list")
	for path in MAY_MAKE_NODES:
		_check.is_true(FileAccess.file_exists(path), path + " is gone; tidy the allow-list")


## Whoever speaks has a face for every mood, for the writers to choose from.
func _is_face_of_a_speaker(path: String) -> bool:
	for story_file in _files.of_type(["json"], "res://story/"):
		for found in _find_all('"who": "(\\w+)"', _files.text_of(story_file)):
			if path.begins_with(PORTRAIT % found.get_string(1)):
				return true
	return false


func _is_node_class(name_of_class: String) -> bool:
	for entry in ProjectSettings.get_global_class_list():
		if entry["class"] == name_of_class:
			return _is_node_class(entry["base"])
	return ClassDB.class_exists(name_of_class) and (
			name_of_class == "Node" or ClassDB.is_parent_class(name_of_class, "Node"))


func _report(path: String, problem: String) -> void:
	_check.is_true(false, "%s %s" % [path, problem])


func _find_all(pattern: String, text: String) -> Array[RegExMatch]:
	return RegEx.create_from_string(pattern).search_all(text)
