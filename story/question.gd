class_name Question
extends RefCounted
## Something the player has to answer at the deduction board. Every kind of question is a
## class of its own: PhotoQuestion, ChoiceQuestion and OrderQuestion.

var title: String
var question: String
## Shown from the first wrong answer on.
var nudge: String
var after: Array[DialogueLine] = []
## Id of the suspect after whom the question is asked. Empty: before all of them.
var after_suspect: StringName
## Id of the suspect who is being questioned. Empty: a question the detectives ask themselves.
var suspect_id: StringName


## The entry "kind" in the story file says which kind of question it is.
static func from_dict(data: Dictionary) -> Question:
	var asked: Question
	match data.get("kind", "photos"):
		"choice":
			asked = ChoiceQuestion.new()
		"order":
			asked = OrderQuestion.new()
		_:
			asked = PhotoQuestion.new()
	asked.title = "Deduction board"
	asked.question = data["question"]
	asked.nudge = data["nudge"]
	asked.after = DialogueLine.list_from(data["after"])
	asked.after_suspect = StringName(data.get("after_suspect", ""))
	asked._read(data)
	return asked


## The photos on the board. taken are those of the room in which it is asked.
func photos_from(_story: StoryLibrary, taken: Array[Photo]) -> Array[Photo]:
	return taken


## One sentence for each mistake in the story file.
func find_problems(_photo_ids: Array[StringName]) -> Array[String]:
	return []


## Reads what only this kind of question has.
func _read(_data: Dictionary) -> void:
	pass


static func _ids_from(items: Array) -> Array[StringName]:
	var ids: Array[StringName] = []
	for item: String in items:
		ids.append(StringName(item))
	return ids
