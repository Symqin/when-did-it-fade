class_name RoomProgressTest
extends RefCounted
## A room needs both detectives: photos alone are not enough, and neither are notes.


func run(check: Check) -> void:
	for chapter in StoryLibrary.load_all().chapters:
		_test_both_are_needed(check, chapter)
		_test_hints(check, chapter)
		_test_second_round(check, chapter)
		_test_game_goes_on(check, chapter)
	_test_office_of_older_saves(check)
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


## After "Freeze time" nobody has to photograph the whole room again.
func _test_second_round(check: Check, chapter: Chapter) -> void:
	var progress := RoomProgress.new(chapter)
	GameState.start_new_case()
	GameState.is_faded = true
	check.is_true(progress.missing_photos().size() <= 2, "%s: only a few photos" % chapter.id)
	check.is_true(chapter.shadow.id in progress.missing_photos(), "%s: the child too" % chapter.id)


## Whoever leaves in the middle of the child's game goes on with the next step.
func _test_game_goes_on(check: Check, chapter: Chapter) -> void:
	if chapter.game == null:
		return
	GameState.start_new_case()
	var steps := chapter.game.steps
	for step in steps:
		var game := ChildGameRound.new(chapter, null, null)
		check.are_equal(game.next_spot().id, step.id, "%s: the next step" % chapter.id)
		check.is_true(not game.tip("").is_empty(), "%s: with a tip" % step.id)
		GameState.finish(StringName("%s/%s" % [chapter.id, step.id]))
	check.is_true(ChildGameRound.new(chapter, null, null).is_over(), "%s: over" % chapter.id)


## Up to 0.9.7 the game in the office was over after the floor. Now she hops three times more.
func _test_office_of_older_saves(check: Check) -> void:
	var office := StoryLibrary.load_all().chapters[5]
	GameState.start_new_case()
	for id: String in ["file_paper", "file_screen", "file_floor"]:
		GameState.finish(StringName("office/" + id))
	var game := ChildGameRound.new(office, null, null)
	check.are_equal(game.next_spot().id, &"file_hop_one", "stopped at the floor: now she hops")
	GameState.add_photo(office.shadow.id)
	check.is_true(ChildGameRound.new(office, null, null).is_over(), "with her photo it stays over")
