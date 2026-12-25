class_name OpenScreensTest
extends Node
## Screens that the player leaves open for a while: the language can change below the settings,
## the case file has pages, and the credits are put together from files.

const UI := preload("res://ui/game_ui.tscn")

var _ui: GameUi
var _story: StoryLibrary


func run(check: Check) -> void:
	_story = StoryLibrary.load_all()
	_ui = UI.instantiate()
	add_child(_ui)
	await get_tree().process_frame
	await _test_language_under_a_board(check)
	await _test_case_file(check)
	_test_credits(check)
	TranslationServer.set_locale("en")
	_ui.free()


func _test_language_under_a_board(check: Check) -> void:
	var question := _story.chapters[1].suspects[0].question as ChoiceQuestion
	var board: ChoiceBoard = _ui.get_node("%ChoiceBoard")
	TranslationServer.set_locale("en")
	_ui.ask_board(question, [])
	var first: Button = board.get_node("%Options").get_child(1)
	first.pressed.emit()
	var texts := _texts_on(board, first)
	TranslationServer.set_locale("id")
	await get_tree().process_frame
	var translated := _texts_on(board, first)
	for i in texts.size():
		check.is_true(texts[i] != translated[i], "still in the old language: " + translated[i])


func _texts_on(board: ChoiceBoard, option: Button) -> Array[String]:
	return [(board.get_node("%Question") as Label).text,
			(board.get_node("%Reply") as Label).text, option.text]


func _test_case_file(check: Check) -> void:
	var case_file: CaseFile = _ui.get_node("%CaseFile")
	var kitchen := _story.chapters[1]
	TranslationServer.set_locale("en")
	_ui.show_case_file(_story.find_photos(kitchen.photo_ids()), ["5:30"],
			_story.find_notes(kitchen.note_ids()))
	var notes: Label = case_file.get_node("%Notes")
	var turn: Button = case_file.get_node("%Turn")
	var close: Button = case_file.get_node("%Close")
	check.is_true(not notes.is_visible_in_tree(), "the photos come first")
	turn.pressed.emit()
	check.is_true(notes.is_visible_in_tree() and notes.text.begins_with("KITCHEN"), "room of a note")
	turn.pressed.emit()
	var grid: PhotoGrid = case_file.get_node("%PhotoGrid")
	var large: PhotoGrid = case_file.get_node("%LargePhoto")
	grid.cards()[2].pressed.emit()
	check.is_true(large.is_visible_in_tree() and not grid.is_visible_in_tree(), "one large photo")
	check.are_equal(large.cards()[0].photo.id, grid.cards()[2].photo.id, "the one that was pressed")
	close.pressed.emit()
	check.is_true(grid.is_visible_in_tree(), "back among the others")
	close.pressed.emit()
	await get_tree().process_frame
	check.is_true(not case_file.is_visible_in_tree(), "closed")


func _test_credits(check: Check) -> void:
	_ui.show_settings(PlayerSettings.new(), false)
	(_ui.get_node("%SettingsScreen").get_node("%Credits") as Button).pressed.emit()
	var credits: CreditsScreen = _ui.get_node("%CreditsScreen")
	var words: Label = credits.get_node("%Words")
	check.is_true(credits.is_visible_in_tree(), "the credits open from the settings")
	for name_in_credits: String in ["Kistol", "Cici Fyre", "SIL OPEN FONT LICENSE", "Juan Linietsky"]:
		check.is_true(name_in_credits in words.text, "%s is credited" % name_in_credits)
	for line in FileAccess.get_file_as_string("res://CREDITS.md").split("\n"):
		if line.begins_with("| `"):
			var maker := line.split("|")[3].strip_edges()
			check.is_true(maker in words.text, "%s of CREDITS.md is on the screen" % maker)
