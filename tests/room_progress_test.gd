class_name RoomProgressTest
extends RefCounted
## A room needs both detectives: photos alone are not enough, and neither are notes.


func run(check: Check) -> void:
	for chapter in StoryLibrary.load_all().chapters:
		_test_both_are_needed(check, chapter)
		_test_hints(check, chapter)
	GameState.start_new_case()


func _test_both_are_needed(check: Check, chapter: Chapter) -> void:
	var progress := RoomProgress.new(chapter)
	GameState.start_new_case()
	for spot in chapter.spots:
		GameState.add_photo(spot.id)
	check.is_true(progress.is_only_shadow_missing(), "%s: the shadow is missing" % chapter.id)
	check.are_equal(progress.done_spots(Actor.PHOTOGRAPHER).size(), chapter.spots.size(), "ticks")
	check.are_equal(progress.done_spots(Actor.ARCHIVIST).size(), 0, "none for the other one")
	GameState.add_photo(chapter.shadow.id)
	check.is_true(not progress.is_complete(), "%s: photos are not enough" % chapter.id)
	for id in progress.missing_notes():
		GameState.add_note(id)
	check.is_true(progress.is_complete(), "%s: with the notes it is complete" % chapter.id)
	GameState.photos.clear()
	check.is_true(not progress.is_complete(), "%s: notes are not enough" % chapter.id)


## A hint never points at nothing, and never at something that is done or not needed.
func _test_hints(check: Check, chapter: Chapter) -> void:
	var progress := RoomProgress.new(chapter)
	GameState.start_new_case()
	check.are_equal(progress.missing_spots(Actor.PHOTOGRAPHER).size(), chapter.spots.size(), "all")
	for id in progress.missing_notes():
		GameState.add_note(id)
	var status := progress.status_for(Actor.ARCHIVIST, "")
	progress.point_at_buttons(status)
	check.are_equal(progress.missing_spots(Actor.ARCHIVIST).size(), 0, "her notes are complete")
	check.are_equal(status.hinted_detective, Actor.PHOTOGRAPHER, "so the other one is pointed at")
	for spot in chapter.spots:
		GameState.add_photo(spot.id)
	status = progress.status_for(Actor.PHOTOGRAPHER, "")
	progress.point_at_buttons(status)
	check.is_true(status.hints_freeze, "%s: only Freeze time is left" % chapter.id)
