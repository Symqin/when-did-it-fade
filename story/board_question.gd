class_name BoardQuestion
extends RefCounted
## A question that is answered by choosing the right photo or photos.

var title: String
var question: String
## Ids of the photos that must be chosen, in any order.
var answer: Array[StringName] = []
## Shown after more than one wrong answer.
var nudge: String
var after: Array[DialogueLine] = []


static func from_dict(data: Dictionary) -> BoardQuestion:
	var board := BoardQuestion.new()
	board.title = "Deduction board"
	board.question = data["question"]
	for id: String in data["answer"]:
		board.answer.append(StringName(id))
	board.nudge = data["nudge"]
	board.after = DialogueLine.list_from(data["after"])
	return board


func is_solved_by(chosen: Array[StringName]) -> bool:
	return chosen.size() == answer.size() and answer.all(
			func(id: StringName) -> bool: return id in chosen)


func is_half_right(chosen: Array[StringName]) -> bool:
	return answer.size() > 1 and answer.any(
			func(id: StringName) -> bool: return id in chosen)
