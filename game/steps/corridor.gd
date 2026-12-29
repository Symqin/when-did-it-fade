class_name Corridor
extends StoryStep
## The way from one room to the next: a short talk, and one choice that the last photo remembers.

## The hour of the room is all that is left of it: how long it is seen between the room and the corridor.
@export_range(0.0, 5.0, 0.1, "suffix:s") var dark_seconds := 1.2

## The chapter that is over. Set it before the step runs.
var chapter_index := 0

## A few steps before the talk: they are on their way already when the corridor is seen.
@onready var _door: StandingPlaces = %Door
@onready var _talking_places: StandingPlaces = %TalkingPlaces
@onready var _far_end: StandingPlaces = %FarEnd


func perform() -> StringName:
	var text := story.corridors.corridors[chapter_index]
	var chapter_id := story.chapters[chapter_index].id
	ui.hide_panel()
	await ui.title_card(
			story.chapters[chapter_index].clock_time, "", dark_seconds, _show_corridor)
	await detectives.walk_all(_talking_places.by_actor())
	detectives.face(Actor.PHOTOGRAPHER, -1)
	await _say_if_any(text.echo_to(GameState.corridor_choices.get(text.echo_of, &"")))
	var is_again := GameState.is_faded and not text.lines_again.is_empty()
	await ui.say(text.lines_again if is_again else text.lines)
	await _say_if_any(text.echo_again_to(GameState.previous_choices.get(chapter_id, &"")))
	if text.is_left_alone:
		await _let_photographer_go()
		await _say_if_any(
				text.echo_alone_to(GameState.corridor_choices.get(text.echo_alone_of, &"")))
	var choice := await ui.choose("", text.options)
	GameState.corridor_choices[chapter_id] = choice
	GameState.save_progress()
	await ui.say(text.answer_to(choice))
	ui.hide_panel()
	await detectives.walk_all(_far_end.by_actor())
	return DONE


func _say_if_any(lines: Array[DialogueLine]) -> void:
	if not lines.is_empty():
		await ui.say(lines)


func _let_photographer_go() -> void:
	ui.hide_panel()
	detectives.face(Actor.ARCHIVIST, 1)
	await detectives.walk(Actor.PHOTOGRAPHER, _far_end.by_actor()[Actor.PHOTOGRAPHER])
	detectives.change_cast(&"", 0.0, Actor.PHOTOGRAPHER)


func _show_corridor() -> void:
	var corridors := story.corridors
	await stage.load_room(corridors.room)
	set_surroundings(corridors.heading, corridors.wall_color)
	stage.show_room(corridors.room)
	stage.show_corridor_progress(chapter_index + 1)
	stage.set_faded(GameState.is_faded)
	ui.set_case_file_visible(true)
	detectives.cast(_door.by_actor())
	Sound.set_chapter_mood(chapter_index)
