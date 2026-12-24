class_name LastPhoto
extends StoryStep
## The Photographer takes a photo of the Archivist. Only one person is in it.

@onready var _places: StandingPlaces = %LastPhotoPlaces


func perform() -> StringName:
	var text := story.last_photo
	ui.hide_panel()
	await detectives.walk_all(_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
	await ui.say(text.before)
	await wait_for_press(text.take_photo)
	await detectives.take_photo()
	GameState.add_photo(text.take_photo.spot.id)
	await ui.say(text.developing)
	await ui.show_photo(
			text.photo_title, story.find_photo(text.take_photo.spot.id), text.photo_button)
	await ui.say(text.after)
	return DONE
