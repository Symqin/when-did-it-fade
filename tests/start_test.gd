class_name StartTest
extends Node
## The real main scene starts, joins its parts and arrives at the title menu.

const MAIN := preload("res://game/main.tscn")
const WAIT_SECONDS := 1.0


func run(check: Check) -> void:
	GameState.delete_progress()
	var main := MAIN.instantiate()
	add_child(main)
	var robot := Robot.new(main)
	await get_tree().create_timer(WAIT_SECONDS).timeout
	check.is_true(
			robot.find_button(StoryLibrary.load_all().title.new_case) != null,
			"the title menu is there")
	check.is_true(robot.stage().is_visible_in_tree(), "the stage is there")
	Robot.press_action(&"ui_cancel")
	await get_tree().process_frame
	check.is_true(robot.find_button("Done") == null, "Escape does nothing at the title")
	robot.press(robot.find_button(StoryLibrary.load_all().title.new_case))
	await get_tree().create_timer(WAIT_SECONDS).timeout
	Robot.press_action(&"ui_cancel")
	await get_tree().process_frame
	check.is_true(robot.find_button("Done") != null, "Escape opens the settings in a case")
	Robot.press_action(&"ui_cancel")
	await get_tree().process_frame
	check.is_true(robot.find_button("Done") == null, "and closes them")
	main.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().create_timer(0.1).timeout
	check.is_true(robot.find_button("Done") != null, "so does the back button of a phone")
	main.queue_free()
	get_tree().auto_accept_quit = true
	get_tree().quit_on_go_back = true
	await get_tree().process_frame
	GameState.delete_progress()
