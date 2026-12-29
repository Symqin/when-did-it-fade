class_name ChapterRunner
extends StoryStep
## One room: the detectives come in, look around, think at the board and question the suspects.
## What was finished before a break is not played again.

@export var investigation_scene: PackedScene
## How long the card with the name of the room is seen.
@export_range(0.0, 10.0, 0.1, "suffix:s") var card_seconds := 1.3

## Name of the step in which the Photographer comes back.
const PHOTOGRAPHER_BACK := "photographer_back"

## Which chapter to play. Set it before the step runs.
var chapter_index := 0

var _chapter: Chapter

@onready var _door: StandingPlaces = %Door
@onready var _first_places: StandingPlaces = %FirstPlaces
@onready var _places_by_room: Node = %PlacesByRoom
@onready var _questioning_places: StandingPlaces = %QuestioningPlaces


func perform() -> StringName:
	_chapter = story.chapters[chapter_index]
	ui.hide_panel()
	await ui.title_card(
			_chapter.short_title(), _chapter.number_title(), card_seconds, _prepare_room)
	await detectives.walk_all(_places_to_stop().by_actor())
	detectives.face(Actor.PHOTOGRAPHER, -1)
	var photos_taken := _photos_of_this_room().size()
	# The ending "Freeze time" has already said the greeting of the first room.
	if photos_taken == 0 and not (GameState.is_faded and chapter_index == 0):
		await ui.say(_greeting())
	for suspect in _chapter.suspects:
		if not suspect.greeting.is_empty() and not GameState.is_faded:
			await _once(suspect.id + "_greeting", _be_greeted_by.bind(suspect))
	await _once("investigation", _investigate)
	await _think_at_the_board(_chapter.questions_after(&""))
	for suspect in _chapter.suspects:
		await _once(suspect.id, _question.bind(suspect))
		if suspect.id == _chapter.alone_until and stage.actor(Actor.PHOTOGRAPHER) == null:
			await _once(PHOTOGRAPHER_BACK, _bring_photographer_back)
		await _think_at_the_board(_chapter.questions_after(suspect.id))
	GameState.finish(_chapter.id)
	return DONE


## After "Freeze time" they have been here before, and it shows.
func _greeting() -> Array[DialogueLine]:
	return _chapter.intro_again if GameState.is_faded else _chapter.intro


## Plays a part of the chapter, unless it was finished before a break.
func _once(part: String, play: Callable) -> void:
	var step := StringName("%s/%s" % [_chapter.id, part])
	if not GameState.is_finished(step):
		await play.call()
		GameState.finish(step)


## Some do not wait until they are asked.
func _be_greeted_by(suspect: Suspect) -> void:
	ui.hide_panel()
	await _make_room_for_suspect()
	await stage.show_suspect(suspect.id)
	await ui.say(suspect.greeting, suspect)
	stage.hide_suspect()


func _bring_photographer_back() -> void:
	ui.hide_panel()
	detectives.change_cast(Actor.PHOTOGRAPHER, _door.by_actor()[Actor.PHOTOGRAPHER])
	await detectives.walk_all(_places_to_stop().by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, -1)
	await ui.say(_chapter.return_lines)


## Cases saved before that step had a name know it by what came after it.
func _is_alone() -> bool:
	var parts: Array[String] = [PHOTOGRAPHER_BACK]
	for question in _chapter.questions_after(_chapter.alone_until):
		parts.append(question.id)
	for suspect in _chapter.suspects:
		if suspect.id != _chapter.alone_until:
			parts.append_array([suspect.id, suspect.id + "_testimony"])
	return _chapter.alone_until != &"" and not parts.any(func(part: String) -> bool:
			return GameState.is_finished(StringName("%s/%s" % [_chapter.id, part])))


func _investigate() -> void:
	var investigation: Investigation = investigation_scene.instantiate()
	investigation.chapter_index = chapter_index
	await run(investigation)
	if not _chapter.photos_done.is_empty() and not GameState.is_faded:
		await ui.say(_chapter.photos_done)


func _prepare_room() -> void:
	await stage.load_room(_chapter.room)
	GameState.chapter_index = chapter_index
	GameState.save_progress()
	set_surroundings(_chapter.title, _chapter.wall_color)
	ui.set_freeze_pressed(false)
	ui.set_case_file_visible(true)
	stage.show_room(_chapter.room)
	stage.set_faded(GameState.is_faded)
	var visitors := _door.by_actor()
	if _is_alone():
		visitors.erase(Actor.PHOTOGRAPHER)
	detectives.cast(visitors)
	Sound.set_chapter_mood(chapter_index)


func _think_at_the_board(questions: Array[Question]) -> void:
	for question in questions:
		var step := StringName("%s/%s" % [_chapter.id, question.id])
		if (GameState.is_finished(step) or _is_overtaken(question)
				or (GameState.is_faded and not question.is_asked_again())):
			continue
		await _ask_and_discuss(question)
		GameState.finish(step)
		if question.cutscene != &"":
			ui.hide_panel()
			await stage.play_cutscene(question.cutscene)


## A question that was added to the game later has no place behind answers that came after it.
func _is_overtaken(question: Question) -> bool:
	return _chapter.board.slice(_chapter.board.find(question) + 1).any(func(later: Question) -> bool:
			return GameState.is_finished(StringName("%s/%s" % [_chapter.id, later.id])))


func _ask_and_discuss(question: Question) -> void:
	await _ask(question)
	await ui.say(question.after_again if GameState.is_faded else question.after)


## After "Freeze time" nobody is questioned twice: they were not guilty the first time.
func _question(suspect: Suspect) -> void:
	if GameState.is_faded:
		return
	ui.hide_panel()
	await _make_room_for_suspect()
	await stage.show_suspect(suspect.id)
	await _once(suspect.id + "_testimony", ui.say.bind(suspect.testimony, suspect))
	# A case of 0.9.7 may have the answer already, without the statements before it.
	if suspect.statements != null and not GameState.is_finished(
			StringName("%s/%s_question" % [_chapter.id, suspect.id])):
		await _once(suspect.id + "_statements", _ask.bind(suspect.statements))
	await _once(suspect.id + "_question", _ask.bind(suspect.question))
	await ui.say(suspect.cleared, suspect)
	# The goodbye is part of the joke, so nothing covers it.
	ui.hide_panel()
	await stage.hide_suspect()


## The detectives step aside, so that the one who comes in is not behind them.
func _make_room_for_suspect() -> void:
	await detectives.walk_all(_questioning_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, 1)
	detectives.face(Actor.ARCHIVIST, 1)


func _ask(question: Question) -> void:
	await ui.ask_board(question, question.photos_from(story, _photos_of_this_room()))


func _photos_of_this_room() -> Array[Photo]:
	var ids := _chapter.photo_ids()
	return story.find_photos(GameState.photos.filter(
			func(id: StringName) -> bool: return id in ids))


## Where nothing that can be photographed is covered.
func _places_to_stop() -> StandingPlaces:
	var own := _places_by_room.get_node_or_null(_chapter.room.to_pascal_case()) as StandingPlaces
	return own if own != null else _first_places
