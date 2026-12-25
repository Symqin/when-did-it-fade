class_name OrderQuestion
extends Question
## A question that is answered by putting things in order: words, or views out of windows.

## Ids of the things in the order in which they lie on the board at first.
var ids: Array[StringName] = []
## Ids in the right order.
var answer: Array[StringName] = []

## Id to words. Empty when the things are windows.
var _words: Dictionary[StringName, String] = {}


func has_windows() -> bool:
	return _words.is_empty()


func words_of(id: StringName) -> String:
	return _words.get(id, "")


## Windows come from several rooms, so they are not among the photos of this one.
func photos_from(story: StoryLibrary, _taken: Array[Photo]) -> Array[Photo]:
	if has_windows():
		return story.find_windows(ids)
	var none: Array[Photo] = []
	return none


func find_problems(_photo_ids: Array[StringName]) -> Array[String]:
	var problems: Array[String] = []
	if ids.size() < 2 or ids == answer:
		problems.append("there is nothing to put in order")
	if ids.size() != answer.size() or not ids.all(
			func(id: StringName) -> bool: return id in answer):
		problems.append("the right order does not have the same things")
	return problems


func _read(data: Dictionary) -> void:
	answer = _ids_from(data["answer"])
	ids = _ids_from(data.get("windows", []))
	for item: Dictionary in data.get("items", []):
		var id := StringName(item["id"])
		ids.append(id)
		_words[id] = item["text"]
