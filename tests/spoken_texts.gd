class_name SpokenTexts
extends RefCounted
## Knows which texts in a story file are spoken, as opposed to labels and questions.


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


## What has to exist in every language: the spoken lines, hints, statements and messages.
static func find_all() -> Array[String]:
	var texts: Array[String] = [
		QuestionBoard.WRONG_REPLY, PhotoBoard.HALF_RIGHT_REPLY, OrderBoard.ONLY_FIRST_RIGHT,
		OrderBoard.BEGINNING_RIGHT]
	for file_name in DirAccess.get_files_at(StoryLibrary.FOLDER):
		var content := FileAccess.get_file_as_string(StoryLibrary.FOLDER + file_name)
		var data: Dictionary = JSON.parse_string(content)
		texts.append_array(find_in(data))
		texts.append_array(_find_unmarked(data))
	return texts


## What somebody says or writes, although no "who" stands beside it.
static func _find_unmarked(data: Variant) -> Array[String]:
	var texts: Array[String] = []
	if data is Array:
		for item: Variant in data:
			texts.append_array(_find_unmarked(item))
	elif data is Dictionary:
		for key: String in data:
			if key in ["nudge", "second_nudge", "statement_nudge", "invitation", "last_answer",
					"first_try", "message", "message_after_cheering", "reply", "quote"] and data[key] is String:
				texts.append(data[key])
			elif key in ["statements", "items"] and data[key] is Array:
				for item: Dictionary in data[key]:
					if item.has("text"):
						texts.append(item["text"])
				texts.append_array(_find_unmarked(data[key]))
			else:
				texts.append_array(_find_unmarked(data[key]))
	return texts
