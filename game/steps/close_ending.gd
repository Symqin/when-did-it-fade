class_name CloseEnding
extends StoryStep
## Ending "Close the case": one woman finishes the count, opens the wardrobe and the curtain,
## and gives the drawing a face.
## The saved case stays at the report, so that the other ending can be seen as well.

const YOUR_TURN := &"your_turn"
const BACK_TO_REPORT := &"report"

## How close the picture comes when the wardrobe is open; 1 is not at all.
@export_range(1.0, 2.0, 0.05) var found_closeness := 1.35

@export_group("Cards")
@export_range(0.0, 10.0, 0.1, "suffix:s") var empty_card_seconds := 0.7

@export_group("The woman")
## From lifting her hand to the moment the curtain moves.
@export_range(0.0, 5.0, 0.01, "suffix:s") var reach_seconds := 0.52
## How long nobody says a word in front of the open wardrobe.
@export_range(0.0, 10.0, 0.1, "suffix:s") var found_seconds := 1.5
## How long she looks back at the empty wardrobe, in the daylight.
@export_range(0.0, 10.0, 0.1, "suffix:s") var look_back_seconds := 1.4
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

var _text: CloseEndingText
var _woman: Actor
var _strokes: Array[PackedVector2Array] = []

@onready var _last_photo_places: StandingPlaces = %LastPhotoPlaces
@onready var _entrance: Marker2D = %Entrance
@onready var _first_place: Marker2D = %FirstPlace
@onready var _at_the_wardrobe: Marker2D = %AtTheWardrobe
@onready var _child_found: Marker2D = %ChildFound
@onready var _at_the_curtain: Marker2D = %AtTheCurtain
@onready var _at_the_pencil: Marker2D = %AtThePencil
@onready var _at_the_drawing: Marker2D = %AtTheDrawing
@onready var _at_the_board: Marker2D = %AtTheBoard
@onready var _looking_at_the_wall: Marker2D = %LookingAtTheWall


func perform() -> StringName:
	_text = story.close_ending
	ui.set_case_file_visible(false)
	await ui.say(_text.decision)
	ui.hide_panel()
	await ui.title_card("", "", empty_card_seconds, _show_one_woman)
	_woman = stage.actor(Actor.WOMAN)
	await _walk_to(_first_place)
	await _remember_last_door()
	await _finish_the_count()
	await _open_wardrobe()
	await _open_curtain()
	await _pick_up_pencil()
	await _give_drawing_a_face()
	await _answer_the_phone()
	return await _finish()


func _show_one_woman() -> void:
	stage.show_room(story.last_chapter().room)
	stage.show_floor_drawing()
	detectives.cast({ Actor.WOMAN: _entrance.global_position.x })


## What she says depends on the choice at the door of this room.
func _remember_last_door() -> void:
	var last_corridor := story.chapters[-2].id
	var lines := _text.lines_about_door(GameState.corridor_choices.get(last_corridor, &""))
	if not lines.is_empty():
		await ui.say(lines)


## She closes her eyes, and the player counts. Nobody helps, and nothing else is heard.
func _finish_the_count() -> void:
	await wait_for_press(_text.wardrobe)
	ui.hide_panel()
	Sound.hush_music()
	await _walk_to(_at_the_wardrobe)
	detectives.face(Actor.WOMAN, 1)
	await ui.count_to_ten(_text.count)


## It is still silent, and the player opens it.
func _open_wardrobe() -> void:
	await wait_for_press(_text.hiding_place)
	ui.hide_panel()
	_woman.pose = Actor.Pose.REACH
	await wait(reach_seconds)
	Sound.play(Sound.Effect.CURTAIN)
	await stage.act(&"open_wardrobe")
	stage.lean_in(_child_found.global_position, found_closeness)
	_woman.pose = Actor.Pose.NONE
	await wait(found_seconds)
	await ui.say(_text.found)


func _open_curtain() -> void:
	stage.lean_out()
	await wait_for_press(_text.curtain)
	ui.hide_panel()
	await _walk_to(_at_the_curtain)
	_woman.pose = Actor.Pose.REACH
	await wait(reach_seconds)
	Sound.play(Sound.Effect.CURTAIN)
	# With the daylight the colours, the music and the birds of the first room come back.
	stage.set_faded(false)
	Sound.set_chapter_mood(0)
	Sound.restart_music()
	Sound.enter_room(story.chapters[0].room)
	_woman.pose = Actor.Pose.PULL
	await stage.act(&"open_curtain")
	_woman.pose = Actor.Pose.NONE
	await ui.say(_text.curtain_open)
	ui.hide_panel()
	detectives.face(Actor.WOMAN, -1)
	await wait(look_back_seconds)


func _pick_up_pencil() -> void:
	await stage.act(&"roll_pencil_in")
	await wait_for_press(_text.pencil)
	await _walk_to(_at_the_pencil)
	await _bend_down(bend_to_pencil_seconds)
	stage.act(&"take_pencil")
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


## The warm music of the first room stays until the last page is closed.
func _finish() -> StringName:
	Sound.set_clock_ticking(false)
	await stage.play_cutscene(YOUR_TURN)
	# The street has turned dark, and the page comes out of that: the grey room is not seen again.
	var answer := await ui.show_ending(_text.page, _strokes)
	if answer == BACK_TO_REPORT:
		_show_last_room()
		ui.set_case_file_visible(true)
		Sound.set_chapter_mood(GameState.chapter_index)
		stage.set_faded(GameState.is_faded)
	return answer


## The case is at the report again.
func _show_last_room() -> void:
	var chapter := story.last_chapter()
	set_surroundings(chapter.title, chapter.wall_color)
	stage.show_room(chapter.room)
	detectives.cast(_last_photo_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)


func _turn_to_drawing() -> void:
	await _walk_to(_looking_at_the_wall)
	detectives.face(Actor.WOMAN, -1)


func _walk_to(place: Marker2D) -> void:
	await detectives.walk(Actor.WOMAN, place.global_position.x)


## Down to something on the floor.
func _bend_down(seconds: float) -> void:
	_woman.pose = Actor.Pose.BEND
	await wait(seconds)
