class_name OrderBoard
extends QuestionBoard
## The player answers an OrderQuestion by pressing the things one after another.

const BEGINNING_RIGHT := "The first %d are right."
const ONLY_FIRST_RIGHT := "The first one is right."
const ANSWER_TEXT := "This is the order"
## Stands on that button for as long as something has no number.
const HOW_TO := "Tap them one by one"
## Windows show which rooms they belong to before the story goes on.
const GO_ON_TEXT := "Go on"
const WINDOW_NAMES: Array[String] = ["A", "B", "C", "D", "E", "F"]

@export var card_scene: PackedScene
## A second press that was meant for the answer must not skip the rooms.
@export_range(0.0, 3.0, 0.1, "suffix:s") var reveal_seconds := 0.8
## Between one thing that is picked up and the next, when the order is right.
@export_range(0.0, 0.3, 0.01, "suffix:s") var lift_delay := 0.05

var _question: OrderQuestion
## Ids in the order they were pressed.
var _chosen: Array[StringName] = []
var _is_solved := false
var _window_height := 0.0

@onready var _cards: GridContainer = %Cards
@onready var _answer: Button = %Answer


func _ready() -> void:
	super()
	_answer.pressed.connect(_on_answer_pressed)


func apply_layout(layout: ScreenLayout) -> void:
	super(layout)
	_window_height = layout.window_height


func first_focus() -> Control:
	return _cards.get_child(0)


func _lay_out(photos: Array[Photo]) -> void:
	_question = _asked
	_is_solved = false
	for old in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	_cards.columns = 2 if _question.has_windows() else 1
	for i in _question.ids.size():
		var card: OrderCard = card_scene.instantiate()
		_cards.add_child(card)
		if _question.has_windows():
			card.show_window(photos[i], WINDOW_NAMES[i], _window_height)
		else:
			card.show_words(_question.ids[i], _question.words_of(_question.ids[i]))
		card.pressed.connect(_choose.bind(card.id))
	_chosen.clear()
	_show_numbers()


## Pressing a thing again takes it out, and those after it move up.
func _choose(id: StringName) -> void:
	if _is_solved:
		return
	Sound.play(Sound.Effect.SELECT)
	if id in _chosen:
		_chosen.erase(id)
	else:
		_chosen.append(id)
	_show_numbers()


func _show_numbers() -> void:
	for card: OrderCard in _cards.get_children():
		card.show_number(_chosen.find(card.id) + 1)
	_answer.disabled = _chosen.size() != _question.ids.size()
	_answer.text = HOW_TO if _answer.disabled else ANSWER_TEXT


func _on_answer_pressed() -> void:
	if _is_solved:
		solved.emit()
	elif _chosen != _question.answer:
		_reject_beginning()
	elif _question.has_windows():
		_reveal_rooms()
	else:
		_lift_in_order()
		_accept()


func _reject_beginning() -> void:
	var right := 0
	while _chosen[right] == _question.answer[right]:
		right += 1
	match right:
		0:
			_reject(WRONG_REPLY)
		1:
			_reject(ONLY_FIRST_RIGHT)
		_:
			_reject(BEGINNING_RIGHT, DialogueLine.ARCHIVIST, right)


## One after another, as they were put.
func _lift_in_order() -> void:
	for card: OrderCard in _cards.get_children():
		Motion.lift(card, _chosen.find(card.id) * lift_delay)


func _reveal_rooms() -> void:
	_is_solved = true
	Sound.play(Sound.Effect.RIGHT)
	_clear_reply()
	_lift_in_order()
	for card: OrderCard in _cards.get_children():
		card.reveal_room()
	_answer.text = GO_ON_TEXT
	_answer.disabled = true
	await get_tree().create_timer(reveal_seconds).timeout
	_answer.disabled = false
