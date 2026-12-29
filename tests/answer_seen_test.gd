class_name AnswerSeenTest
extends Node
## A right answer and a new photo are seen, and neither of them holds the player up.

var _story := StoryLibrary.load_all()
var _ui: GameUi
var _is_answered := false


func run(check: Check) -> void:
	_ui = (load("res://ui/game_ui.tscn") as PackedScene).instantiate()
	add_child(_ui)
	await get_tree().process_frame
	await _test_board_fades(check)
	await _test_right_photos(check)
	await _test_print(check)
	_ui.free()


## The story goes on at once, and what comes next can be pressed through the fading board.
func _test_board_fades(check: Check) -> void:
	var board: ChoiceBoard = _ui.get_node("%ChoiceBoard")
	var host: OverlayHost = _ui.get_node("%OverlayHost")
	_ask(_story.chapters[1].suspects[0].statements, [])
	board.solved.emit()
	check.is_true(_is_answered and not _ui.is_screen_open(), "the story goes on")
	if not Motion.is_reduced:
		check.is_true(board.is_visible_in_tree(), "the board is still seen")
	check.are_equal(host.get_mouse_filter_with_override(), Control.MOUSE_FILTER_IGNORE, "but lets presses through")
	_ask(_story.chapters[1].suspects[0].statements, [])
	check.are_equal(host.get_mouse_filter_with_override(), Control.MOUSE_FILTER_STOP, "the next one does not")
	await get_tree().create_timer(OverlayHost.LEAVE_SECONDS + 0.2).timeout
	check.is_true(board.is_visible_in_tree() and host.modulate.a > 0.9, "and it stays")
	board.solved.emit()
	await get_tree().create_timer(OverlayHost.LEAVE_SECONDS + 0.1).timeout
	check.is_true(not board.is_visible_in_tree(), "gone")


func _test_right_photos(check: Check) -> void:
	var question: PhotoQuestion = _story.chapters[1].board[0]
	var board: PhotoBoard = _ui.get_node("%PhotoBoard")
	_ask(question, _photos_of(_story.chapters[1]))
	var right: Array[PhotoCard] = []
	for card: PhotoCard in board.find_children("*", "PhotoCard", true, false):
		if card.photo.id in question.answer:
			card.pressed.emit()
			right.append(card)
	(board.get_node("%Answer") as Button).pressed.emit()
	await get_tree().create_timer(Motion.LIFT_SECONDS / 2.0).timeout
	for card in right:
		check.is_true(Motion.is_reduced or card.offset_transform_position.y < 0.0, "picked up")
	await get_tree().create_timer(QuestionBoard.SEEN_SECONDS).timeout
	for card in right:
		check.is_true(is_zero_approx(card.offset_transform_position.y), "and laid back")
	check.is_true(_is_answered, "then the story goes on")


func _test_print(check: Check) -> void:
	var paper: PhotoPrint = _ui.get_node("%PhotoPrint")
	var wide: ScreenLayout = load(ScreenLayout.WIDE)
	paper.apply_layout(wide)
	_ui.show_print(_photos_of(_story.chapters[0])[0])
	check.is_true(paper.visible, "a new photo is seen")
	var first_place := paper.position
	for control: Control in [paper] + paper.find_children("*", "Control", true, false):
		if control.get_mouse_filter_with_override() == Control.MOUSE_FILTER_STOP:
			check.is_true(false, control.name + " of the print is in the way")
	await get_tree().create_timer(1.3).timeout
	check.is_true(not paper.visible, "for a moment")
	_ui.show_print(_photos_of(_story.chapters[0])[1])
	check.are_equal(paper.position, first_place, "the next one lies in the same place")
	await get_tree().create_timer(1.3).timeout
	paper.apply_layout(load(ScreenLayout.TALL))
	_ui.show_print(_photos_of(_story.chapters[0])[0])
	check.is_true(not paper.visible, "not where it would lie over the words")
	paper.apply_layout(wide)


func _ask(question: Question, photos: Array[Photo]) -> void:
	_is_answered = false
	await _ui.ask_board(question, photos)
	_is_answered = true


func _photos_of(chapter: Chapter) -> Array[Photo]:
	return _story.find_photos(chapter.photo_ids())
