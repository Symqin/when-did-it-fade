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
			robot.find_button(StoryLibrary.load_all().title.open_first_case) != null,
			"the title menu is there")
	check.is_true(robot.stage().is_visible_in_tree(), "the stage is there")
	main.queue_free()
	get_tree().auto_accept_quit = true
	await get_tree().process_frame
