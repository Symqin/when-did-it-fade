class_name SpokenTexts
extends RefCounted
## Knows which texts of the game are spoken, and which have to exist in every language.

## Their texts stay English.
const _MENU_FILES: Array[String] = ["title.json", "animation_viewer.json"]
## Scenes with texts of the case that are written nowhere else.
const _SCENES: Array[String] = [
	"res://ui/screens/report_form.tscn", "res://ui/screens/photo_screen.tscn",
	"res://ui/screens/sketch_screen.tscn", "res://ui/parts/save_note.tscn"]
## Entries of the story files with ids, names and titles.
const _NOT_READ: Array[String] = [
	"title", "heading", "name", "id", "value", "room", "mood", "who", "kind", "note", "cutscene",
	"time", "after_suspect", "alone_until", "wrong_photo"]
## Names, and what is written on a button that is the same in every room.
const _ALWAYS_ENGLISH: Array[String] = [
	"Freeze time", "Report", "M.", "The Archivist", "The Careful", "The Comparer", "The Applause",
	"The Later", "The Realist", "The Success"]

static var _scene_text := RegEx.create_from_string("(?m)^text = \"(.+)\"$")


## Finds the spoken lines wherever they are in a story file.
static func find_in(data: Variant) -> Array[String]:
	var texts: Array[String] = []
	if data is Array:
		for item: Variant in data:
			texts.append_array(find_in(item))
	elif data is Dictionary:
		if data.has("who"):
			texts.append(data["text"])
		for key: String in data:
			if key in ["photographer", "archivist"] and data[key] is String:
				if data.has("label"):
					texts.append(data[key])
			else:
				texts.append_array(find_in(data[key]))
	return texts


## What has to exist in every language: everything the player reads in the case itself.
static func find_all() -> Array[String]:
	var texts: Array[String] = [
		QuestionBoard.WRONG_REPLY, PhotoBoard.HALF_RIGHT_REPLY, OrderBoard.ONLY_FIRST_RIGHT,
		OrderBoard.BEGINNING_RIGHT, OrderBoard.ANSWER_TEXT, PhotoBoard.USE_TEXT,
		PhotoBoard.CONNECT_TEXT, OrderBoard.HOW_TO,
		CaseFile.SUMMARY, CaseFile.NO_HOURS]
	for file_name in DirAccess.get_files_at(StoryLibrary.FOLDER):
		if file_name not in _MENU_FILES:
			var content := FileAccess.get_file_as_string(StoryLibrary.FOLDER + file_name)
			_collect(JSON.parse_string(content), texts)
	for path in _SCENES:
		var content := FileAccess.get_file_as_string(path)
		for found in _scene_text.search_all(content):
			_add(found.get_string(1), texts)
	return texts


## Takes every text but ids, names and titles.
static func _collect(data: Variant, texts: Array[String], key := "") -> void:
	if data is Array:
		for item: Variant in data:
			_collect(item, texts, key)
	elif data is Dictionary:
		for entry: String in data:
			if key == "fields":
				_add(entry, texts)
			_collect(data[entry], texts, entry)
	elif data is String and key not in _NOT_READ and data != data.to_lower():
		_add(data, texts)


static func _add(text: String, texts: Array[String]) -> void:
	if text not in _ALWAYS_ENGLISH and text != text.to_lower():
		texts.append(text)
