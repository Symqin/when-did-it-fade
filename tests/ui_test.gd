class_name UiTest
extends Node
## The real interface: every kind of board takes a wrong and a right answer, and the case file
## never leaves a board without a way to answer it.

const GAME_UI := preload("res://ui/game_ui.tscn")
const SPOT := preload("res://stage/rooms/spot_button.tscn")

var _story := StoryLibrary.load_all()
var _ui: GameUi
var _is_answered := false


func run(check: Check) -> void:
	_ui = GAME_UI.instantiate()
	add_child(_ui)
	await get_tree().process_frame
	await _test_case_file_gives_way(check)
	await _test_choice_board(check)
	await _test_long_reply(check)
	await _test_order_board(check)
	await _test_settings_over_a_board(check)
	await _test_story_waits_for_settings(check)
	await _test_menu_waits(check)
	await _test_way_back(check)
	await _test_double_click(check)
	await _test_last_page(check)
	await _test_turned_phone(check)
	_test_safe_area(check)
	_ui.free()
	await _test_small_spots(check)


## A board that opened below an open case file used to disappear together with it.
func _test_case_file_gives_way(check: Check) -> void:
	var question: PhotoQuestion = _story.chapters[1].board[0]
	_ui.show_case_file([], [], [])
	_ask(question, _photos_of(_story.chapters[1]))
	var board: PhotoBoard = _ui.get_node("%PhotoBoard")
	var case_file: CaseFile = _ui.get_node("%CaseFile")
	check.is_true(not case_file.is_visible_in_tree(), "the case file is put away")
	check.is_true(board.is_visible_in_tree(), "the board is there")
	for card: PhotoCard in board.find_children("*", "PhotoCard", true, false):
		if card.photo.id in question.answer:
			card.pressed.emit()
	(board.get_node("%Answer") as Button).pressed.emit()
	await _right_answer_seen()
	check.is_true(_is_answered and not board.is_visible_in_tree(), "it can be answered")


func _test_choice_board(check: Check) -> void:
	var question := _story.chapters[1].suspects[0].statements
	var board: ChoiceBoard = _ui.get_node("%ChoiceBoard")
	for repetition in 2:
		_ask(question, [])
		var buttons := board.get_node("%Options").get_children()
		check.are_equal(buttons.size(), question.options.size(), "a button for each sentence")
		(buttons[0] as Button).pressed.emit()
		check.is_true(not _is_answered and (buttons[0] as Button).disabled, "a wrong sentence")
		check.is_true(tr(question.options[0].reply.text) in (board.get_node("%Reply") as Label).text, "a reply")
		(buttons[question.options.find(question.right_option())] as Button).pressed.emit()
		await _right_answer_seen()
		check.is_true(_is_answered, "the right sentence ends it")
		await get_tree().process_frame


## The longest replies used to run over both edges of their paper.
func _test_long_reply(check: Check) -> void:
	var question := _story.chapters[1].suspects[0].statements
	var board: ChoiceBoard = _ui.get_node("%ChoiceBoard")
	var reply: Label = board.get_node("%Reply")
	_ask(question, [])
	(board.get_node("%Options").get_child(0) as Button).pressed.emit()
	for frame in 3:
		await get_tree().process_frame
	var text_width := reply.get_theme_font(&"font").get_string_size(
			reply.text, HORIZONTAL_ALIGNMENT_LEFT, -1, reply.get_theme_font_size(&"font_size")).x
	check.is_true(text_width / reply.get_line_count() < reply.size.x, "a long reply breaks its lines")
	var right := question.options.find(question.right_option())
	(board.get_node("%Options").get_child(right) as Button).pressed.emit()
	await _right_answer_seen()


func _test_order_board(check: Check) -> void:
	var question: OrderQuestion = _story.chapters[6].board[1]
	var board: OrderBoard = _ui.get_node("%OrderBoard")
	var answer: Button = board.get_node("%Answer")
	_ask(question, question.photos_from(_story, []))
	_press_cards(board, question.ids)
	for time in 2:
		answer.pressed.emit()
	check.is_true(question.nudge in (board.get_node("%Reply") as Label).text, "wrong twice")
	_press_cards(board, question.ids + question.answer)
	answer.pressed.emit()
	check.is_true(not _is_answered, "the rooms are shown first")
	check.is_true(answer.disabled, "a second press does not skip them")
	await get_tree().create_timer(board.reveal_seconds + 0.1).timeout
	answer.pressed.emit()
	await _right_answer_seen()
	check.is_true(_is_answered, "the right order ends it")


## The question must still be there, with what was chosen, when the settings are closed.
func _test_settings_over_a_board(check: Check) -> void:
	var question: PhotoQuestion = _story.chapters[1].board[0]
	var board: PhotoBoard = _ui.get_node("%PhotoBoard")
	var settings: SettingsScreen = _ui.get_node("%SettingsScreen")
	var requests: Array[int] = [0]
	_ui.settings_requested.connect(func() -> void: requests[0] += 1)
	_ask(question, _photos_of(_story.chapters[1]))
	(board.get_node("%Settings") as Button).pressed.emit()
	check.are_equal(requests[0], 1, "a board has a button for the settings")
	_ui.show_settings(PlayerSettings.new(), true)
	check.is_true(settings.is_visible_in_tree(), "the settings lie on top")
	check.is_true(not board.is_visible_in_tree(), "the board waits")
	settings.closed.emit()
	check.is_true(board.is_visible_in_tree() and not _is_answered, "the board comes back")
	check.is_true(_ui.is_screen_open(), "and still covers the page")
	board.solved.emit()
	check.is_true(_is_answered and not _ui.is_screen_open(), "until it is answered")


## Settings used to be shut by the next board, and the phone typed its message behind them.
func _test_story_waits_for_settings(check: Check) -> void:
	var settings: SettingsScreen = _ui.get_node("%SettingsScreen")
	var phone: PhoneScreen = _ui.get_node("%PhoneScreen")
	var typing: AnimationPlayer = phone.get_node("%AnimationPlayer")
	_ui.show_settings(PlayerSettings.new(), true)
	_ui.write_message(_story.close_ending.phone)
	await get_tree().create_timer(0.2).timeout
	check.is_true(settings.is_visible_in_tree(), "the settings stay open")
	check.are_equal(typing.current_animation_position, 0.0, "nothing is typed unseen")
	settings.closed.emit()
	await get_tree().create_timer(0.2).timeout
	check.is_true(phone.is_visible_in_tree(), "then the phone has its turn")
	check.is_true(typing.current_animation_position > 0.0, "and the typing starts")
	phone.closed.emit()


## Escape, and the back button of a phone, go back where a menu offers it.
func _test_way_back(check: Check) -> void:
	check.is_true(not _ui.has_way_back(), "a choice in the story has to be made")
	var start_over := _story.title.start_over
	var answers: Array[StringName] = []
	var ask := func() -> void: answers.append(await _ui.choose("", start_over.options))
	ask.call()
	await get_tree().process_frame
	check.is_true(_ui.has_way_back(), "nobody has to replace a case")
	Robot.press_action(&"ui_cancel")
	await get_tree().process_frame
	check.are_equal(answers, [CaseFolders.KEEP_CASE] as Array[StringName], "Escape keeps it")


## The second click of a double click must not skip a line that nobody has read.
func _test_double_click(check: Check) -> void:
	var lines := _story.last_photo.before
	var next: Button = _ui.get_node("%DialoguePanel").get_node("%Next")
	var words: Label = _ui.get_node("%DialoguePanel").get_node("%Line")
	_ui.say(lines)
	await get_tree().create_timer(0.35).timeout
	next.pressed.emit()
	next.pressed.emit()
	check.are_equal(words.text, lines[1].text, "a double click is one click")
	await get_tree().create_timer(0.35).timeout
	next.pressed.emit()
	check.are_equal(words.text, lines[2].text, "the next click goes on")


func _test_last_page(check: Check) -> void:
	var page := _story.close_ending.page
	var screen: EndingScreen = _ui.get_node("%EndingScreen")
	var answers: Array[StringName] = []
	var ask := func() -> void: answers.append(await _ui.show_ending(page, [SketchPad.MOUTH]))
	ask.call()
	await get_tree().process_frame
	check.are_equal((screen.get_node("%SketchPad") as SketchPad).strokes.size(), 1, "her drawing")
	screen.option_chosen.emit(&"title")
	check.are_equal(answers, [&"title"] as Array[StringName], "the way to the title")


## The paper used to stay as high as it was for the narrow screen, with Next out of sight.
func _test_turned_phone(check: Check) -> void:
	var window := get_window()
	var old_size := window.size
	window.size = Vector2i(375, 667)
	await get_tree().create_timer(0.2).timeout
	window.size = Vector2i(667, 375)
	await get_tree().create_timer(0.2).timeout
	var next: Button = _ui.get_node("%DialoguePanel").get_node("%Next")
	check.is_true(_ui.get_global_rect().encloses(next.get_global_rect()), "Next stays in sight")
	window.size = old_size


## Enter that was meant for the dialogue must not choose.
func _test_menu_waits(check: Check) -> void:
	_ui.choose("", _story.corridors.corridors[0].options)
	await get_tree().process_frame
	check.is_true(not get_viewport().gui_get_focus_owner() is Button, "nothing is chosen at once")
	await get_tree().create_timer(MenuPanel.READING_SECONDS + 0.2).timeout
	check.is_true(get_viewport().gui_get_focus_owner() is Button, "the keyboard works after that")


## A phone of 812 x 375 with a camera at the left and a home bar at the bottom.
func _test_safe_area(check: Check) -> void:
	var insets := SafeArea.insets_in(Vector2(812, 375), Rect2(50, 0, 762, 350), 0.625)
	check.are_equal(insets.position, Vector2(80, 0), "the camera takes room")
	check.are_equal(insets.end, Vector2(0, -40), "the home bar takes room")


func _test_small_spots(check: Check) -> void:
	var small := _add_spot(Rect2(100, 100, 10, 10))
	var neighbour := _add_spot(Rect2(130, 100, 10, 10))
	await get_tree().process_frame
	check.is_true(small._has_point(Vector2(-6, 5)), "a finger may miss a small thing a little")
	check.is_true(not small._has_point(Vector2(-200, 5)), "but not by far")
	check.is_true(not small._has_point(Vector2(24, 5)), "the nearer thing is meant")
	check.is_true(neighbour._has_point(Vector2(-6, 5)), "and it knows")
	small.free()
	neighbour.free()


func _add_spot(place: Rect2) -> SpotButton:
	var spot: SpotButton = SPOT.instantiate()
	add_child(spot)
	spot.position = place.position
	spot.size = place.size
	spot.show()
	return spot


func _press_cards(board: OrderBoard, ids: Array[StringName]) -> void:
	for id in ids:
		for card: OrderCard in board.get_node("%Cards").get_children():
			if card.id == id:
				card.pressed.emit()


func _right_answer_seen() -> void:
	await get_tree().create_timer(QuestionBoard.SEEN_SECONDS + 0.1).timeout


func _ask(question: Question, photos: Array[Photo]) -> void:
	_is_answered = false
	await _ui.ask_board(question, photos)
	_is_answered = true


func _photos_of(chapter: Chapter) -> Array[Photo]:
	return _story.find_photos(chapter.photo_ids())
