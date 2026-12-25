class_name PhotoQuestion
extends Question
## A question that is answered by choosing the right photo or photos.

## Ids of the photos that must be chosen, in any order.
var answer: Array[StringName] = []
## Photos that are just as right as the answer, when that is a single photo.
var also_fits: Array[StringName] = []


func is_solved_by(chosen: Array[StringName]) -> bool:
	if chosen.size() == 1 and chosen[0] in also_fits:
		return true
	return chosen.size() == answer.size() and answer.all(
			func(id: StringName) -> bool: return id in chosen)


func is_half_right(chosen: Array[StringName]) -> bool:
	return answer.size() > 1 and answer.any(
			func(id: StringName) -> bool: return id in chosen)


func find_problems(photo_ids: Array[StringName]) -> Array[String]:
	var problems: Array[String] = []
	if answer.is_empty():
		problems.append("a question has no answer")
	for id in answer + also_fits:
		if id not in photo_ids:
			problems.append("the answer '%s' is not a photo of the room" % id)
	return problems


func _read(data: Dictionary) -> void:
	answer = _ids_from(data["answer"])
