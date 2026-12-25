class_name FileEnding
extends StoryStep
## Ending "File an hour": the form accepts an hour that is not true, and the Archivist is alone.
## Nothing is saved; the case stays at the report.

const BACK_TO_REPORT := &"tear"
const LEAVE := &"title"

@export_group("Cards")
@export_range(0.0, 10.0, 0.1, "suffix:s") var filed_card_seconds := 2.4
@export_range(0.0, 10.0, 0.1, "suffix:s") var return_card_seconds := 0.7

@export_group("The Archivist")
## How long the room stays silent before she speaks, and behind her last words.
@export_range(0.0, 10.0, 0.1, "suffix:s") var silent_seconds := 1.6

## The hour that is filed. Set it before the step runs.
var hour := ""

@onready var _entrance: Marker2D = %Entrance
@onready var _alone: Marker2D = %Alone
@onready var _at_the_camera: Marker2D = %AtTheCamera
@onready var _last_photo_places: StandingPlaces = %LastPhotoPlaces


func perform() -> StringName:
	var text := story.file_ending
	await ui.say(text.decision)
	ui.set_case_file_visible(false)
	ui.hide_panel()
	await ui.title_card(tr(text.card_filed.title) % hour, text.card_filed.subtitle,
			filed_card_seconds, _leave_her_alone)
	await detectives.walk(Actor.ARCHIVIST, _alone.global_position.x)
	await wait(silent_seconds)
	await ui.say(text.alone)
	await wait_for_press(text.camera)
	ui.hide_panel()
	await detectives.walk(Actor.ARCHIVIST, _at_the_camera.global_position.x)
	await ui.say(text.camera_found)
	ui.hide_panel()
	stage.act(&"put_out_light")
	await wait(silent_seconds)
	var answer := await ui.show_ending(text.page.with_hour(hour), [])
	if answer == BACK_TO_REPORT:
		await ui.title_card(
				text.card_torn.title, text.card_torn.subtitle, return_card_seconds, _bring_her_back)
		ui.set_case_file_visible(true)
	return answer


func _leave_her_alone() -> void:
	stage.show_room(story.file_ending.room)
	stage.set_faded(true)
	stage.act(&"leave_camera")
	detectives.cast({ Actor.ARCHIVIST: _entrance.global_position.x })
	Sound.set_frozen(true)


func _bring_her_back() -> void:
	Sound.set_frozen(false)
	stage.show_room(story.file_ending.room)
	stage.set_faded(GameState.is_faded)
	detectives.cast(_last_photo_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
