class_name LastPhoto
extends StoryStep
## The Photographer takes a photo of the Archivist. Only one person is in it.

## Name of this step among the finished ones.
const FINISHED := &"last_photo"
const DEVELOPING := &"developing"

@onready var _places: StandingPlaces = %LastPhotoPlaces


func perform() -> StringName:
	var text := story.last_photo
	ui.hide_panel()
	await detectives.walk_all(_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
	await ui.say(text.before_again if GameState.is_faded else text.before)
	await wait_for_press(text.take_photo)
	await detectives.take_photo()
	GameState.add_photo(text.take_photo.spot.id)
	await ui.say(text.developing)
	ui.hide_panel()
	await stage.play_cutscene(DEVELOPING)
	await ui.show_photo(
			text.photo_title, story.find_photo(text.take_photo.spot.id), text.photo_button)
	await ui.say(text.after_again if GameState.is_faded else text.after)
	await ui.say(text.after_asking
			if CorridorText.has_mostly_asked(GameState.corridor_choices.values())
			else text.after_cheering)
	await ui.say(text.after_sorry if _have_said_sorry() else text.after_silence)
	await ui.say(text.ending)
	GameState.finish(FINISHED)
	return DONE


func _have_said_sorry() -> bool:
	return CorridorText.SORRY in GameState.corridor_choices.values()
