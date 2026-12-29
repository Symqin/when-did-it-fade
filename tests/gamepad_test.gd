class_name GamepadTest
extends Node
## A gamepad alone is enough: every room is explored to the end in the real game, and wherever
## there is a single thing to press, it has the focus already.

const MAIN := preload("res://game/main.tscn")
const SPEED := 25.0
## Presses of one button until it is clear that the focus never gets there.
const MOST_PRESSES := 40
const PATIENCE_SECONDS := 12.0
const HINT := "Hint"
const NEXT := "Next"
const DONE := "Done"

## The others are in gamepad_later_rooms_test.gd, so that a busy computer has time for all.
var _rooms: Array = range(4)
var _story := StoryLibrary.load_all()
var _check: Check
var _main: Node
var _robot: Robot


func run(check: Check) -> void:
	_check = check
	for index in _rooms:
		await _open_room(index)
		await _explore(_story.chapters[index])
		if index == _story.chapters.size() - 1:
			await _test_prompts()
		_main.free()
	Engine.time_scale = 1.0
	get_tree().auto_accept_quit = true
	get_tree().quit_on_go_back = true
	GameState.start_new_case()
	GameState.delete_progress()


## With one photo already taken, so that nobody says the greeting.
func _open_room(index: int) -> void:
	var chapter := _story.chapters[index]
	GameState.start_new_case()
	GameState.chapter_index = index
	GameState.add_photo(chapter.spots[0].id)
	for suspect in chapter.suspects:
		GameState.finished.append(StringName("%s/%s_greeting" % [chapter.id, suspect.id]))
	GameState.save_progress()
	_main = MAIN.instantiate()
	add_child(_main)
	_robot = Robot.new(_main)
	# Without a picture the shader cannot tell where a hint starts from.
	var veil: CanvasItem = _robot.stage().get_node("%Veil")
	(veil.material as ShaderMaterial).set_shader_parameter(&"for_a_hint", 0.0)
	Engine.time_scale = SPEED
	await _until(func() -> bool: return _robot.find_button(_story.title.continue_case) != null)
	_robot.press(_robot.find_button(_story.title.continue_case))
	await _until(_is_exploring)


func _explore(chapter: Chapter) -> void:
	var is_alone := chapter.alone_until != &""
	if not is_alone:
		await _press_button(DetectiveButton, Actor.ARCHIVIST)
		for id in chapter.note_ids():
			await _press_spot(id, GameState.has_note)
		await _press_button(DetectiveButton, Actor.PHOTOGRAPHER)
	# Alone, she writes her note right after the photo.
	var is_seen := GameState.has_note if is_alone else GameState.has_photo
	for spot in chapter.spots:
		if not is_seen.call(spot.id):
			await _press_spot(spot.id, is_seen)
	await _go_to(func(control: Control) -> bool:
			return control is Button and (control as Button).text == BarButtons.FREEZE_TEXT)
	await _push(JOY_BUTTON_A)
	if chapter.game != null:
		for step in chapter.game.steps:
			var name_of_step := StringName("%s/%s" % [chapter.id, step.id])
			await _press_spot(step.id, GameState.is_finished.bind(name_of_step).unbind(1))
	await _press_spot(chapter.shadow.id, GameState.has_photo)
	_check.is_true(RoomProgress.new(chapter).is_complete(),
			"%s can be explored with a gamepad" % chapter.id)
	await _go_to(func(control: Control) -> bool: return control.name == &"Finish")


func _press_button(type: Script, detective: StringName) -> void:
	await _go_to(func(control: Control) -> bool:
			return is_instance_of(control, type) and control.get(&"detective") == detective)
	await _push(JOY_BUTTON_A)


func _press_spot(id: StringName, is_done: Callable) -> void:
	await _until(_is_exploring)
	await _go_to(func(control: Control) -> bool:
			return control is SpotButton and (control as SpotButton).id == id)
	var spot := _robot.find_spot(id)
	await _push(JOY_BUTTON_A, spot.hold_seconds if spot != null else 0.0)
	await _until(is_done.bind(id))
	_check.is_true(is_done.call(id), "a gamepad can press '%s'" % id)
	await _until(_is_exploring)


## With the cross, as a player would.
func _go_to(is_wanted: Callable) -> void:
	for time in MOST_PRESSES:
		var control := get_viewport().gui_get_focus_owner()
		if control != null and is_wanted.call(control):
			return
		await _push(JOY_BUTTON_DPAD_RIGHT)
	_check.is_true(false, "the focus stays at %s" % get_viewport().gui_get_focus_owner())


## Everything that asks for one thing only: the last photo, the lost camera, the last room.
func _test_prompts() -> void:
	var step := StoryStep.new()
	add_child(step)
	step.stage = _robot.stage()
	step.ui = _main.find_children("*", "GameUi", true, false)[0]
	var ending := _story.close_ending
	# The room itself listens as well, for as long as somebody explores it.
	for runner in _main.find_children("*", "ChapterRunner", true, false):
		runner.free()
	step.stage.show_room(ending.room)
	for prompted: PromptedSpot in [_story.last_photo.take_photo, _story.file_ending.camera,
			ending.wardrobe, ending.curtain, ending.pencil, ending.floor_drawing]:
		var ended: Array[bool] = [false]
		_wait_for(step, prompted, ended)
		await get_tree().process_frame
		_check_focus(prompted.spot.id)
		await _push(JOY_BUTTON_A)
		_check.is_true(ended[0], "a gamepad can press '%s'" % prompted.spot.id)
	await _test_prompt_below_the_settings(step, ending.curtain)
	step.free()


## The settings were opened while somebody was still walking to the place of the prompt.
func _test_prompt_below_the_settings(step: StoryStep, prompted: PromptedSpot) -> void:
	step.ui.show_settings(PlayerSettings.new(), true)
	_wait_for(step, prompted, [false])
	await get_tree().process_frame
	_robot.press(_robot.find_button(DONE))
	await get_tree().process_frame
	_check_focus(prompted.spot.id)


func _wait_for(step: StoryStep, prompted: PromptedSpot, ended: Array[bool]) -> void:
	await step.wait_for_press(prompted)
	ended[0] = true


func _check_focus(id: StringName) -> void:
	var spot := get_viewport().gui_get_focus_owner() as SpotButton
	_check.is_true(spot != null and spot.id == id, "'%s' has the focus" % id)


func _is_exploring() -> bool:
	return _robot.find_button(HINT) != null or _main.find_child("Finish", true, false).is_visible_in_tree()


## Reads on with the gamepad meanwhile. Gives up after a while; the next check then fails.
func _until(is_true: Callable) -> void:
	var deadline := Time.get_ticks_msec() + int(PATIENCE_SECONDS * 1000.0)
	while not is_true.call() and Time.get_ticks_msec() < deadline:
		var button := get_viewport().gui_get_focus_owner() as Button
		if button != null and button.text == NEXT:
			await _push(JOY_BUTTON_A)
		await get_tree().process_frame


func _push(button: JoyButton, seconds := 0.0) -> void:
	for is_down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = is_down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		if is_down and seconds > 0.0:
			await get_tree().create_timer(seconds + 0.5).timeout
	await get_tree().process_frame
