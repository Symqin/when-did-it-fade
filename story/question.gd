class_name Question
extends RefCounted
## Something the player has to answer at the deduction board. Every kind of question is a
## class of its own: PhotoQuestion, ChoiceQuestion and OrderQuestion.

## Its name in the saved cases. Never change it, or players have to answer once more.
var id: StringName
var title: String
var question: String:
	get:
		return question if quote.is_empty() else tr(question) % tr(quote)
## A sentence of the suspect that the question repeats at its %s, or empty.
var quote := ""
## Shown at the second wrong answer. Where a wrong answer cannot be given twice, at the first.
var nudge: String
## Shown at the one after that. Without it the nudge is said again.
var second_nudge: String
var after: Array[DialogueLine] = []
## Said instead when the case is investigated again after "Freeze time". Without it the
## question is not asked a second time.
var after_again: Array[DialogueLine] = []
## A scene without words behind all that; see CutscenePlace. Mostly empty.
var cutscene: StringName
## Id of the suspect after whom the question is asked. Empty: before all of them.
var after_suspect: StringName
## Id of the suspect who is being questioned. Empty: a question the detectives ask themselves.
var suspect_id: StringName


## How many wrong answers there are before the nudge is given.
func patience() -> int:
	return 1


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
	asked.id = StringName(data["id"])
	asked.nudge = data["nudge"]
	asked.second_nudge = data.get("second_nudge", asked.nudge)
	asked.after = DialogueLine.list_from(data["after"])
	asked.after_again = DialogueLine.list_from(data.get("after_again", []))
	asked.cutscene = StringName(data.get("cutscene", ""))
	asked.after_suspect = StringName(data.get("after_suspect", ""))
	asked._read(data)
	return asked


## After "Freeze time" the detectives still know most answers. They ask only where there is
## something new to say.
func is_asked_again() -> bool:
	return not after_again.is_empty()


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
