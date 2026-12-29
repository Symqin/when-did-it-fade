class_name InvestigationTest
extends Node
## What happens between two looks: a press that came too early, the first tip about Freeze time,
## and a suspect who cannot wait.

const RUNNER := preload("res://game/steps/chapter_runner.tscn")
const PHOTO_SECONDS := 1.3

var _story := StoryLibrary.load_all()
var _check: Check
var _stage: FakeStage
var _ui: FakeUi
var _detectives: Detectives
var _step: StoryStep


func run(check: Check) -> void:
	_check = check
	Engine.time_scale = 4.0
	await _test_last_press_wins()
	await _test_presses_that_are_forgotten()
	await _test_first_freeze()
	await _test_interruptions()
	await _test_photographer_comes_back()
	Engine.time_scale = 1.0
	GameState.start_new_case()
	GameState.delete_progress()


func _test_last_press_wins() -> void:
	var spots := _start(0)
	_press(spots[0])
	_press(spots[1])
	_press(spots[2])
	await _looks(2)
	_check.are_equal(GameState.photos, [spots[0].id, spots[2].id] as Array[StringName],
			"the last thing pressed on the way is next")
	_press(spots[3])
	_press(spots[4])
	_press(spots[3])
	await _looks(2)
	_check.are_equal(GameState.photos.size(), 3, "a double click is one look")
	await _stop()


func _test_presses_that_are_forgotten() -> void:
	var spots := _start(0)
	_press(spots[0])
	_press(spots[1])
	_ui.freeze_toggled.emit(true)
	await _looks(2)
	_check.are_equal(GameState.photos.size(), 1, "Freeze time forgets it")
	_press(spots[1])
	_press(spots[2])
	_ui.detective_selected.emit(Actor.ARCHIVIST)
	await _looks(2)
	_check.is_true(GameState.photos.size() == 2 and GameState.notes().is_empty(),
			"so does the other detective")
	_ui.detective_selected.emit(Actor.PHOTOGRAPHER)
	var press_while_talking := func(_line: DialogueLine) -> void: _press(spots[4])
	_ui.line_started.connect(press_while_talking)
	_press(spots[3])
	await _looks(2)
	_ui.line_started.disconnect(press_while_talking)
	_check.are_equal(GameState.photos.size(), 3, "a press during the talk is not kept")
	await _stop()

	spots = _start(0)
	var chapter := _story.chapters[0]
	for id in chapter.photo_ids():
		if id != spots[0].id:
			GameState.add_photo(id)
	for id in chapter.note_ids():
		GameState.add_note(id)
	var looks: Array[InvestigationStatus] = []
	_ui.investigation_shown.connect(looks.append)
	_press(spots[0])
	_press(spots[1])
	await _looks(2)
	_check.are_equal(looks.size(), 1, "nobody walks on when the room is complete")
	_check.is_true(_ui.last_status.is_complete(), "and it is")
	await _stop()


func _test_first_freeze() -> void:
	var tip := _story.investigation.tip_first_freeze
	for is_again: bool in [false, true]:
		var spots := _start(0, is_again)
		for index in 3:
			_press(spots[index])
			await _looks(1)
			var is_time := index == 1 and not is_again
			_check.are_equal(_ui.last_status.tip == tip, is_time, "tip after photo %d" % (index + 1))
			_check.are_equal(_ui.last_status.hints_freeze, is_time, "and the button")
		await _stop()
	var other := _start(1)
	for index in 2:
		_press(other[index])
		await _looks(1)
	_check.is_true(_ui.last_status.tip != tip, "only in the first room")
	await _stop()


func _test_interruptions() -> void:
	var chapter := _story.chapters[2]
	_check.is_true(chapter.meanwhile.size() in [1, 2], "the Comparer interrupts, but not for ever")
	for is_again: bool in [false, true]:
		var spots := _start(2, is_again)
		_ui.detective_selected.emit(Actor.PHOTOGRAPHER)
		for index in spots.size():
			_press(spots[index])
			await _looks(1)
			for line in chapter.meanwhile_after(index + 1):
				_check.are_equal(_ui.said.count(line.text), 0 if is_again else 1, line.text)
		_press(spots[0])
		await _looks(1)
		_check.are_equal(_ui.problems, [] as Array[String], "somebody is there to say it")
		await _stop()


## Whoever leaves during the reunion sees it again; older saved cases do not.
func _test_photographer_comes_back() -> void:
	var chapter := _story.chapters[5]
	var before: Array[String] = ["investigation", "clockman"]
	var said := await _continue_office(before)
	_check.is_true(chapter.return_lines[0].text in said, "the reunion is not lost")
	_check.is_true(GameState.is_finished(&"office/photographer_back"), "and saved")
	for later: String in ["photographer_back", "trophy_testimony"]:
		said = await _continue_office(before + ([later] as Array[String]))
		_check.is_true(chapter.return_lines[0].text not in said, "not twice, after " + later)


func _continue_office(finished: Array[String]) -> Array[String]:
	_prepare(5, false)
	for part in finished:
		GameState.finish(StringName("office/" + part))
	GameState.photos = _story.chapters[5].photo_ids()
	var runner: ChapterRunner = RUNNER.instantiate()
	runner.chapter_index = 5
	_begin(runner)
	while not GameState.is_finished(&"office"):
		await get_tree().process_frame
	_check.is_true(_stage.actor(Actor.PHOTOGRAPHER) != null, "both are there in the end")
	var said := _ui.said
	await _stop()
	return said


func _start(chapter_index: int, is_again := false) -> Array[Spot]:
	_prepare(chapter_index, is_again)
	var investigation := Investigation.new()
	investigation.chapter_index = chapter_index
	_stage.cast({ Actor.PHOTOGRAPHER: 200.0, Actor.ARCHIVIST: 300.0 })
	_begin(investigation)
	return _story.chapters[chapter_index].spots


func _prepare(chapter_index: int, is_again: bool) -> void:
	GameState.start_new_case()
	GameState.chapter_index = chapter_index
	GameState.is_faded = is_again
	_stage = FakeStage.new()
	_ui = FakeUi.new()
	_detectives = Detectives.new()
	add_child(_detectives)
	_detectives.begin(_stage)


func _begin(step: StoryStep) -> void:
	_step = step
	step.stage = _stage
	step.ui = _ui
	step.story = _story
	step.detectives = _detectives
	add_child(step)
	step.perform()


func _press(spot: Spot) -> void:
	_stage.spot_pressed.emit(spot.id)


## Long enough for so many photos. Real time has to pass too: see RememberedPress.
func _looks(count: int) -> void:
	await get_tree().create_timer(PHOTO_SECONDS * count + 0.2).timeout


func _stop() -> void:
	await get_tree().process_frame
	_step.free()
	_detectives.free()
	_ui.free()
	_stage.free()
