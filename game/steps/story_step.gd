class_name StoryStep
extends Node
## One part of the story that runs from beginning to end and may wait for the player.
##
## A step lives only while it runs. When its node is freed, everything it waits for is forgotten.

## Outcome of a step after which there is only one way to go on.
const DONE := &"done"

var stage: StageView
var ui: GameUi
var story: StoryLibrary
var detectives: Detectives
var case_file: CaseFileOpener


## Plays the step and returns its outcome. Every step has its own version.
func perform() -> StringName:
	await get_tree().process_frame
	return DONE


## Plays another step as part of this one.
func run(step: StoryStep) -> StringName:
	step.stage = stage
	step.ui = ui
	step.story = story
	step.detectives = detectives
	step.case_file = case_file
	add_child(step)
	var outcome := await step.perform()
	step.queue_free()
	return outcome


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Shows a single thing to press and waits until the player has pressed it.
func wait_for_press(prompted: PromptedSpot) -> void:
	stage.show_spots([prompted.spot] as Array[Spot])
	stage.hint_spots()
	ui.show_prompt(prompted.prompt)
	while await stage.spot_pressed != prompted.spot.id:
		pass
	stage.clear_spots()


## Name above the picture and colour around it.
func set_surroundings(heading: String, wall_color: Color) -> void:
	ui.set_heading(heading)
	ui.set_wall_color(wall_color)
