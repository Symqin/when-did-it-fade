extends Node
## Plays the real scenes from the title to both endings, takes pictures and reports errors.
## Needs a window; the pictures go to user://playthrough.
##
## godot --path . res://tests/playthrough_real.tscn

const SPEED := 6.0
const FOLDER := "user://playthrough"
## Real seconds to wait for a button or a prompt before giving up.
const PATIENCE_SECONDS := 20.0
const POLL_SECONDS := 0.05
const NEXT := "Next"
const HINT := "Hint"
const FREEZE := "Freeze time"
const SMALL_SMILE := "Draw a small smile for me"
const PIN := "Pin it to the wall"
const LEAVE_EMPTY := "Leave it empty"
const ANSWER_BUTTONS: Array[String] = ["Use this photo", "Connect these two"]

var _story := StoryLibrary.load_all()
var _errors := ErrorCounter.new()
var _robot: Robot
var _picture_count := 0


func _ready() -> void:
	OS.add_logger(_errors)
	DirAccess.make_dir_recursive_absolute(FOLDER)
	GameState.folder = FOLDER
	GameState.delete_progress()
	var main := (load("res://game/main.tscn") as PackedScene).instantiate()
	add_child(main)
	_robot = Robot.new(main)
	Engine.time_scale = SPEED
	await _play()
	_finish()


func _play() -> void:
	await _take_picture("title")
	await _press(_story.title.open_first_case)
	for chapter in _story.chapters:
		await _play_chapter(chapter)
	await _press_prompted(_story.last_photo.take_photo)
	await _press(_story.last_photo.photo_button)
	await _press(_story.report.hours[0])
	await _look_at(_story.report.why_not(_story.report.hours[0])[0].text, "hour_ruled_out")
	await _press(LEAVE_EMPTY)
	await _press(_story.report.decision.options[0].text)
	await _look_at(_story.freeze_ending.first_room_again[2].text, "first_room_again")
	await _press(_story.freeze_ending.menu.options[1].text)
	await _press(LEAVE_EMPTY)
	await _press(_story.report.decision.options[1].text)
	for prompted: PromptedSpot in [
			_story.close_ending.curtain, _story.close_ending.pencil,
			_story.close_ending.floor_drawing]:
		await _press_prompted(prompted)
	await _press(SMALL_SMILE)
	await _press(PIN)
	await _pause(2.0)
	await _take_picture("pinned")
	await _press(_story.close_ending.menu.options[0].text)
	await _pause(1.0)
	await _take_picture("title_again")


func _play_chapter(chapter: Chapter) -> void:
	for spot in chapter.spots:
		await _photograph(spot.id)
	await _wait_until(func() -> bool: return _robot.find_button(HINT) != null, "the investigation")
	await _press(FREEZE)
	await _pause(0.5)
	await _take_picture(chapter.id + "_frozen")
	await _photograph(chapter.shadow.id)
	for question in chapter.board:
		await _answer(question)
	for suspect in chapter.suspects:
		await _look_at(suspect.testimony[0].text, suspect.id)
		await _answer(suspect.question)


## A detective who is busy does not react, so this asks again until the photo is there.
func _photograph(photo_id: StringName) -> void:
	var has_photo := func() -> bool:
		var spot := _robot.find_spot(photo_id)
		if spot != null and _robot.find_button(HINT) != null and not GameState.has_photo(photo_id):
			_robot.press(spot)
		return GameState.has_photo(photo_id)
	await _wait_until(has_photo, "photo '%s'" % photo_id)


func _look_at(line: String, picture_name: String) -> void:
	await _wait_until(_robot.is_text_visible.bind(line), line)
	await _pause(0.4)
	await _take_picture(picture_name)


func _press_prompted(prompted: PromptedSpot) -> void:
	await _wait_until(_robot.is_text_visible.bind(prompted.prompt), prompted.prompt)
	await _take_picture(prompted.spot.id)
	_robot.press(_robot.find_spot(prompted.spot.id))


func _answer(question: BoardQuestion) -> void:
	await _wait_until(_robot.is_text_visible.bind(question.question), question.question)
	for id in question.answer:
		await _press(_story.find_photo(id).label)
	await _pause(0.3)
	await _take_picture("board_" + question.answer[0])
	for text in ANSWER_BUTTONS:
		var button := _robot.find_button(text)
		if button != null:
			_robot.press(button)


func _press(text: String) -> void:
	var is_there := func() -> bool: return _robot.find_button(text) != null
	if await _wait_until(is_there, "button '%s'" % text):
		_robot.press(_robot.find_button(text))
		await _pause(0.1)


## Reads on through the dialogue while it waits. False when the thing never came.
func _wait_until(is_true: Callable, description: String) -> bool:
	var deadline := Time.get_ticks_msec() + int(PATIENCE_SECONDS * 1000.0)
	while not is_true.call():
		if Time.get_ticks_msec() > deadline:
			push_error("Waited in vain for " + description)
			await _take_picture("stuck")
			_finish()
			await get_tree().create_timer(INF).timeout
			return false
		var next := _robot.find_button(NEXT)
		if next != null:
			_robot.press(next)
		await _pause(POLL_SECONDS)
	return true


## Real seconds, whatever the speed of the game.
func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _take_picture(picture_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_picture_count += 1
	var path := "%s/%02d_%s.jpg" % [FOLDER, _picture_count, picture_name]
	get_viewport().get_texture().get_image().save_jpg(path)


func _finish() -> void:
	OS.remove_logger(_errors)
	for message in _errors.messages:
		print("ERROR  ", message)
	print("%d pictures in %s, %d errors" % [
			_picture_count, ProjectSettings.globalize_path(FOLDER), _errors.messages.size()])
	await Sound.shut_down()
	# After a long run the audio thread is slower to let go of the music.
	await _pause(1.5)
	get_tree().quit(0 if _errors.messages.is_empty() else 1)
