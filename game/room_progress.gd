class_name RoomProgress
extends RefCounted
## What the player still has to do in one room: photos to take and notes to write.

## The Archivist has the camera, and does everything herself.
var is_alone := false

var _chapter: Chapter


func _init(chapter: Chapter) -> void:
	_chapter = chapter


## For the panel below the picture.
func status_for(detective: StringName, tip: String) -> InvestigationStatus:
	var status := InvestigationStatus.new()
	status.detective = detective
	status.is_alone = is_alone
	status.photos_needed = wanted_photos().size()
	status.photos_taken = photo_count()
	status.notes_needed = wanted_notes().size()
	status.notes_taken = status.notes_needed - missing_notes().size()
	status.tip = tip
	return status


## After "Freeze time" the clock and the child are enough: the rest was photographed before.
func wanted_photos() -> Array[StringName]:
	return _chapter.photo_ids(GameState.is_faded)


## How many of them have been taken.
func photo_count() -> int:
	return wanted_photos().size() - missing_photos().size()


func missing_photos() -> Array[StringName]:
	return wanted_photos().filter(
			func(id: StringName) -> bool: return not GameState.has_photo(id))


## The places of what still has to be photographed or written down, but for this one.
func unseen_areas(but_for: StringName) -> Array[Rect2]:
	var missing := missing_photos() + missing_notes()
	var areas: Array[Rect2] = []
	for spot in _chapter.spots:
		if spot.id in missing and spot.id != but_for:
			areas.append(spot.area)
	return areas


## Only the notes that a question will ask for. Others are kept, but nobody waits for them.
func wanted_notes() -> Array[StringName]:
	return _chapter.note_ids(GameState.is_faded)


func missing_notes() -> Array[StringName]:
	return wanted_notes().filter(
			func(id: StringName) -> bool: return not GameState.has_note(id))


## What this detective can still do in the room itself, without the small shadow.
func missing_spots(detective: StringName) -> Array[StringName]:
	if detective == Actor.ARCHIVIST and not is_alone:
		return missing_notes()
	return missing_photos().filter(func(id: StringName) -> bool: return id != _chapter.shadow.id)


## For a hint, when this detective has nothing left to do in the room.
func point_at_buttons(status: InvestigationStatus) -> void:
	if not missing_spots(status.detective).is_empty():
		return
	status.hints_freeze = is_only_shadow_missing()
	if not status.hints_freeze and not is_alone:
		status.hinted_detective = (Actor.PHOTOGRAPHER if status.detective == Actor.ARCHIVIST
				else Actor.ARCHIVIST)


func is_complete() -> bool:
	return missing_photos().is_empty() and missing_notes().is_empty()


func is_only_shadow_missing() -> bool:
	return missing_photos() == [shadow_id()]


func shadow_id() -> StringName:
	return _chapter.shadow.id


## Spots with nothing new for this detective.
func done_spots(detective: StringName) -> Array[StringName]:
	var done: Array[StringName] = []
	for spot in _chapter.spots:
		if (GameState.has_photo(spot.id) if detective == Actor.PHOTOGRAPHER
				else GameState.has_note(spot.id)):
			done.append(spot.id)
	return done
