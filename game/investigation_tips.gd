class_name InvestigationTips
extends RefCounted
## Chooses the tip below the picture: what this detective can do now, or where to look next.

## After this many photos the first room tells about Freeze time.
const PHOTOS_BEFORE_FREEZE := 2

var _text: InvestigationText
var _chapter_index: int
var _progress: RoomProgress
var _child_game: ChildGameRound


func _init(text: InvestigationText, chapter_index: int, progress: RoomProgress,
		child_game: ChildGameRound) -> void:
	_text = text
	_chapter_index = chapter_index
	_progress = progress
	_child_game = child_game


## When the detectives come in.
func first(detective: StringName) -> String:
	if _progress.is_complete():
		return _text.tip_complete
	return _text.tip_first_room if _chapter_index == 0 else for_a_change(detective, false)


## spot: null after the small shadow.
func after_a_look(detective: StringName, is_frozen: bool, spot: Spot) -> String:
	if is_frozen:
		return hint(detective, true)
	if _progress.is_complete():
		return _text.tip_complete
	if _progress.is_alone:
		return for_a_change(detective, false)
	if detective == Actor.ARCHIVIST and spot != null and not spot.id in _progress.wanted_notes():
		return _text.tip_nothing_noted if spot.archivist_line.is_empty() else _text.tip_noted_as_well
	if _progress.missing_photos().is_empty():
		return _text.tip_notes_missing
	if _progress.is_only_shadow_missing() and _progress.missing_notes().is_empty():
		return _text.tip_without_shadow(_chapter_index)
	if detective == Actor.PHOTOGRAPHER and _is_time_for_freeze():
		return _text.tip_first_freeze
	if detective == Actor.PHOTOGRAPHER:
		return _text.tip_after_a_look
	return (_text.tip_needs_photographer if _progress.missing_notes().is_empty()
			else _text.tip_noted)


## When the other detective takes over.
func for_a_change(detective: StringName, is_frozen: bool) -> String:
	if is_frozen or _progress.missing_spots(detective).is_empty():
		return hint(detective, is_frozen)
	if _progress.is_alone:
		return _text.tip_alone
	return _text.tip_archivist if detective == Actor.ARCHIVIST else _text.tip_photographer


## What the marked things are, or where to look when nothing is marked.
func hint(detective: StringName, is_frozen: bool) -> String:
	if is_frozen and is_for_the_other(detective):
		return _text.tip_frozen_needs_photographer
	if is_frozen:
		return _child_game.tip(_text.tip_while_frozen(_chapter_index))
	if _progress.is_complete():
		return _text.tip_complete
	if detective == Actor.ARCHIVIST and not _progress.missing_notes().is_empty():
		return _text.tip_worth_noting
	if _progress.is_only_shadow_missing():
		return _text.tip_without_shadow(_chapter_index)
	if _progress.missing_photos().is_empty():
		return _text.tip_notes_missing
	return (_text.tip_photographer if detective == Actor.PHOTOGRAPHER
			else _text.tip_needs_photographer)


## The button that stops time is new, so it is pointed at together with this tip.
func is_about_freeze(tip: String) -> bool:
	return tip == _text.tip_first_freeze


func _is_time_for_freeze() -> bool:
	return (_chapter_index == 0 and not GameState.is_faded
			and not GameState.has_photo(_progress.shadow_id())
			and _progress.photo_count() == PHOTOS_BEFORE_FREEZE)


## The child waits for her photo, but the player has sent the one without a camera.
func is_for_the_other(detective: StringName) -> bool:
	return (_child_game.is_over() and not _progress.is_alone
			and detective == Actor.ARCHIVIST and not GameState.has_photo(_progress.shadow_id()))
