class_name FreezeEnding
extends StoryStep
## Ending "Freeze time": the detectives go back to the first room, and it is a little paler.

const INVESTIGATE_AGAIN := &"again"
const BACK_TO_REPORT := &"back"

@export_group("Cards")
@export_range(0.0, 10.0, 0.1, "suffix:s") var first_card_seconds := 1.5
@export_range(0.0, 10.0, 0.1, "suffix:s") var reopened_card_seconds := 2.6
@export_range(0.0, 10.0, 0.1, "suffix:s") var return_card_seconds := 0.7

## The case as it was at the report, for the way back.
var _case_at_the_report: Dictionary

@onready var _door: StandingPlaces = %Door
@onready var _first_places: StandingPlaces = %FirstPlaces
@onready var _last_photo_places: StandingPlaces = %LastPhotoPlaces


func perform() -> StringName:
	var text := story.freeze_ending
	_case_at_the_report = GameState.snapshot()
	await ui.say(text.decision)
	ui.set_case_file_visible(false)
	ui.hide_panel()
	var first_card := text.card_first_room_again
	await ui.title_card(
			first_card.title, first_card.subtitle, first_card_seconds, _return_to_first_room)
	await detectives.walk_all(_first_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, -1)
	await ui.say(text.first_room_again)
	var second_card := text.card_case_reopened
	await ui.title_card(second_card.title, second_card.subtitle, reopened_card_seconds)
	# Saved is still the case at the report, until the player investigates again.
	while true:
		if await ui.choose(text.menu.text, text.menu.options) == BACK_TO_REPORT:
			await _return_to_report()
			return BACK_TO_REPORT
		# The finished case stays in its folder, so that the other ending can still be seen.
		if await CaseFolders.new(ui, story).find_place_for_new_case():
			return INVESTIGATE_AGAIN
	return DONE


func _return_to_first_room() -> void:
	GameState.start_new_case()
	GameState.is_faded = true
	set_surroundings(story.chapters[0].title, story.freeze_ending.wall_color)
	stage.show_room(story.chapters[0].room)
	stage.set_faded(true)
	detectives.cast(_door.by_actor())
	Sound.set_chapter_mood(0)


func _return_to_report() -> void:
	var chapter := story.last_chapter()
	GameState.restore(_case_at_the_report)
	set_surroundings(chapter.title, chapter.wall_color)
	ui.hide_panel()
	await ui.title_card(chapter.short_title(), "", return_card_seconds, _show_last_room)
	ui.set_case_file_visible(true)


func _show_last_room() -> void:
	stage.show_room(story.last_chapter().room)
	stage.set_faded(GameState.is_faded)
	detectives.cast(_last_photo_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
	Sound.set_chapter_mood(GameState.chapter_index)
