class_name ChapterRunner
extends StoryStep
## One room: the detectives come in, look around, think at the board and question the suspects.

@export var investigation_scene: PackedScene
## How long the card with the name of the room is seen.
@export_range(0.0, 10.0, 0.1, "suffix:s") var card_seconds := 1.3

## Which chapter to play. Set it before the step runs.
var chapter_index := 0

var _chapter: Chapter

@onready var _door: StandingPlaces = %Door
@onready var _first_places: StandingPlaces = %FirstPlaces
@onready var _questioning_places: StandingPlaces = %QuestioningPlaces


func perform() -> StringName:
	_chapter = story.chapters[chapter_index]
	ui.hide_panel()
	await ui.title_card(
			_chapter.short_title(), _chapter.number_title(), card_seconds, _prepare_room)
	await detectives.walk_all(_first_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, -1)
	var photos_taken := _photos_of_this_room().size()
	if photos_taken == 0:
		await ui.say(_chapter.intro)
	if photos_taken < _chapter.photo_ids().size():
		var investigation: Investigation = investigation_scene.instantiate()
		investigation.chapter_index = chapter_index
		await run(investigation)
	ui.set_freeze_visible(false)
	await ui.say(_chapter.photos_done)
	for question in _chapter.board:
		await ui.ask_board(question, _photos_of_this_room())
		await ui.say(question.after)
	for suspect in _chapter.suspects:
		await _question(suspect)
	return DONE


func _prepare_room() -> void:
	GameState.chapter_index = chapter_index
	GameState.save_progress()
	set_surroundings(_chapter.title, _chapter.wall_color)
	ui.set_freeze_pressed(false)
	ui.set_freeze_visible(true)
	ui.set_case_file_visible(true)
	stage.show_room(_chapter.room)
	stage.set_faded(GameState.is_faded)
	detectives.cast(_door.by_actor())
	Sound.set_chapter_mood(chapter_index)


func _question(suspect: Suspect) -> void:
	ui.hide_panel()
	stage.hide_suspect()
	await detectives.walk_all(_questioning_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, 1)
	await stage.show_suspect(suspect.id)
	await ui.say(suspect.testimony, suspect)
	await ui.ask_board(suspect.question, _photos_of_this_room())
	await ui.say(suspect.cleared, suspect)


func _photos_of_this_room() -> Array[Photo]:
	var ids := _chapter.photo_ids()
	return story.find_photos(GameState.photos.filter(
			func(id: StringName) -> bool: return id in ids))
