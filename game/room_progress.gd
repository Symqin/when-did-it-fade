class_name RoomProgress
extends RefCounted
## What the player still has to do in one room: photos to take and notes to write.

var _chapter: Chapter


func _init(chapter: Chapter) -> void:
	_chapter = chapter


## For the panel below the picture.
func status_for(detective: StringName, tip: String) -> InvestigationStatus:
	var status := InvestigationStatus.new()
	status.detective = detective
	status.photos_needed = _chapter.photo_ids().size()
	status.photos_taken = status.photos_needed - missing_photos().size()
	status.notes_needed = _chapter.note_ids().size()
	status.notes_taken = status.notes_needed - missing_notes().size()
	status.tip = tip
	return status


func missing_photos() -> Array[StringName]:
	return _chapter.photo_ids().filter(
			func(id: StringName) -> bool: return not GameState.has_photo(id))


## Only the notes that a question will ask for. Others are kept, but nobody waits for them.
func missing_notes() -> Array[StringName]:
	return _chapter.note_ids().filter(
			func(id: StringName) -> bool: return not GameState.has_note(id))


func is_complete() -> bool:
	return missing_photos().is_empty() and missing_notes().is_empty()


func is_only_shadow_missing() -> bool:
	return missing_photos() == [_chapter.shadow.id]


## Spots with nothing new for this detective.
func done_spots(detective: StringName) -> Array[StringName]:
	var done: Array[StringName] = []
	for spot in _chapter.spots:
		if (GameState.has_photo(spot.id) if detective == Actor.PHOTOGRAPHER
				else GameState.has_note(spot.id)):
			done.append(spot.id)
	return done
