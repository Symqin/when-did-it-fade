class_name Suspect
extends RefCounted
## Somebody the detectives question. The right photo clears them.

## Name of the drawing: mirror, clockman or trophy.
var id: StringName
var name: String
var testimony: Array[DialogueLine]
var question: BoardQuestion
var cleared: Array[DialogueLine]


static func from_dict(data: Dictionary) -> Suspect:
	var suspect := Suspect.new()
	suspect.id = StringName(data["id"])
	suspect.name = data["name"]
	suspect.testimony = DialogueLine.list_from(data["testimony"])
	suspect.cleared = DialogueLine.list_from(data["cleared"])
	suspect.question = BoardQuestion.new()
	suspect.question.title = "Question " + suspect.name
	suspect.question.question = "Which photo does not fit that story?"
	suspect.question.answer = [StringName(data["wrong_photo"])]
	suspect.question.nudge = data["nudge"]
	return suspect
