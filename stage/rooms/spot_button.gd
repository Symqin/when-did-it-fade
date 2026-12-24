@tool
class_name SpotButton
extends Button
## Something in a room that can be pressed. Drag and stretch it over the thing it belongs to.
##
## In the editor its frame and id are always visible. In the game the frame appears when the
## pointer or the keyboard reaches it, or when the player asks for a hint. The frames are
## in spot_theme.tres, the timing in the two AnimationPlayers.
## It is a tool script only to show the id in the editor and to warn when there is none.

const _DONE := &"SpotDone"
const _FRAME := &"SpotFrame"
const _FRAME_DONE := &"SpotFrameDone"

## The name of this thing in the story files.
@export var id: StringName:
	set(value):
		id = value
		if is_node_ready():
			_id_label.text = id
		update_configuration_warnings()

var _is_done := false

@onready var _frame: Panel = %Frame
@onready var _id_label: Label = %IdLabel
@onready var _mark_player: AnimationPlayer = %MarkPlayer
@onready var _hint_player: AnimationPlayer = %HintPlayer


func _ready() -> void:
	_id_label.text = id
	if Engine.is_editor_hint():
		return
	_id_label.hide()
	_frame.modulate.a = 0.0
	mouse_entered.connect(_mark_player.play.bind(&"mark"))
	mouse_exited.connect(_mark_player.play_backwards.bind(&"mark"))
	hide()


func _get_configuration_warnings() -> PackedStringArray:
	return [] if id else ["The spot needs the id that it has in the story files."]


## Makes it something to press. A photographed one looks finished and gives no hint.
func offer(label: String, is_done: bool) -> void:
	_is_done = is_done
	accessibility_name = label + (", photographed" if is_done else "")
	theme_type_variation = _DONE if is_done else &""
	_frame.theme_type_variation = _FRAME_DONE if is_done else _FRAME
	show()


func withdraw() -> void:
	_hint_player.play(&"RESET")
	hide()


func hint() -> void:
	if visible and not _is_done:
		_hint_player.stop()
		_hint_player.play(&"hint")
