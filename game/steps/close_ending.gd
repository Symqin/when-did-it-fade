class_name CloseEnding
extends StoryStep
## Ending "Close the case": one woman opens the curtain and gives the drawing a face.

@export_group("Cards")
@export_range(0.0, 10.0, 0.1, "suffix:s") var empty_card_seconds := 0.7
@export_range(0.0, 10.0, 0.1, "suffix:s") var last_card_seconds := 4.2

@export_group("The woman")
## From lifting her hand to the moment the curtain moves.
@export_range(0.0, 5.0, 0.01, "suffix:s") var reach_seconds := 0.52
@export_range(0.0, 5.0, 0.01, "suffix:s") var bend_to_pencil_seconds := 0.42
@export_range(0.0, 5.0, 0.01, "suffix:s") var after_pencil_seconds := 0.3
@export_range(0.0, 5.0, 0.01, "suffix:s") var bend_to_drawing_seconds := 0.48
## How long she looks at the finished drawing before the last card.
@export_range(0.0, 10.0, 0.1, "suffix:s") var look_at_drawing_seconds := 3.2

var _text: CloseEndingText
var _woman: Actor

@onready var _entrance: Marker2D = %Entrance
@onready var _first_place: Marker2D = %FirstPlace
@onready var _at_the_curtain: Marker2D = %AtTheCurtain
@onready var _at_the_pencil: Marker2D = %AtThePencil
@onready var _at_the_drawing: Marker2D = %AtTheDrawing
@onready var _looking_at_the_wall: Marker2D = %LookingAtTheWall


func perform() -> StringName:
	_text = story.close_ending
	ui.set_case_file_visible(false)
	await ui.say(_text.decision)
	ui.hide_panel()
	await ui.title_card("", "", empty_card_seconds, _show_one_woman)
	_woman = stage.actor(Actor.WOMAN)
	await _walk_to(_first_place)
	await _open_curtain()
	await _pick_up_pencil()
	await _give_drawing_a_face()
	await _finish()
	return DONE


func _show_one_woman() -> void:
	stage.show_room(story.last_chapter().room)
	stage.show_floor_drawing()
	detectives.cast({ Actor.WOMAN: _entrance.global_position.x })


func _open_curtain() -> void:
	await wait_for_press(_text.curtain)
	await _walk_to(_at_the_curtain)
	_woman.pose = Actor.Pose.REACH
	await wait(reach_seconds)
	Sound.play(Sound.Effect.CURTAIN)
	# With the daylight the music comes back to where it was in the beginning.
	Sound.set_chapter_mood(0)
	await stage.open_curtain()
	_woman.pose = Actor.Pose.NONE
	await ui.say(_text.curtain_open)


func _pick_up_pencil() -> void:
	ui.hide_panel()
	await stage.roll_pencil_in()
	await wait_for_press(_text.pencil)
	await _walk_to(_at_the_pencil)
	await _bend_down(bend_to_pencil_seconds)
	stage.remove_pencil()
	_woman.pose = Actor.Pose.NONE
	await wait(after_pencil_seconds)


func _give_drawing_a_face() -> void:
	await wait_for_press(_text.floor_drawing)
	await _walk_to(_at_the_drawing)
	await _bend_down(bend_to_drawing_seconds)
	var strokes := await ui.draw_face()
	set_surroundings(_text.heading, _text.wall_color)
	_woman.pose = Actor.Pose.NONE
	stage.pin_drawing(strokes)
	Sound.play(Sound.Effect.PIN)
	# The hour was never found, but time runs again.
	Sound.set_clock_ticking(true)


func _finish() -> void:
	ui.hide_panel()
	_turn_to_drawing()
	await wait(look_at_drawing_seconds)
	var card := _text.card_none_recorded
	await ui.title_card(card.title, card.subtitle, last_card_seconds)
	Sound.set_clock_ticking(false)
	GameState.delete_progress()
	await ui.choose(_text.menu.text, _text.menu.options)


func _turn_to_drawing() -> void:
	await _walk_to(_looking_at_the_wall)
	detectives.face(Actor.WOMAN, -1)


func _walk_to(place: Marker2D) -> void:
	await detectives.walk(Actor.WOMAN, place.global_position.x)


## The sad pose bends forward, which also reads as reaching for the floor.
func _bend_down(seconds: float) -> void:
	_woman.pose = Actor.Pose.SAD
	await wait(seconds)
