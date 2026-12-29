class_name Suspect
extends RefCounted
## Somebody the detectives question. The right photo or note clears them.

const TITLE := "Question %s"
## Holds %s for the untrue sentence.
const WHICH_PHOTO := "\"%s\" Which photo shows that this is not true?"
const WHICH_NOTE := "\"%s\" Which note shows that this is not true?"

## Name of the drawing: careful, mirror, applause, later, clockman or trophy.
var id: StringName
var name: String
## Said as soon as the detectives come in, by somebody who cannot wait to be asked.
var greeting: Array[DialogueLine]
var testimony: Array[DialogueLine]
## Asks for the sentence that is not true. Null when the suspect makes no statements.
var statements: ChoiceQuestion
var question: Question
var cleared: Array[DialogueLine]


static func from_dict(data: Dictionary) -> Suspect:
	var suspect := Suspect.new()
	suspect.id = StringName(data["id"])
	suspect.name = data["name"]
	suspect.greeting = DialogueLine.list_from(data.get("greeting", []))
	suspect.testimony = DialogueLine.list_from(data["testimony"])
	suspect.cleared = DialogueLine.list_from(data["cleared"])
	suspect._read_statements(data)
	suspect._read_question(data)
	return suspect


func _read_statements(data: Dictionary) -> void:
	if not data.has("statements"):
		return
	statements = ChoiceQuestion.about_statements(data["statements"])
	statements.title = TITLE % name
	statements.suspect_id = id
	statements.nudge = data["statement_nudge"]


## With "notes" the answer is something the Archivist wrote down, otherwise it is a photo.
func _read_question(data: Dictionary) -> void:
	var asks_for_note := data.has("notes")
	if asks_for_note:
		question = ChoiceQuestion.new()
		question._read({"options": data["notes"]})
	else:
		var asked := PhotoQuestion.new()
		asked.answer = [StringName(data["wrong_photo"])]
		asked.also_fits = Question._ids_from(data.get("also_fits", []))
		asked._read_replies(data)
		question = asked
	question.title = TITLE % name
	question.suspect_id = id
	question.nudge = data["nudge"]
	question.second_nudge = data.get("second_nudge", question.nudge)
	question.question = data.get("question", "")
	question.quote = data.get("quote", "")
	if statements != null and statements.right_option() != null:
		question.question = WHICH_NOTE if asks_for_note else WHICH_PHOTO
		question.quote = statements.right_option().text
