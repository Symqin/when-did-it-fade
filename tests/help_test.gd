class_name HelpTest
extends Node
## What helps a player who is stuck or comes back: clearer hints, the case file on a board,
## one line back, and what the detectives remember.

const GAME_UI := preload("res://ui/game_ui.tscn")
const STAGE := preload("res://stage/stage_view.tscn")

var _story := StoryLibrary.load_all()
var _ui: GameUi
var _lines_seen: Array[DialogueLine] = []


func run(check: Check) -> void:
	_test_question_names(check)
	_test_echoes(check)
	_ui = GAME_UI.instantiate()
	add_child(_ui)
	await get_tree().process_frame
	await _test_one_line_back(check)
	_test_second_hint(check)
	await _test_photo_answers_back(check)
	_test_beginning_of_an_order(check)
	await _test_case_file_on_a_board(check)
	_ui.free()
	await _test_steps_of_suspects(check)


## The saved cases know the questions by these names.
func _test_question_names(check: Check) -> void:
	for chapter in _story.chapters:
		var names: Array[StringName] = []
		for question in chapter.board:
			check.is_true(question.id != &"" and question.id not in names,
					"every question of '%s' has a name of its own" % chapter.id)
			names.append(question.id)


func _test_echoes(check: Check) -> void:
	var echoes := 0
	for corridor in _story.corridors.corridors:
		if corridor.echo_of != &"":
			echoes += 1
			check.is_true(_story.chapters.any(func(chapter: Chapter) -> bool:
					return chapter.id == corridor.echo_of), "an echo of a corridor that exists")
	check.are_equal(echoes, 3, "corridors that remember an earlier choice")
	var first := _story.corridors.corridors[0]
	check.is_true(first.echo_to(&"").is_empty(), "no choice, no echo")
	check.is_true(first.has_echo_again() and first.echo_again_to(&"").is_empty(),
			"nor in a round without one before it")
	var left_alone := _story.corridors.corridors.filter(
			func(corridor: CorridorText) -> bool: return corridor.echo_alone_of != &"")
	check.are_equal(left_alone.size(), 1, "corridors where the Archivist remembers alone")
	check.are_equal(left_alone[0].echo_alone_of, _story.chapters[2].id, "the number or the biscuits")


func _test_one_line_back(check: Check) -> void:
	var lines := _story.chapters[0].intro
	var next: Button = _ui.get_node("%DialoguePanel").get_node("%Next")
	var back: Button = _ui.get_node("%DialoguePanel").get_node("%Back")
	_ui.line_started.connect(_lines_seen.append)
	_ui.say(lines)
	check.is_true(not back.visible, "nothing to go back to at the first line")
	await _press_calmly(next)
	check.is_true(back.visible, "back to the first line")
	await _press_calmly(back)
	check.are_equal(_lines_seen, [lines[0], lines[1], lines[0]] as Array[DialogueLine],
			"the lines that were shown")


func _test_second_hint(check: Check) -> void:
	var question := _story.chapters[0].board[0]
	var board: PhotoBoard = _ui.get_node("%PhotoBoard")
	_ui.ask_board(question, _story.find_photos(_story.chapters[0].photo_ids()))
	var reply: Label = board.get_node("%Reply")
	var wrong: PhotoCard = board.first_focus()
	wrong.pressed.emit()
	(board.get_node("%Answer") as Button).pressed.emit()
	check.is_true(not question.nudge in reply.text, "the first wrong answer brings no hint")
	(board.get_node("%Answer") as Button).pressed.emit()
	check.is_true(question.nudge in reply.text, "the second one brings a hint")
	(board.get_node("%Answer") as Button).pressed.emit()
	check.is_true(question.second_nudge != question.nudge and question.second_nudge in reply.text,
			"the third one brings a clearer hint")


## Some wrong photos have a reply of their own; the others only get the usual no.
func _test_photo_answers_back(check: Check) -> void:
	var hall := _story.chapters[3]
	var question: PhotoQuestion = hall.suspects[0].question
	var board: PhotoBoard = _ui.get_node("%PhotoBoard")
	var reply: Label = board.get_node("%Reply")
	var solved: Array[int] = [0]
	board.solved.connect(func() -> void: solved[0] += 1, CONNECT_ONE_SHOT)
	_ui.ask_board(question, _story.find_photos(hall.photo_ids()))
	for id: StringName in [&"photo_row", &"programme", question.answer[0]]:
		for card: PhotoCard in board.find_children("*", "PhotoCard", true, false):
			if card.photo.id == id:
				card.pressed.emit()
		(board.get_node("%Answer") as Button).pressed.emit()
		if id == &"photo_row":
			check.is_true(tr(question.replies[id].text) in reply.text, "the photo answers back")
		elif id == &"programme":
			check.is_true(tr(QuestionBoard.WRONG_REPLY) in reply.text, "a photo without a reply")
	await get_tree().create_timer(QuestionBoard.SEEN_SECONDS + 0.1).timeout
	check.are_equal(solved[0], 1, "then the right photo")


func _test_beginning_of_an_order(check: Check) -> void:
	var question: OrderQuestion = _story.chapters[6].board[1]
	var board: OrderBoard = _ui.get_node("%OrderBoard")
	_ui.ask_board(question, question.photos_from(_story, []))
	var ids := question.answer.duplicate()
	ids.append(ids.pop_at(2))
	for id: StringName in ids:
		for card: OrderCard in board.get_node("%Cards").get_children():
			if card.id == id:
				card.pressed.emit()
	(board.get_node("%Answer") as Button).pressed.emit()
	check.is_true("first 2 are right" in (board.get_node("%Reply") as Label).text,
			"how much of the order is right")


func _test_case_file_on_a_board(check: Check) -> void:
	var board: OrderBoard = _ui.get_node("%OrderBoard")
	var case_file: CaseFile = _ui.get_node("%CaseFile")
	_ui.case_file_requested.connect(func() -> void: _ui.show_case_file([], [], []))
	(board.get_node("%CaseFileButton") as Button).pressed.emit()
	await get_tree().process_frame
	check.is_true(case_file.is_visible_in_tree(), "the case file opens from a board")
	case_file.first_focus().emit_signal(&"pressed")
	await get_tree().create_timer(0.6).timeout
	check.is_true(board.is_visible_in_tree() and not case_file.is_visible_in_tree(),
			"and the board is there again")


## The mirror glides, everybody else is heard.
func _test_steps_of_suspects(check: Check) -> void:
	var stage: StageView = STAGE.instantiate()
	add_child(stage)
	stage.show_room(&"room_office")
	var heard: Array[StringName] = []
	stage.footstep.connect(heard.append)
	await stage.show_suspect(&"clockman")
	check.are_equal(heard.count(&"clockman"), 4, "four stiff steps")
	for id: StringName in [&"careful", &"mirror", &"applause", &"later", &"clockman", &"trophy"]:
		check.is_true(id in Sound.footstep_players, "'%s' has a sound for steps" % id)
	stage.queue_free()
	await get_tree().process_frame


## A double click counts as one, so the presses are not too close.
func _press_calmly(button: Button) -> void:
	await get_tree().create_timer(0.5).timeout
	button.pressed.emit()
	await get_tree().process_frame
