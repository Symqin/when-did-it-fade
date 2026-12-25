extends Node
## Shows every panel and screen of GameUi, one after another, with the real story.
##
## Run tests/manual/ui_walkthrough.tscn and click through it. To save a picture of every
## step instead, name a folder and, if you like, a window size:
##   godot --path . --resolution 375x812 tests/manual/ui_walkthrough.tscn -- --shots=C:/shots

const HOURS: Array[String] = ["3:00", "5:30", "10:07", "7:15", "11:52", "6:46"]
## The chapter whose photos are shown.
const CLASSROOM := 2
const SHOTS_ARGUMENT := "--shots="
## Long enough for every fade to end.
const SHOT_DELAY := 0.9

var _shots_folder := ""
var _shot_number := 0

@onready var _ui: GameUi = $GameUi


func _ready() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(SHOTS_ARGUMENT):
			_shots_folder = argument.trim_prefix(SHOTS_ARGUMENT)
		elif argument.begins_with("--language="):
			TranslationServer.set_locale(argument.trim_prefix("--language="))
	_ui.detective_selected.connect(func(id: StringName) -> void: print("detective: ", id))
	_ui.freeze_toggled.connect(func(is_on: bool) -> void: print("freeze: ", is_on))
	_walk_through()


func _walk_through() -> void:
	var story := StoryLibrary.load_all()
	var chapters := story.chapters
	_ui.mount_stage(_create_picture(chapters[CLASSROOM].room))
	await _show_menus()
	await _show_chapter(chapters[CLASSROOM])
	await _show_other_boards(story)
	await _show_suspects(chapters)
	await _show_endings(chapters)
	get_tree().quit()


func _show_menus() -> void:
	await _show_main_menu()
	await _step(_ui.choose.bind("", _options([
		"Walk", "Stand", "Take a photo", "Think", "Surprise", "Sad", "Talk", "Slow motion", "Back",
	], 8)))
	await _step(_ui.choose.bind(
			"Ending: Close the case. Thank you for playing.", _options(["Play again"], 0)))
	await _step(_ui.choose.bind(
			"Ending: Freeze time. The case starts over, with a little less colour.",
			_options(["Investigate again", "Back to the report"], 0)))
	_ui.show_prompt("The drawing is on the floor. The face is still crossed out.")
	await _pause("prompt")


func _show_main_menu() -> void:
	var story := StoryLibrary.load_all()
	await _step(_ui.choose_in_main_menu.bind(story.title.prompt, story.chapters[5].title, _options(
			["Continue", "New case", "Load a case", "Settings", "Sketchbook", "Quit"], 0)))
	var folders: Array[CaseFolder] = []
	for slot in range(1, 4):
		var folder := CaseFolder.new()
		folder.slot = slot
		folders.append(folder)
	for i in 2:
		folders[i].chapter_title = story.chapters[i + 2].title
		folders[i].saved_on = "24 Dec, 14:05"
		folders[i].photos = _photos(story.chapters[i + 2])
	await _step(_ui.ask_saved_case.bind(story.title.load_question, folders, false))
	await _step(_ui.show_settings.bind(PlayerSettings.new(), true))


func _show_chapter(chapter: Chapter) -> void:
	_ui.set_wall_color(chapter.wall_color)
	_ui.set_heading(chapter.title)
	_ui.set_freeze_visible(true)
	_ui.set_case_file_visible(true)
	await _step(_ui.title_card.bind(chapter.short_title(), chapter.number_title(), 1.5))
	await _step(_ui.say.bind([chapter.intro[0]] as Array[DialogueLine]))
	var status := InvestigationStatus.new()
	status.detective = DialogueLine.PHOTOGRAPHER
	status.photos_taken = 6
	status.photos_needed = 7
	status.notes_taken = 1
	status.notes_needed = 3
	status.tip = "One photo is missing, and it is not in the room. Try Freeze time."
	_ui.show_investigation(status)
	await _pause("investigation")
	status.photos_taken = 7
	status.notes_taken = 3
	status.tip = StoryLibrary.load_all().investigation.tip_complete
	_ui.show_investigation(status)
	await _pause("all_photos")
	var no_photos: Array[Photo] = []
	var no_hours: Array[String] = []
	await _step(_ui.show_case_file.bind(no_photos, no_hours, [] as Array[CaseNote]))
	await _step(_ui.show_case_file.bind(
			_photos(chapter), HOURS, StoryLibrary.load_all().find_notes(chapter.note_ids())))
	await _step(_ui.ask_board.bind(chapter.board[0], _photos(chapter)))
	if not _shots_folder.is_empty():
		await _show_wrong_answer(chapter)


func _show_other_boards(story: StoryLibrary) -> void:
	for question: Question in [
			story.chapters[1].suspects[0].statements, story.chapters[1].suspects[0].question,
			story.chapters[3].board[0], story.chapters[3].board[1],
			story.chapters[4].board[0], story.chapters[6].board[1]]:
		await _step(_ui.ask_board.bind(question, question.photos_from(story, [])))


func _show_suspects(chapters: Array[Chapter]) -> void:
	for chapter in chapters:
		for suspect in chapter.suspects:
			await _step(_ui.say.bind([suspect.testimony[0]] as Array[DialogueLine], suspect))
	var line := DialogueLine.new(DialogueLine.DETECTIVE, &"soft", "Oh. There it is.")
	await _step(_ui.say.bind([line] as Array[DialogueLine]))


func _show_endings(chapters: Array[Chapter]) -> void:
	_ui.set_wall_color(chapters[-1].wall_color)
	_ui.set_heading(chapters[-1].title)
	_ui.set_freeze_visible(false)
	await _step(_ui.show_photo.bind(
			"The last photo", StoryLibrary.load_all().find_photo(&"us"), "Put it down"))
	var ruled_out: Array[String] = []
	await _step(_ui.ask_report.bind(HOURS, ruled_out))
	ruled_out = ["3:00", "6:46"]
	await _step(_ui.ask_report.bind(HOURS, ruled_out))
	await _step(_ui.draw_face)
	await _step(_ui.write_message.bind(StoryLibrary.load_all().close_ending.phone))
	await _step(_ui.show_ending.bind(StoryLibrary.load_all().freeze_ending.page, [] as Array[PackedVector2Array]))
	var smile: Array[PackedVector2Array] = [SketchPad.LEFT_EYE, SketchPad.RIGHT_EYE, SketchPad.MOUTH]
	var ending := _ui.find_child("EndingScreen", true, false) as EndingScreen
	_ui.show_ending(StoryLibrary.load_all().close_ending.page, smile)
	(ending.find_child("AnimationPlayer", true, false) as AnimationPlayer).advance(4.0)
	await _pause("case_closed")


## Presses the first photo and one right photo, and gives that answer.
func _show_wrong_answer(chapter: Chapter) -> void:
	_ui.ask_board(chapter.board[0], _photos(chapter))
	await get_tree().create_timer(SHOT_DELAY).timeout
	var cards := _ui.find_children("*", "PhotoCard", true, false)
	for card: PhotoCard in [cards[0], cards[4]]:
		card.pressed.emit()
	(_ui.find_child("Answer", true, false) as Button).pressed.emit()
	await _pause("wrong_answer")
	_finish_open_screen()


## Starts something and waits until the player ends it, or takes a picture and goes on.
func _step(action: Callable) -> void:
	if _shots_folder.is_empty():
		await action.call()
		return
	action.call()
	await _pause(action.get_method())
	_finish_open_screen()


## Does what the player would do to leave the screen; those not open ignore it.
func _finish_open_screen() -> void:
	for board: QuestionBoard in _ui.find_children("*", "QuestionBoard", true, false):
		board.solved.emit()
	(_ui.find_child("PhoneScreen", true, false) as PhoneScreen).closed.emit()
	(_ui.find_child("CaseFile", true, false) as CaseFile).closed.emit()
	(_ui.find_child("CaseShelf", true, false) as CaseShelf).closed.emit()
	(_ui.find_child("SettingsScreen", true, false) as SettingsScreen).closed.emit()
	(_ui.find_child("PhotoScreen", true, false) as PhotoScreen).closed.emit()
	(_ui.find_child("ReportForm", true, false) as ReportForm).answered.emit(&"blank")
	(_ui.find_child("SketchScreen", true, false) as SketchScreen).pinned.emit()
	(_ui.find_child("EndingScreen", true, false) as EndingScreen).option_chosen.emit(&"")


func _pause(shot_name: String) -> void:
	await get_tree().create_timer(SHOT_DELAY).timeout
	if _shots_folder.is_empty():
		return
	_shot_number += 1
	var file_name := "%s/%02d_%s.png" % [_shots_folder, _shot_number, shot_name]
	get_viewport().get_texture().get_image().save_png(file_name)


func _photos(chapter: Chapter) -> Array[Photo]:
	var photos: Array[Photo] = []
	for spot in chapter.spots:
		photos.append(Photo.of_spot(chapter, spot))
	photos.append(Photo.of_shadow(chapter))
	return photos


func _options(texts: Array[String], primary: int) -> Array[MenuOption]:
	var options: Array[MenuOption] = []
	for i in texts.size():
		options.append(MenuOption.new(texts[i], StringName(texts[i]), i == primary))
	return options


## Stands in for the stage.
func _create_picture(room: StringName) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = ArtCatalog.texture(room)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return picture
