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
