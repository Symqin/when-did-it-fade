class_name CloseEnding
extends StoryStep
## Ending "Close the case": one woman finishes the count, opens the wardrobe and the curtain,
## and gives the drawing a face.
## The saved case stays at the report, so that the other ending can be seen as well.

const YOUR_TURN := &"your_turn"
const BACK_TO_REPORT := &"report"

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

var _text: CloseEndingText
var _woman: Actor
var _strokes: Array[PackedVector2Array] = []

@onready var _last_photo_places: StandingPlaces = %LastPhotoPlaces
@onready var _entrance: Marker2D = %Entrance
@onready var _first_place: Marker2D = %FirstPlace
@onready var _at_the_wardrobe: Marker2D = %AtTheWardrobe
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
	await _finish_the_count()
	await _open_curtain()
	await _pick_up_pencil()
	await _give_drawing_a_face()
	await _answer_the_phone()
	return await _finish()


func _show_one_woman() -> void:
	stage.show_room(story.last_chapter().room)
	stage.show_floor_drawing()
	detectives.cast({ Actor.WOMAN: _entrance.global_position.x })


## She closes her eyes, and the player counts. Nobody helps.
func _finish_the_count() -> void:
	await wait_for_press(_text.wardrobe)
	ui.hide_panel()
	await _walk_to(_at_the_wardrobe)
	detectives.face(Actor.WOMAN, 1)
	Sound.set_frozen(true)
	await ui.count_to_ten(_text.count)
	Sound.set_frozen(false)
	_woman.pose = Actor.Pose.REACH
	await wait(reach_seconds)
	Sound.play(Sound.Effect.CURTAIN)
	await stage.act(&"open_wardrobe")
	_woman.pose = Actor.Pose.NONE
	await ui.say(_text.found)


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
	await stage.act(&"open_curtain")
	_woman.pose = Actor.Pose.NONE
	await ui.say(_text.curtain_open)


func _pick_up_pencil() -> void:
	ui.hide_panel()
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
	var card := _text.card_none_recorded
	await ui.title_card(card.title, card.subtitle, last_card_seconds, _show_last_room)
	var answer := await ui.show_ending(_text.page, _strokes)
	if answer == BACK_TO_REPORT:
		ui.set_case_file_visible(true)
		Sound.set_chapter_mood(GameState.chapter_index)
		Sound.enter_room(story.last_chapter().room)
	return answer


## The case is at the report again, whether or not the player stays.
func _show_last_room() -> void:
	var chapter := story.last_chapter()
	set_surroundings(chapter.title, chapter.wall_color)
	stage.show_room(chapter.room)
	Sound.enter_room(story.chapters[0].room)
	stage.set_faded(GameState.is_faded)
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
