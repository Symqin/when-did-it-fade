class_name CloseEnding
extends StoryStep
## Ending "Close the case": one woman opens the curtain and gives the drawing a face.
## The saved case stays at the report, so that the other ending can be seen as well.

const ON_THE_HILL := &"sunday_on_the_hill"

@export_group("Cards")
@export_range(0.0, 10.0, 0.1, "suffix:s") var empty_card_seconds := 0.7
@export_range(0.0, 10.0, 0.1, "suffix:s") var last_card_seconds := 3.0

@export_group("The woman")
## From lifting her hand to the moment the curtain moves.
@export_range(0.0, 5.0, 0.01, "suffix:s") var reach_seconds := 0.52
@export_range(0.0, 5.0, 0.01, "suffix:s") var bend_to_pencil_seconds := 0.75
@export_range(0.0, 5.0, 0.01, "suffix:s") var after_pencil_seconds := 0.5
@export_range(0.0, 5.0, 0.01, "suffix:s") var bend_to_drawing_seconds := 0.7
## From picking the drawing up to walking away with it.
@export_range(0.0, 5.0, 0.01, "suffix:s") var pick_up_seconds := 0.55
## From lifting the drawing to the board until it hangs, and until she lets go.
@export_range(0.0, 5.0, 0.01, "suffix:s") var pin_seconds := 0.6
@export_range(0.0, 5.0, 0.01, "suffix:s") var let_go_seconds := 0.45
## How long she looks at the finished drawing before the last card.
@export_range(0.0, 10.0, 0.1, "suffix:s") var look_at_drawing_seconds := 3.2
## How long she holds the string before the last card.
@export_range(0.0, 10.0, 0.1, "suffix:s") var hold_the_string_seconds := 4.5

var _text: CloseEndingText
var _woman: Actor
var _strokes: Array[PackedVector2Array] = []

@onready var _entrance: Marker2D = %Entrance
@onready var _first_place: Marker2D = %FirstPlace
@onready var _at_the_curtain: Marker2D = %AtTheCurtain
@onready var _at_the_pencil: Marker2D = %AtThePencil
@onready var _at_the_drawing: Marker2D = %AtTheDrawing
@onready var _at_the_board: Marker2D = %AtTheBoard
@onready var _at_the_string: Marker2D = %AtTheString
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
	await _answer_the_phone()
	await _take_the_string()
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
	# With the daylight the music and the birds of the first room come back.
	Sound.set_chapter_mood(0)
	Sound.restart_music()
	Sound.enter_room(story.chapters[0].room)
	_woman.pose = Actor.Pose.PULL
	await stage.open_curtain()
	_woman.pose = Actor.Pose.NONE
	await ui.say(_text.curtain_open)


func _pick_up_pencil() -> void:
	ui.hide_panel()
	await stage.roll_pencil_in()
	await wait_for_press(_text.pencil)
	await _walk_to(_at_the_pencil)
	await _bend_down(bend_to_pencil_seconds)
	stage.take(_text.pencil.spot.id)
	Sound.play(Sound.Effect.PENCIL)
	_woman.pose = Actor.Pose.NONE
	await wait(after_pencil_seconds)


func _give_drawing_a_face() -> void:
	await wait_for_press(_text.floor_drawing)
	await _walk_to(_at_the_drawing)
	await _bend_down(bend_to_drawing_seconds)
	_strokes = await ui.draw_face()
	ui.hide_panel()
	stage.show_floor_drawing(false)
	_woman.hold(true)
	Sound.play(Sound.Effect.PAPER_PLACE)
	_woman.pose = Actor.Pose.NONE
	await wait(pick_up_seconds)
	await _pin_up()


## She carries the drawing to the board; the player's lines are seen when it hangs there.
func _pin_up() -> void:
	await _walk_to(_at_the_board)
	_woman.pose = Actor.Pose.REACH
	await wait(pin_seconds)
	set_surroundings(_text.heading, _text.wall_color)
	stage.pin_drawing(_strokes)
	_woman.hold(false)
	Sound.play(Sound.Effect.PIN)
	# The hour was never found, but time runs again.
	Sound.set_clock_ticking(true)
	await wait(let_go_seconds)
	_woman.pose = Actor.Pose.NONE


func _answer_the_phone() -> void:
	ui.hide_panel()
	_turn_to_drawing()
	await wait(look_at_drawing_seconds)
	var has_asked := CorridorText.has_mostly_asked(GameState.corridor_choices.values())
	await ui.write_message(_text.phone if has_asked else _text.phone.with_cheerful_message())


## The kite has been outside since the first chapter. Now somebody holds it.
func _take_the_string() -> void:
	await wait_for_press(_text.string)
	ui.hide_panel()
	await _walk_to(_at_the_string)
	_woman.pose = Actor.Pose.REACH
	await wait(reach_seconds)
	stage.take(_text.string.spot.id)
	Sound.play(Sound.Effect.CURTAIN)
	await wait(hold_the_string_seconds)


func _finish() -> void:
	await stage.play_cutscene(ON_THE_HILL)
	var card := _text.card_none_recorded
	await ui.title_card(card.title, card.subtitle, last_card_seconds)
	Sound.set_clock_ticking(false)
	await ui.show_ending(_text.page, _strokes)


func _turn_to_drawing() -> void:
	await _walk_to(_looking_at_the_wall)
	detectives.face(Actor.WOMAN, -1)


func _walk_to(place: Marker2D) -> void:
	await detectives.walk(Actor.WOMAN, place.global_position.x)


## Down to something on the floor.
func _bend_down(seconds: float) -> void:
	_woman.pose = Actor.Pose.BEND
	await wait(seconds)
