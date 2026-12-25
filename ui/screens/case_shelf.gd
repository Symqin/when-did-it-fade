class_name CaseShelf
extends OverlayScreen
## The saved cases, to open one or to give one up.

signal slot_chosen(slot: int)

const LOAD_TITLE := "Load a case"
const REPLACE_TITLE := "New case"
## The slot when the player goes back.
const NONE := 0

@export var card_scene: PackedScene

var _layout: ScreenLayout

@onready var _title: Label = %Title
@onready var _question: Label = %Question
@onready var _cards: BoxContainer = %Cards
@onready var _back: Button = %Back


func _ready() -> void:
	_back.pressed.connect(closed.emit)
	closed.connect(slot_chosen.emit.bind(NONE))


## The folders stand side by side; on a phone held upright they lie below each other.
func apply_layout(layout: ScreenLayout) -> void:
	_layout = layout
	_cards.vertical = layout.is_stacked
	for card: CaseFolderCard in _cards.get_children():
		card.apply_layout(layout)


func fill(question: String, folders: Array[CaseFolder], is_for_new_case: bool) -> void:
	_title.text = REPLACE_TITLE if is_for_new_case else LOAD_TITLE
	_question.text = question
	for old in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	for folder in folders:
		var card: CaseFolderCard = card_scene.instantiate()
		_cards.add_child(card)
		card.show_folder(folder)
		card.apply_layout(_layout)
		card.pressed.connect(slot_chosen.emit.bind(folder.slot))


func first_focus() -> Control:
	for card: CaseFolderCard in _cards.get_children():
		if not card.disabled:
			return card
	return _back
