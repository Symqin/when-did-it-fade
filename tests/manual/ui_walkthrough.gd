extends Node
## Shows every panel and screen of GameUi, one after another, with the real story.
##
## Run tests/manual/ui_walkthrough.tscn and click through it. To save a picture of every
## step instead, name a folder and, if you like, a window size:
##   godot --path . --resolution 375x812 tests/manual/ui_walkthrough.tscn -- --shots=C:/shots

const STORY := "res://story/data/"
const CHAPTERS: Array[String] = [
	"chapter_1_childhood_room", "chapter_2_classroom", "chapter_3_office",
	"chapter_4_present_room",
]
const HOURS: Array[String] = ["3:00", "10:07", "6:46"]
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
	_ui.detective_selected.connect(func(id: StringName) -> void: print("detective: ", id))
	_ui.freeze_toggled.connect(func(is_on: bool) -> void: print("freeze: ", is_on))
	_walk_through()


func _walk_through() -> void:
	var chapters: Array[Chapter] = []
	for file_name in CHAPTERS:
		var text := FileAccess.get_file_as_string(STORY + file_name + ".json")
		chapters.append(Chapter.from_dict(JSON.parse_string(text)))
	_ui.mount_stage(_create_picture(chapters[1].room))
	await _show_menus()
	await _show_chapter(chapters[1])
	await _show_suspects(chapters)
	await _show_endings(chapters)
	get_tree().quit()


func _show_menus() -> void:
	await _step(_ui.choose.bind(
			"Two detectives. One victim nobody will name. Find the hour.",
			_options(["Continue: Chapter 3: Office", "New case", "Watch the animations"], 0)))
	await _step(_ui.choose.bind("", _options([
		"Walk", "Stand", "Take a photo", "Think", "Surprise", "Sad", "Talk", "Slow motion", "Back",
	], 8)))
	await _step(_ui.choose.bind(
			"Ending: Close the case. Thank you for playing.", _options(["Play again"], 0)))
	await _step(_ui.choose.bind(
			"Ending: Freeze time. The case starts over, with a little less colour.",
			_options(["Investigate again", "Go back to the report"], 0)))
	_ui.show_prompt("The drawing is on the floor. The face is still crossed out.")
	await _pause("prompt")


func _show_chapter(chapter: Chapter) -> void:
	_ui.set_wall_color(chapter.wall_color)
	_ui.set_heading(chapter.title)
	_ui.set_freeze_visible(true)
	_ui.set_case_file_visible(true)
	await _step(_ui.title_card.bind(chapter.short_title(), chapter.number_title(), 1.5))
	await _step(_ui.say.bind([chapter.intro[0]] as Array[DialogueLine]))
	var status := GameUi.InvestigationStatus.new()
	status.detective = DialogueLine.PHOTOGRAPHER
	status.photos_taken = 5
	status.photos_needed = 6
	status.tip = "One photo is missing, and it is not in the room. Try Freeze time."
	_ui.show_investigation(status)
	await _pause("investigation")
	var no_photos: Array[Photo] = []
	var no_hours: Array[String] = []
	await _step(_ui.show_case_file.bind(no_photos, no_hours))
	await _step(_ui.show_case_file.bind(_photos(chapter), HOURS))
	await _step(_ui.ask_board.bind(chapter.board[0], _photos(chapter)))
	if not _shots_folder.is_empty():
		await _show_wrong_answer(chapter)


func _show_suspects(chapters: Array[Chapter]) -> void:
	for chapter in chapters:
		for suspect in chapter.suspects:
			await _step(_ui.say.bind([suspect.testimony[0]] as Array[DialogueLine], suspect))
	var line := DialogueLine.new(DialogueLine.DETECTIVE, &"soft", "Oh. There it is.")
	await _step(_ui.say.bind([line] as Array[DialogueLine]))


func _show_endings(chapters: Array[Chapter]) -> void:
	_ui.set_wall_color(chapters[3].wall_color)
	_ui.set_heading(chapters[3].title)
	_ui.set_freeze_visible(false)
	await _step(_ui.show_photo.bind(
			"The last photo", Photo.of_the_last(chapters[3].room), "Put it down"))
	var ruled_out: Array[String] = []
	await _step(_ui.ask_report.bind(HOURS, ruled_out))
	ruled_out = ["3:00", "6:46"]
	await _step(_ui.ask_report.bind(HOURS, ruled_out))
	await _step(_ui.draw_face)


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
	(_ui.find_child("PhotoBoard", true, false) as PhotoBoard).solved.emit()
	(_ui.find_child("CaseFile", true, false) as CaseFile).closed.emit()
	(_ui.find_child("PhotoScreen", true, false) as PhotoScreen).closed.emit()
	(_ui.find_child("ReportForm", true, false) as ReportForm).answered.emit(&"blank")
	(_ui.find_child("SketchScreen", true, false) as SketchScreen).pinned.emit()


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
