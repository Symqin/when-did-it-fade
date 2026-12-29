class_name OpenScreensTest
extends Node
## Screens that the player leaves open for a while: the language can change below the settings,
## the case file has pages, and the credits are put together from files.

const UI := preload("res://ui/game_ui.tscn")
const WIDE_PAGE := preload("res://ui/pages/wide_page.tscn")
## The title is painted in the picture and ends here, as a part of the height.
const TITLE_END := 0.33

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
	await _test_menu_below_the_title(check)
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


## On a screen of 4:3 the picture is lower on the page, and the menu used to lie on the title.
func _test_menu_below_the_title(check: Check) -> void:
	var page: PageShape = WIDE_PAGE.instantiate()
	add_child(page)
	page.set_strip_room(false, false)
	for page_size: Vector2 in [Vector2(1920, 1080), Vector2(1638, 1229), Vector2(1280, 960)]:
		page.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		page.size = page_size
		for frame in 3:
			await get_tree().process_frame
		var painting := page.picture_slot.get_global_rect()
		var menu := page.menu_slot.get_global_rect()
		check.is_true(menu.position.y > painting.position.y + painting.size.y * TITLE_END,
				"the title is free on a page of %s" % page_size)
		check.is_true(painting.encloses(menu), "the menu lies on the picture of %s" % page_size)
	page.free()
