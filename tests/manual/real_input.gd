extends Node
## Plays the first minutes with real mouse clicks and keys, at the size of the window,
## and saves a picture after each step in user://real_input.
##
## godot --path . --resolution 812x375 res://tests/manual/real_input.tscn
##
## It reports an error when something that should be pressed is missing or covered.

const FOLDER := "user://real_input"
const MAIN := preload("res://game/main.tscn")
const PATIENCE_SECONDS := 15.0
const NEXT := "Next"
const HINT := "Hint"
const SPOTS_TO_VISIT := 3

var _story := StoryLibrary.load_all()
var _robot: Robot
var _pictures := 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	# The player's own progress stays untouched.
	GameState.folder = FOLDER
	GameState.delete_progress()
	var main := MAIN.instantiate()
	add_child(main)
	_robot = Robot.new(main)
	await _pause(1.0)
	await _watch_the_animations()
	await _look_around()
	await Sound.shut_down()
	get_tree().quit()


func _watch_the_animations() -> void:
	await _press_button(_story.title.watch_animations)
	await _press_button(_story.animation_viewer.actions[0].text)
	await _pause(1.0)
	await _take_picture("viewer")
	await _press_button(_story.animation_viewer.back)


func _look_around() -> void:
	await _press_button(_story.title.open_first_case)
	await _wait_for_button(NEXT)
	await _pause(1.0)
	await _take_picture("intro")
	for line in _story.chapters[0].intro:
		await _press_key(KEY_ENTER)
		await _pause(0.5)
	await _wait_for_button(HINT)
	await _press_button(HINT)
	await _pause(0.5)
	await _take_picture("exploring")
	await _press_key(KEY_RIGHT)
	await _pause(1.5)
	for spot in _story.chapters[0].spots.slice(0, SPOTS_TO_VISIT):
		await _press_spot(spot.id)
		await _wait_for_button(NEXT)
		await _pause(0.5)
		await _take_picture(spot.id)
		await _press_button(NEXT)
	await _press_button("Freeze time")
	await _pause(1.0)
	await _take_picture("frozen")
	await _press_button("Let time run")
	await _press_button("Case file")
	await _pause(0.8)
	await _take_picture("case_file")


func _press_button(text: String) -> void:
	await _wait_for_button(text)
	var button := _robot.find_button(text)
	if button != null:
		await _click(button, "the button '%s'" % text)
		await _pause(0.4)


func _press_spot(spot_id: StringName) -> void:
	var spot := _robot.find_spot(spot_id)
	if spot == null:
		push_error("The spot '%s' cannot be pressed" % spot_id)
		return
	await _click(spot, "the spot '%s'" % spot_id)


func _wait_for_button(text: String) -> void:
	var deadline := Time.get_ticks_msec() + int(PATIENCE_SECONDS * 1000.0)
	while _robot.find_button(text) == null:
		if Time.get_ticks_msec() > deadline:
			push_error("No visible button '%s'" % text)
			await _take_picture("stuck")
			return
		await _pause(0.05)


## Clicks the middle of a control, after checking that nothing lies over it.
func _click(control: Control, description: String) -> void:
	var place := _robot.middle_of(control)
	var move := InputEventMouseMotion.new()
	move.position = place
	move.global_position = place
	Input.parse_input_event(move)
	await _pause(0.05)
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered == null or hovered != control and not control.is_ancestor_of(hovered):
		push_error("%s is covered by %s" % [description, hovered])
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = is_pressed
		event.position = place
		event.global_position = place
		Input.parse_input_event(event)
		await _pause(0.05)


func _press_key(key: Key) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await _pause(0.05)


func _take_picture(step: String) -> void:
	await RenderingServer.frame_post_draw
	_pictures += 1
	var size := get_window().size
	get_viewport().get_texture().get_image().save_jpg(
			"%s/%dx%d_%02d_%s.jpg" % [FOLDER, size.x, size.y, _pictures, step])


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
