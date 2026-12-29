class_name PlaythroughTest
extends Node
## Plays the whole game with a fake picture and a fake interface, much faster than real time:
## all three endings, the way back to the report, a second case, the animations and a saved case.

const SPEED := 100.0
## Answer to the question what to do with an hour that does not fit.
const REFUSED := &"cross"
const DIRECTOR := preload("res://game/director.tscn")

var _story := StoryLibrary.load_all()
var _stage: FakeStage
var _ui: FakeUi
var _director: Director
var _is_exploring := false


func run(check: Check) -> void:
	Engine.time_scale = SPEED
	await _test_all_endings(check)
	await _test_continue(check)
	await _test_continue_in_corridor(check)
	await _test_continue_at_report(check)
	await _test_quit_after_freezing(check)
	await _test_quit_after_filing(check)
	await _test_abandon(check)
	Engine.time_scale = 1.0


func _test_all_endings(check: Check) -> void:
	_set_up()
	_ui.choices = [TitleMenu.NEW_CASE]
	_ui.choices.append_array(_choices_in_corridors(0))
	_ui.choices.append_array([
		REFUSED, REFUSED, REFUSED, REFUSED, REFUSED, REFUSED,
		Report.FREEZE_TIME, FreezeEnding.BACK_TO_REPORT,
		Report.FILE_ANYWAY, FileEnding.BACK_TO_REPORT,
		Report.CLOSE_CASE, &"title",
		TitleMenu.WATCH_ANIMATIONS, &"walk", &"aim", AnimationViewer.CHANGE_SPEED, &"think",
		&"surprise", &"stand", &"sad", &"walk", &"talk", AnimationViewer.BACK,
		TitleMenu.NEW_CASE,
	] as Array[StringName])
	_ui.choices.append_array(_choices_in_corridors(1))
	_ui.choices.append(FreezeEnding.INVESTIGATE_AGAIN)
	_ui.choices.append_array(_choices_in_corridors(0))
	# By now every folder is full.
	_ui.choices.append_array([FreezeEnding.INVESTIGATE_AGAIN, &"start_over"] as Array[StringName])
	_ui.shelf_answers = [2]
	_ui.choices.append_array(_choices_in_corridors(1))
	_ui.choices.append_array([Report.CLOSE_CASE, &"title"] as Array[StringName])
	_ui.report_answers = [
		&"3:00", &"5:30", &"10:07", &"7:15", &"11:52", &"6:46", Report.BLANK,
		&"3:00", Report.BLANK,
		Report.FREEZE_TIME,
		Report.FREEZE_TIME,
		Report.BLANK,
	]
	_director.begin(_stage, _ui)
	await _ui.choices_used_up

	check.are_equal(_ui.problems, [] as Array[String], "problems on the way")
	check.are_equal(_ui.stamps.count("Case closed"), 2, "cases closed")
	check.are_equal(_stage.events.count("open_wardrobe"), 2, "the wardrobe was opened")
	check.are_equal(_ui.cards.count("Case reopened"), 3, "times frozen")
	check.are_equal(_ui.cards.count("Last seen at: 3:00"), 1, "hours filed")
	check.are_equal(_stage.events.count("leave_camera"), 1, "the Archivist was alone")
	check.are_equal(_stage.events.count("cutscene opening"), 2, "openings")
	check.are_equal(_stage.events.count("cutscene snapshot"), 2, "not a third time after Freeze time")
	check.are_equal(_stage.events.count("cutscene your_turn"), 2, "last scenes")
	check.are_equal(_stage.events.count("lean in"), 6, "four last photos, and the child found twice")
	check.are_equal(_stage.events.count("lean out"), 6, "and back each time")
	check.is_true(_ui.printed.size() > 20, "new photos are seen")
	check.are_equal(_ui.cards.count("Office"), 4, "visits to the office")
	check.are_equal(_stage.events.count("corridor 6"), 4, "walks through the last corridor")
	for choice in [CorridorText.CHEER, CorridorText.ASK]:
		var remembered := _story.corridors.corridors[0].echo_again_to(choice)
		check.are_equal(_ui.said.count(remembered.back().text), 1,
				"only the round after '%s' remembers it" % choice)
	check.are_equal(_stage.events.count("pinned 1"), 2, "drawings pinned")
	check.are_equal(_stage.shown_room, &"title", "ends at the title")
	check.is_true(not _stage.shown_faded, "colours are back at the title")
	for slot: int in [2, 1]:
		GameState.slot = slot
		check.is_true(GameState.load_progress(_story.chapters.size()), "a closed case can be opened")
		check.is_true(GameState.is_finished(LastPhoto.FINISHED), "at the report")
		GameState.delete_progress()
	_check_everything_was_said(check)
	await _tear_down()


func _test_continue(check: Check) -> void:
	var second := _story.chapters[1]
	GameState.start_new_case()
	GameState.chapter_index = 1
	GameState.photos = _story.chapters[0].photo_ids()
	GameState.add_photo(second.spots[0].id)
	GameState.add_note(second.spots[0].id)
	GameState.save_progress()
	GameState.start_new_case()
	_set_up()
	_ui.choices = [TitleMenu.CONTINUE_CASE]
	_director.begin(_stage, _ui)
	var status: InvestigationStatus = await _ui.investigation_shown
	check.are_equal(_ui.shown_heading, second.title, "continues in the saved room")
	check.are_equal(status.photos_taken, 1, "photos of this room are counted")
	check.is_true(not status.is_complete(), "photos are still missing")
	check.is_true(second.intro[0].text not in _ui.said, "the greeting is not repeated")
	_ui.case_file_requested.emit()
	check.are_equal(_ui.shown_photo_count, 8, "photos in the case file")
	check.are_equal(_ui.shown_notes[0].text, second.spots[0].archivist_line, "a note in the case file")
	check.are_equal(_ui.shown_hours, ["3:00"] as Array[String], "hours in the case file")
	await _tear_down()


## After a break in the corridor the room is not played again.
func _test_continue_in_corridor(check: Check) -> void:
	GameState.start_new_case()
	GameState.photos = _story.chapters[0].photo_ids()
	GameState.finish(_story.chapters[0].id)
	_set_up()
	_ui.choices = [TitleMenu.CONTINUE_CASE]
	_director.begin(_stage, _ui)
	await _ui.choices_used_up
	check.are_equal(_stage.events.count("corridor 1"), 1, "continues in the corridor")
	check.is_true(_story.chapters[0].short_title() not in _ui.cards, "not in the room before it")
	await _tear_down()


func _test_continue_at_report(check: Check) -> void:
	await _play_from_the_report(Report.BLANK, [])
	check.are_equal(_ui.said, _texts_of(_story.report.left_empty_at_once), "only the report is left")
	await _tear_down()


## Continues a case saved at the report, and gives these answers there.
func _play_from_the_report(answer: StringName, choices: Array[StringName],
		without: Array[StringName] = []) -> void:
	GameState.start_new_case()
	GameState.chapter_index = _story.chapters.size() - 1
	GameState.photos = _story.all_photo_ids()
	GameState.finish(StringName("%s/investigation" % _story.last_chapter().id))
	for question in _story.last_chapter().questions_after(&""):
		GameState.finish(StringName("%s/%s" % [_story.last_chapter().id, question.id]))
	for step in without:
		GameState.finished.erase(step)
	GameState.finish(LastPhoto.FINISHED)
	_set_up()
	_ui.choices = [TitleMenu.CONTINUE_CASE]
	_ui.choices.append_array(choices)
	_ui.report_answers = [answer]
	_director.begin(_stage, _ui)
	await _ui.choices_used_up


## The menu after "Case reopened" is a natural place to stop playing.
func _test_quit_after_freezing(check: Check) -> void:
	await _play_from_the_report(Report.FREEZE_TIME, [])
	check.is_true("Case reopened" in _ui.cards, "time was frozen")
	check.is_true(GameState.load_progress(_story.chapters.size()), "the case is still saved")
	check.is_true(GameState.is_finished(LastPhoto.FINISHED), "with everything up to the report")
	await _tear_down()


## Filing an hour ends the game too, and the case can still be opened again.
func _test_quit_after_filing(check: Check) -> void:
	await _play_from_the_report(&"5:30", [Report.FILE_ANYWAY, FileEnding.LEAVE])
	check.are_equal(_stage.shown_room, &"title", "back at the title after filing an hour")
	check.is_true(GameState.load_progress(_story.chapters.size()), "the filed case is still saved")
	await _tear_down()


func _texts_of(lines: Array[DialogueLine]) -> Array[String]:
	var texts: Array[String] = []
	for line in lines:
		texts.append(line.text)
	return texts


## Freeing the director in the middle of a dialogue silences it, without errors.
func _test_abandon(check: Check) -> void:
	_set_up()
	_ui.choices = [TitleMenu.NEW_CASE]
	_director.begin(_stage, _ui)
	while _ui.said.is_empty():
		await get_tree().process_frame
	_director.free()
	await get_tree().create_timer(SPEED * 0.2).timeout
	check.is_true(_ui.said.size() <= _story.chapters[0].intro.size(), "nothing more is said")
	check.is_true(_ui.last_status == null, "no investigation after that")
	await _tear_down()


## The first or the second choice in every corridor.
func _choices_in_corridors(option: int) -> Array[StringName]:
	var values: Array[StringName] = []
	for corridor in _story.corridors.corridors:
		values.append(corridor.options[option].value)
	return values


func _check_everything_was_said(check: Check) -> void:
	for file_name in DirAccess.get_files_at(StoryLibrary.FOLDER):
		var content := FileAccess.get_file_as_string(StoryLibrary.FOLDER + file_name)
		for text in SpokenTexts.find_in(JSON.parse_string(content)):
			check.is_true(text in _ui.said, "%s: never said: %s" % [file_name, text])


func _set_up() -> void:
	_stage = FakeStage.new()
	_ui = FakeUi.new()
	_ui.investigation_shown.connect(_on_investigation_shown)
	_ui.prompt_shown.connect(_on_prompt_shown)
	_director = DIRECTOR.instantiate()
	add_child(_director)


## Waits first: a node cannot be freed inside one of its own signals.
func _tear_down() -> void:
	await get_tree().process_frame
	if is_instance_valid(_director):
		_director.free()
	_ui.free()
	_stage.free()
	_is_exploring = false


func _on_investigation_shown(_status: InvestigationStatus) -> void:
	if not _is_exploring and not _status.is_complete() and _ui.choices.size() > 0:
		_is_exploring = true
		await FakePlayer.new(_stage, _ui).explore(_story.chapters[GameState.chapter_index])
		_is_exploring = false


func _on_prompt_shown() -> void:
	await get_tree().process_frame
	_stage.spot_pressed.emit(_stage.shown_spots[0].id)
