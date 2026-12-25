class_name Director
extends StoryStep
## Decides what comes next: title, chapters and corridors, the last photo, the report and the two endings.
##
## Everything it starts lives below this node. Freeing the director abandons the whole game.

signal quit_requested

## False at the title.
var is_case_open := false

@export_group("Steps")
@export var animation_viewer: PackedScene
@export var chapter_runner: PackedScene
@export var corridor: PackedScene
@export var last_photo: PackedScene
@export var freeze_ending: PackedScene
@export var close_ending: PackedScene

@onready var _dialogue_acting: DialogueActing = %DialogueActing


## Call once. The picture and the interface must be ready.
func begin(p_stage: StageView, p_ui: GameUi) -> void:
	stage = p_stage
	ui = p_ui
	story = StoryLibrary.load_all()
	detectives = %Detectives
	detectives.begin(stage)
	_dialogue_acting.begin(stage, ui)
	(%CaseFileOpener as CaseFileOpener).begin(ui, story)
	perform()


func perform() -> StringName:
	while true:
		match await run(TitleMenu.new()):
			TitleMenu.WATCH_ANIMATIONS:
				await run(animation_viewer.instantiate())
			TitleMenu.CONTINUE_CASE:
				await _play_case()
			TitleMenu.NEW_CASE:
				GameState.start_new_case()
				await _play_case()
			TitleMenu.QUIT:
				quit_requested.emit()
				return DONE
	return DONE


## From the chapter in GameState until the case is closed.
func _play_case() -> void:
	is_case_open = true
	await _play_until_the_report()
	while await run(Report.new()) == Report.FREEZE_TIME:
		if await run(freeze_ending.instantiate()) == FreezeEnding.INVESTIGATE_AGAIN:
			await _play_until_the_report()
	await run(close_ending.instantiate())
	is_case_open = false


func _play_until_the_report() -> void:
	ui.set_bar_visible(true)
	for index in range(GameState.chapter_index, story.chapters.size()):
		await _play_chapter(index)
	if not GameState.is_finished(LastPhoto.FINISHED):
		await run(last_photo.instantiate())


## A room and the corridor behind it. After a break in the corridor, the room is over.
func _play_chapter(index: int) -> void:
	var id := story.chapters[index].id
	var has_corridor := index < story.corridors.corridors.size()
	if not (has_corridor and GameState.is_finished(id)):
		var chapter: ChapterRunner = chapter_runner.instantiate()
		chapter.chapter_index = index
		await run(chapter)
	if has_corridor and not GameState.corridor_choices.has(id):
		var way: Corridor = corridor.instantiate()
		way.chapter_index = index
		await run(way)
