extends Node
## Plays the real scenes from the title to all endings, into pictures in user://playthrough.
##
## godot --path . res://tests/playthrough_real.tscn
## Parts can run at the same time, for example -- --until=4 in one and -- --from=5 in the other.

const SPEED := 6.0
## Real seconds to wait for a button or a prompt before giving up.
const PATIENCE_SECONDS := 20.0
const POLL_SECONDS := 0.05
const NEXT := "Next"
const HINT := "Hint"
const FREEZE := "Freeze time"
const UNFREEZE := "Let time run"
const DONE_HERE := "We are done here"
const SMALL_SMILE := "Draw a small smile for me"
const PIN := "Pin it to the wall"
const LEAVE_EMPTY := "Leave it empty"
const ANSWER_BUTTONS: Array[String] = [
	PhotoBoard.USE_TEXT, PhotoBoard.CONNECT_TEXT, OrderBoard.ANSWER_TEXT]

var _story := StoryLibrary.load_all()
var _errors := ErrorCounter.new()
var _robot: Robot
var _pictures: PictureFolder
var _part := StoryPart.from_arguments(_story)


func _ready() -> void:
	OS.add_logger(_errors)
	_pictures = PictureFolder.new(_part.folder)
	GameState.folder = _part.folder
	_part.save_progress_before(_story)
	var main := (load("res://game/main.tscn") as PackedScene).instantiate()
	add_child(main)
	_robot = Robot.new(main)
	Engine.time_scale = SPEED
	await _play()
	_finish()


func _play() -> void:
	await _press(_story.title.continue_case if _part.first_chapter > 1 else _story.title.new_case)
	for index in range(_part.first_chapter - 1, _part.last_chapter):
		await _play_chapter(_story.chapters[index])
		if index < _story.corridors.corridors.size():
			await _walk_corridor(index)
	if _part.last_chapter == _story.chapters.size():
		await _play_endings()


func _play_endings() -> void:
	await _press_prompted(_story.last_photo.take_photo)
	await _press_all([_story.last_photo.photo_button, _story.report.hours[0]])
	await _look_at(_story.report.why_not(_story.report.hours[0])[0].text, "hour_ruled_out")
	await _press_all([_story.report.ruled_out.options[0].text, LEAVE_EMPTY,
			_story.report.decision.options[0].text])
	await _look_at(_story.freeze_ending.first_room_again[2].text, "first_room_again")
	await _look_at(_story.freeze_ending.page.menu.text, "case_reopened")
	await _press_all([_story.freeze_ending.page.menu.options[1].text, _story.report.hours[1],
			_story.report.ruled_out.options[1].text])
	await _press_prompted(_story.file_ending.camera)
	await _look_at(_story.file_ending.page.menu.text, "hour_filed")
	await _press_all([_story.file_ending.page.menu.options[0].text, LEAVE_EMPTY,
			_story.report.decision.options[1].text])
	var ending := _story.close_ending
	await _press_prompted(ending.wardrobe)
	await _press_all(ending.count.numbers)
	await _look_at(ending.count.ready, "counted")
	await _press(ending.count.ready)
	await _press_prompted(ending.hiding_place)
	await _look_at(ending.found[0].text, "found")
	for prompted: PromptedSpot in [ending.curtain, ending.pencil, ending.floor_drawing]:
		await _press_prompted(prompted)
	await _press_all([SMALL_SMILE, PIN])
	await _pictures.add("pinned")
	await _press(ending.phone.send)
	await _look_at(ending.phone.sent, "message_sent")
	await _look_at(ending.page.last_line.text, "last_line_empty")
	await _press(ending.page.last_line.options[0].text)
	await _look_at(_story.close_ending.page.menu.text, "case_closed")
	await _press(_story.close_ending.page.menu.options[0].text)
	await _look_at(_story.title.new_case, "title_again") # A low screen hides the sentence.


func _play_chapter(chapter: Chapter) -> void:
	var is_alone := chapter.alone_until != &""
	if chapter.first_detective == Actor.ARCHIVIST and not is_alone:
		await _press("Photographer")
	for spot in chapter.spots:
		await _photograph(spot.id)
	await _wait_until(func() -> bool: return _robot.find_button(HINT) != null, "the investigation")
	if not is_alone:
		await _write_notes(chapter)
	await _wait_until(_robot.press_through.bind(FREEZE, UNFREEZE), "frozen time")
	await _pause(0.5)
	await _pictures.add(chapter.id + "_frozen")
	await _play_child_game(chapter)
	await _photograph(chapter.shadow.id)
	await _press(DONE_HERE)
	for question in chapter.questions_after(&""):
		await _answer(question)
	for suspect in chapter.suspects:
		await _look_at(suspect.testimony[0].text, suspect.id)
		if suspect.statements != null:
			await _answer(suspect.statements)
		await _answer(suspect.question)
		for question in chapter.questions_after(suspect.id):
			await _answer(question)


## Each step has a picture of how it ends.
func _play_child_game(chapter: Chapter) -> void:
	if chapter.game == null:
		return
	var is_gone := func(id: StringName) -> bool: return _robot.find_spot(id) == null
	if not chapter.game.wrong.is_empty():
		await _press_spot(chapter.game.steps.back().id, is_gone)
		await _look_at(chapter.game.wrong[0].text, chapter.id + "_wrong_place")
	for step in chapter.game.steps:
		await _wait_until(func() -> bool: return _robot.find_spot(step.id) != null, step.id)
		await _pictures.add(step.id)
		await _press_spot(step.id, is_gone)
	await _wait_until(
			func() -> bool: return _robot.find_spot(chapter.shadow.id) != null, "the child")
	await _pictures.add(chapter.id + "_child")


func _walk_corridor(index: int) -> void:
	var corridor := _story.corridors.corridors[index]
	await _look_at(corridor.lines[1].text, "corridor_%d" % (index + 1))
	await _press(corridor.options[index % 2].text)


func _write_notes(chapter: Chapter) -> void:
	await _press("Archivist")
	await _pictures.add(chapter.id + "_hint")
	for id in chapter.note_ids():
		await _press_spot(id, GameState.has_note)
	await _press("Photographer")
	await _pictures.add(chapter.id + "_ticks")


func _photograph(photo_id: StringName) -> void:
	await _press_spot(photo_id, GameState.has_photo)


func _press_spot(id: StringName, is_done: Callable) -> void:
	var press := func() -> bool:
		var spot := _robot.find_spot(id)
		if spot != null and _robot.find_button(HINT) != null and not is_done.call(id):
			_robot.press(spot)
		return is_done.call(id)
	await _wait_until(press, "spot '%s'" % id)


func _look_at(line: String, picture_name: String) -> void:
	await _wait_until(_robot.is_text_visible.bind(line), line)
	await _pause(0.4)
	await _pictures.add(picture_name)


func _press_prompted(prompted: PromptedSpot) -> void:
	await _wait_until(_robot.is_text_visible.bind(prompted.prompt), prompted.prompt)
	await _pictures.add(prompted.spot.id)
	_robot.press(_robot.find_spot(prompted.spot.id))


func _answer(question: Question) -> void:
	await _wait_until(_robot.is_text_visible.bind(question.question), question.question)
	if question is ChoiceQuestion:
		await _choose_option(question as ChoiceQuestion)
		return
	var id_in_name: StringName
	if question is PhotoQuestion:
		for id in (question as PhotoQuestion).answer:
			await _press(_story.find_photo(id).label)
			id_in_name = id
	else:
		for id in (question as OrderQuestion).answer:
			_robot.press(_robot.find_order_card(id))
			id_in_name = id
	await _pause(0.3)
	await _pictures.add("board_" + id_in_name)
	for text in ANSWER_BUTTONS:
		var button := _robot.find_button(text)
		if button != null:
			_robot.press(button)
	if question is OrderQuestion and (question as OrderQuestion).has_windows():
		await _pause(0.3)
		await _pictures.add("rooms_revealed")
		await _press(OrderBoard.GO_ON_TEXT)


## Tries a wrong sentence first, to see the reply and the hint.
func _choose_option(question: ChoiceQuestion) -> void:
	for option in question.options:
		if not option.is_right:
			await _press(option.text)
			break
	await _pause(0.3)
	await _pictures.add("choice")
	await _press(question.right_option().text)


func _press(text: String) -> void:
	if await _wait_until(func() -> bool: return _robot.find_button(text) != null, text):
		# A menu without a recommended answer listens only after a moment.
		await _pause(2.0 * MenuPanel.READING_SECONDS / SPEED)
		_robot.press(_robot.find_button(text))
		await _pause(0.1)


func _press_all(texts: Array[String]) -> void:
	for text in texts:
		await _press(text)


## Reads on through the dialogue meanwhile. False when the thing never came.
func _wait_until(is_true: Callable, description: String) -> bool:
	var deadline := Time.get_ticks_msec() + int(PATIENCE_SECONDS * 1000.0)
	while not is_true.call():
		if Time.get_ticks_msec() > deadline:
			push_error("Waited in vain for " + description)
			await _pictures.add("stuck")
			_finish()
			await get_tree().create_timer(INF).timeout
			return false
		if _robot.find_button(NEXT) != null:
			_robot.press(_robot.find_button(NEXT))
		await _pause(POLL_SECONDS)
	return true


## Real seconds, whatever the speed of the game.
func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _finish() -> void:
	OS.remove_logger(_errors)
	for message in _errors.messages:
		print("ERROR  ", message)
	print("%d pictures in %s, %d errors" % [
			_pictures.count, ProjectSettings.globalize_path(_part.folder), _errors.messages.size()])
	await Sound.shut_down()
	# After a long run the audio thread is slower to let go of the music.
	await _pause(1.5)
	get_tree().quit(0 if _errors.messages.is_empty() else 1)
