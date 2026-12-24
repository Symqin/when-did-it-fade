class_name Director
extends StoryStep
## Decides what comes next: title, chapters, the last photo, the report and the two endings.
##
## Everything it starts lives below this node. Freeing the director abandons the whole game.

@export_group("Steps")
@export var animation_viewer: PackedScene
@export var chapter_runner: PackedScene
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
	case_file = %CaseFileOpener
	case_file.begin(ui, story)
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
	return DONE


## From the chapter in GameState until the case is closed.
func _play_case() -> void:
	await _play_chapters()
	await run(last_photo.instantiate())
	while await run(Report.new()) == Report.FREEZE_TIME:
		if await run(freeze_ending.instantiate()) == FreezeEnding.INVESTIGATE_AGAIN:
			await _play_chapters()
			await run(last_photo.instantiate())
	await run(close_ending.instantiate())


func _play_chapters() -> void:
	for index in range(GameState.chapter_index, story.chapters.size()):
		var chapter: ChapterRunner = chapter_runner.instantiate()
		chapter.chapter_index = index
		await run(chapter)
