class_name PhotoQuestion
extends Question
## A question that is answered by choosing the right photo or photos.

## Ids of the photos that must be chosen, in any order.
var answer: Array[StringName] = []
## Photos that are just as right as the answer, when that is a single photo.
var also_fits: Array[StringName] = []
## Ids of the photos on the board when they come from several rooms. Empty: those of this room.
var photo_ids: Array[StringName] = []


func is_solved_by(chosen: Array[StringName]) -> bool:
	if chosen.size() == 1 and chosen[0] in also_fits:
		return true
	return chosen.size() == answer.size() and answer.all(
			func(id: StringName) -> bool: return id in chosen)


func is_half_right(chosen: Array[StringName]) -> bool:
	return answer.size() > 1 and answer.any(
			func(id: StringName) -> bool: return id in chosen)


func photos_from(story: StoryLibrary, taken: Array[Photo]) -> Array[Photo]:
	return taken if photo_ids.is_empty() else story.find_photos(photo_ids)


func find_problems(room_photo_ids: Array[StringName]) -> Array[String]:
	var problems: Array[String] = []
	if answer.is_empty():
		problems.append("a question has no answer")
	var shown := room_photo_ids if photo_ids.is_empty() else photo_ids
	for id in answer + also_fits:
		if id not in shown:
			problems.append("the answer '%s' is not a photo on the board" % id)
	return problems


func _read(data: Dictionary) -> void:
	answer = _ids_from(data["answer"])
	photo_ids = _ids_from(data.get("photos", []))
