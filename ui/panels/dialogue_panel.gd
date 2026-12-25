class_name DialoguePanel
extends BoxContainer
## One spoken line: a taped portrait, a name tag, the words on ruled paper, and Next.
##
## A row has propagate_maximum_size off: each part would otherwise get the width of the whole row.

## 1 for the next line, -1 for the one before.
signal step_chosen(step: int)

const APPEAR_SECONDS := 0.28
const NAMES: Dictionary[StringName, String] = {
	DialogueLine.PHOTOGRAPHER: "The Photographer",
	DialogueLine.ARCHIVIST: "The Archivist",
	DialogueLine.DETECTIVE: "The Detective",
}
const DEFAULT_TAG := &"NameTag"
const TAGS: Dictionary[StringName, StringName] = {
	DialogueLine.PHOTOGRAPHER: &"NameTagPhotographer",
	DialogueLine.ARCHIVIST: &"NameTagArchivist",
}

@onready var _head: BoxContainer = %Head
@onready var _portrait_paper: PanelContainer = %PortraitPaper
@onready var _portrait: Portrait = %Portrait
@onready var _words: BoxContainer = %Words
@onready var _name_tag: Label = %NameTag
@onready var _line: Label = %Line
@onready var _next: Button = %Next
@onready var _back: Button = %Back
## Runs while a line is so new that nobody can have read it: a double click is one click.
@onready var _too_soon: Timer = %TooSoon


func _ready() -> void:
	_next.pressed.connect(_on_next_pressed)
	_back.pressed.connect(step_chosen.emit.bind(-1))


## The whole paper is as good as Next.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		Sound.play(Sound.Effect.CLICK)
		_on_next_pressed()


## Wide: portrait, name, words and Next in a row, so that the feet in the picture stay visible.
## Stacked: all below each other, the name beside the portrait.
func apply_layout(layout: ScreenLayout) -> void:
	vertical = layout.is_stacked
	_name_tag.reparent(_head if layout.is_stacked else _words, false)
	if not layout.is_stacked:
		_words.move_child(_name_tag, 0)
	# Beside the words the name stands on their first line.
	_name_tag.size_flags_vertical = SIZE_SHRINK_CENTER if layout.is_stacked else SIZE_SHRINK_BEGIN
	_portrait_paper.custom_minimum_size = layout.portrait_size
	_portrait_paper.offset_transform_scale = Vector2.ONE * layout.portrait_zoom
	_line.custom_minimum_size.y = layout.words_min_height


## suspect is needed only when the suspect speaks.
func show_line(line: DialogueLine, suspect: Suspect, can_go_back: bool) -> void:
	_back.visible = can_go_back
	if line.speaker == DialogueLine.SUSPECT:
		_name_tag.text = suspect.name
		_portrait.show_face(suspect.id)
	else:
		_name_tag.text = NAMES[line.speaker]
		_portrait.act(line.speaker, line.mood)
	_name_tag.theme_type_variation = TAGS.get(line.speaker, DEFAULT_TAG)
	_line.text = line.text
	Motion.fade_in(_portrait, APPEAR_SECONDS)
	Motion.fade_in(_line, APPEAR_SECONDS)
	KeyboardFocus.give(_next)
	_too_soon.start()


func _on_next_pressed() -> void:
	if _too_soon.is_stopped():
		step_chosen.emit(1)
