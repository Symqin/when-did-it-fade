class_name PaperSheet
extends PanelContainer
## A paper on the page that shows one of the parts lying on it, or is put away.

const FADE_SECONDS := 0.3

@export var parts: Array[Control] = []

var _is_open := false


func _ready() -> void:
	hide()


func show_part(part: Control) -> void:
	for candidate in parts:
		candidate.visible = candidate == part
	if not _is_open:
		_set_open(true)
		Motion.fade_in(self, FADE_SECONDS)


## The part stays on the paper while it fades, but nothing on it can be used any more.
func put_away() -> void:
	if _is_open:
		_set_open(false)
		Motion.fade_out(self, FADE_SECONDS)


## Makes place for another paper at once.
func take_away() -> void:
	_set_open(false)
	hide()


func _set_open(is_open: bool) -> void:
	_is_open = is_open
	mouse_behavior_recursive = (
			Control.MOUSE_BEHAVIOR_INHERITED if is_open else Control.MOUSE_BEHAVIOR_DISABLED)
	focus_behavior_recursive = (
			Control.FOCUS_BEHAVIOR_INHERITED if is_open else Control.FOCUS_BEHAVIOR_DISABLED)
