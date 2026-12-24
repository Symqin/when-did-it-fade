class_name PlaythroughTest
extends Node
## Plays the whole game with a fake picture and a fake interface, much faster than real time:
## both endings, the way back to the report, a second case, the animations and a saved case.

const SPEED := 100.0
const DIRECTOR := preload("res://game/director.tscn")

var _story := StoryLibrary.load_all()
var _stage: FakeStage
var _ui: FakeUi
var _director: Director
var _is_exploring := false


func run(check: Check) -> void:
	Engine.time_scale = SPEED
	await _test_both_endings(check)
	await _test_continue(check)
	await _test_abandon(check)
	Engine.time_scale = 1.0


func _test_both_endings(check: Check) -> void:
	_set_up()
	_ui.choices = [
		TitleMenu.NEW_CASE,
		Report.FREEZE_TIME, FreezeEnding.BACK_TO_REPORT,
		Report.CLOSE_CASE, &"play_again",
		TitleMenu.WATCH_ANIMATIONS, &"walk", &"aim", AnimationViewer.CHANGE_SPEED, &"think",
		&"surprise", &"stand", &"sad", &"walk", &"talk", AnimationViewer.BACK,
		TitleMenu.NEW_CASE,
		FreezeEnding.INVESTIGATE_AGAIN,
		Report.CLOSE_CASE, &"play_again",
	]
	_ui.report_answers = [
		&"3:00", &"10:07", &"6:46", Report.BLANK,
		Report.BLANK,
		Report.FREEZE_TIME,
		Report.BLANK,
	]
	_director.begin(_stage, _ui)
	await _ui.choices_used_up

	check.are_equal(_ui.problems, [] as Array[String], "problems on the way")
	check.are_equal(_ui.cards.count("Time of death: none recorded"), 2, "cases closed")
	check.are_equal(_ui.cards.count("Case reopened"), 2, "times frozen")
	check.are_equal(_ui.cards.count("Office"), 3, "visits to the office")
	check.are_equal(_stage.events.count("pinned 1"), 2, "drawings pinned")
	check.are_equal(_stage.shown_room, &"title", "ends at the title")
	check.is_true(not _stage.shown_faded, "colours are back at the title")
	check.is_true(not GameState.load_progress(_story.chapters.size()), "no save after the end")
	_check_everything_was_said(check)
	await _tear_down()


func _test_continue(check: Check) -> void:
	var second := _story.chapters[1]
	GameState.start_new_case()
	GameState.chapter_index = 1
	GameState.photos = _story.chapters[0].photo_ids()
	GameState.add_photo(second.spots[0].id)
	GameState.save_progress()
	GameState.start_new_case()
	_set_up()
	_ui.choices = [TitleMenu.CONTINUE_CASE]
	_director.begin(_stage, _ui)
	var status: GameUi.InvestigationStatus = await _ui.investigation_shown
	check.are_equal(_ui.shown_heading, second.title, "continues in the saved room")
	check.are_equal(status.photos_taken, 1, "photos of this room are counted")
	check.is_true(second.intro[0].text not in _ui.said, "the greeting is not repeated")
	_ui.case_file_requested.emit()
	check.are_equal(_ui.shown_photo_count, 7, "photos in the case file")
	check.are_equal(_ui.shown_hours, ["3:00"] as Array[String], "hours in the case file")
	await _tear_down()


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
	check.is_true(_ui.last_status == null, "no investigation after the game was abandoned")
	await _tear_down()


func _check_everything_was_said(check: Check) -> void:
	for file_name in DirAccess.get_files_at(StoryLibrary.FOLDER):
		var content := FileAccess.get_file_as_string(StoryLibrary.FOLDER + file_name)
		for text in _spoken_texts_in(JSON.parse_string(content)):
			check.is_true(text in _ui.said, "%s: never said: %s" % [file_name, text])


## Finds the spoken lines wherever they are in a story file.
func _spoken_texts_in(data: Variant) -> Array[String]:
	var texts: Array[String] = []
	if data is Array:
		for item: Variant in data:
			texts.append_array(_spoken_texts_in(item))
	elif data is Dictionary:
		if data.has("who"):
			texts.append(data["text"])
		for key: String in data:
			if key in ["photographer", "archivist"] and data[key] is String:
				if data.has("label"):
					texts.append(data[key])
			else:
				texts.append_array(_spoken_texts_in(data[key]))
	return texts


func _set_up() -> void:
	_stage = FakeStage.new()
	_ui = FakeUi.new()
	_ui.investigation_shown.connect(_on_investigation_shown)
	_ui.prompt_shown.connect(_on_prompt_shown)
	_director = DIRECTOR.instantiate()
	add_child(_director)


## Waits first: the game must not be freed from inside one of its own signals.
func _tear_down() -> void:
	await get_tree().process_frame
	if is_instance_valid(_director):
		_director.free()
	_ui.free()
	_stage.free()
	_is_exploring = false


func _on_investigation_shown(_status: GameUi.InvestigationStatus) -> void:
	if not _is_exploring and _ui.choices.size() > 0:
		_explore(_story.chapters[GameState.chapter_index])


func _on_prompt_shown() -> void:
	await get_tree().process_frame
	_stage.spot_pressed.emit(_stage.shown_spots[0].id)


## Looks at everything with both detectives, and leaves the shadow for the end.
func _explore(chapter: Chapter) -> void:
	_is_exploring = true
	await get_tree().process_frame
	_ui.detective_selected.emit(Actor.ARCHIVIST)
	_ui.hint_requested.emit()
	for spot in chapter.spots:
		await _press(spot)
	_ui.freeze_toggled.emit(true)
	await _press(chapter.shadow.as_spot())
	_ui.freeze_toggled.emit(false)
	_ui.detective_selected.emit(Actor.PHOTOGRAPHER)
	_stage.floor_pressed.emit(500.0)
	_press_arrow_key()
	for spot in chapter.spots:
		await _press(spot)
	_ui.hint_requested.emit()
	_ui.freeze_toggled.emit(true)
	_is_exploring = false
	_stage.spot_pressed.emit(chapter.shadow.id)


func _press(spot: Spot) -> void:
	if not _stage.shown_spots.any(func(shown: Spot) -> bool: return shown.id == spot.id):
		_ui.problems.append("'%s' cannot be pressed" % spot.id)
	_stage.spot_pressed.emit(spot.id)
	await _ui.investigation_shown
	await get_tree().process_frame


func _press_arrow_key() -> void:
	var event := InputEventAction.new()
	event.action = &"ui_left"
	event.pressed = true
	Input.parse_input_event(event)
