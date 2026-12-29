class_name LastPhoto
extends StoryStep
## The Photographer takes a photo of the Archivist. Only one person is in it.

## Name of this step among the finished ones.
const FINISHED := &"last_photo"
const DEVELOPING := &"developing"

## How close the picture comes before the photo is taken; 1 is not at all.
@export_range(1.0, 2.0, 0.05) var closeness := 1.25

@onready var _places: StandingPlaces = %LastPhotoPlaces
@onready var _seen_closely: Marker2D = %SeenClosely


func perform() -> StringName:
	var text := story.last_photo
	ui.hide_panel()
	await detectives.walk_all(_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
	stage.lean_in(_seen_closely.global_position, closeness)
	await ui.say(text.before_again if GameState.is_faded else text.before)
	# Nothing but the camera and the paper, until they have understood.
	Sound.hush_music()
	await wait_for_press(text.take_photo)
	await detectives.take_photo()
	stage.lean_out()
	GameState.add_photo(text.take_photo.spot.id)
	await ui.say(text.developing)
	ui.hide_panel()
	await stage.play_cutscene(DEVELOPING)
	await ui.show_photo(
			text.photo_title, story.find_photo(text.take_photo.spot.id), text.photo_button)
	stage.leave_cutscene()
	await ui.say(text.after_again if GameState.is_faded else text.after)
	await ui.say(text.after_asking
			if CorridorText.has_mostly_asked(GameState.corridor_choices.values())
			else text.after_cheering)
	await ui.say(text.after_sorry if _have_said_sorry() else text.after_silence)
	Sound.resume_music()
	await ui.say(text.ending)
	GameState.finish(FINISHED)
	return DONE


func _have_said_sorry() -> bool:
	return CorridorText.SORRY in GameState.corridor_choices.values()
