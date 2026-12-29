class_name PhotoBoard
extends QuestionBoard
## The player answers a PhotoQuestion by choosing one photo or connecting two.

const USE_TEXT := "Use this photo"
const CONNECT_TEXT := "Connect these two"
const HALF_RIGHT_REPLY := "Half of that is right."

var _question: PhotoQuestion
## Ids in the order they were chosen.
var _chosen: Array[StringName] = []

@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _string: RedString = %RedString
@onready var _answer: Button = %Answer


func _ready() -> void:
	super()
	_grid.sort_children.connect(_tie_string, CONNECT_DEFERRED)
	_answer.pressed.connect(_check_answer)


## The string follows the pins while the photos are lifted, as long as the board is seen.
func _process(_delta: float) -> void:
	if _is_right and is_visible_in_tree():
		_tie_string()


func first_focus() -> Control:
	var cards := _grid.cards()
	return cards[0] if not cards.is_empty() else null


func _lay_out(photos: Array[Photo]) -> void:
	_question = _asked
	_answer.text = USE_TEXT if _question.answer.size() == 1 else CONNECT_TEXT
	_grid.show_photos(photos, true)
	for card in _grid.cards():
		card.pressed.connect(_choose.bind(card.photo.id))
	_chosen.clear()
	_show_chosen()


## A photo too many takes the place of the one that was chosen first.
func _choose(id: StringName) -> void:
	if _is_right:
		return
	Sound.play(Sound.Effect.SELECT)
	if id in _chosen:
		_chosen.erase(id)
	else:
		_chosen.append(id)
		if _chosen.size() > _question.answer.size():
			_chosen.pop_front()
	_show_chosen()


func _show_chosen() -> void:
	for card in _grid.cards():
		card.set_chosen(card.photo.id in _chosen)
	_answer.disabled = _chosen.size() != _question.answer.size()
	_tie_string()


func _tie_string() -> void:
	var pins := PackedVector2Array()
	for card in _grid.cards():
		if card.button_pressed:
			pins.append(card.pin_position())
	if pins.size() == 2:
		_string.tie(pins[0], pins[1])
	else:
		_string.untie()


func _check_answer() -> void:
	if _question.is_solved_by(_chosen):
		for card in _grid.cards():
			if card.button_pressed:
				card.settle()
		_accept()
		return
	if _question.is_half_right(_chosen):
		_reject(HALF_RIGHT_REPLY)
		return
	var reply := _question.reply_to(_chosen)
	if reply == null:
		_reject(WRONG_REPLY)
	else:
		_reject(reply.text, reply.speaker)
