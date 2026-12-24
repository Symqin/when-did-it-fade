class_name PhotoBoard
extends OverlayScreen
## The cork board: the player answers a question by choosing one photo or connecting two.

## The right photos were chosen.
signal solved

const USE_TEXT := "Use this photo"
const CONNECT_TEXT := "Connect these two"
const REPLY := "The Archivist: %s"
const WRONG_REPLY := "No. Look again."
const HALF_RIGHT_REPLY := "Half of that is right."

var _question: BoardQuestion
## Ids in the order they were chosen.
var _chosen: Array[StringName] = []
var _miss_count := 0
var _keeps_reply_place := true

@onready var _title: Label = %Title
@onready var _question_slip: Label = %Question
@onready var _scroll: ScrollContainer = %Scroll
@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _string: RedString = %RedString
@onready var _reply: Label = %Reply
@onready var _answer: Button = %Answer


func _ready() -> void:
	_grid.sort_children.connect(_tie_string, CONNECT_DEFERRED)
	_answer.pressed.connect(_check_answer)


func apply_layout(layout: ScreenLayout) -> void:
	_keeps_reply_place = not layout.is_stacked
	_show_reply(_reply.text)


func fill(question: BoardQuestion, photos: Array[Photo]) -> void:
	_question = question
	_miss_count = 0
	_title.text = question.title
	_question_slip.text = question.question
	_show_reply("")
	_answer.text = USE_TEXT if question.answer.size() == 1 else CONNECT_TEXT
	_grid.show_photos(photos, true)
	for card in _grid.cards():
		card.pressed.connect(_choose.bind(card.photo.id))
	_scroll.scroll_vertical = 0
	_chosen.clear()
	_show_chosen()


func first_focus() -> Control:
	var cards := _grid.cards()
	return cards[0] if not cards.is_empty() else null


## A photo too many takes the place of the one that was chosen first.
func _choose(id: StringName) -> void:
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
		Sound.play(Sound.Effect.RIGHT)
		solved.emit()
		return
	Sound.play(Sound.Effect.WRONG)
	_miss_count += 1
	_show_reply(REPLY % _reply_to_mistake())


## Its place stays free where the photos would otherwise change their size.
func _show_reply(text: String) -> void:
	_reply.text = text
	_reply.visible = _keeps_reply_place or not text.is_empty()
	_reply.modulate.a = 0.0 if text.is_empty() else 1.0


func _reply_to_mistake() -> String:
	if _miss_count > 1:
		return _question.nudge
	return HALF_RIGHT_REPLY if _question.is_half_right(_chosen) else WRONG_REPLY
