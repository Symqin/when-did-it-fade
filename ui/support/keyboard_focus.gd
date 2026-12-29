class_name KeyboardFocus
extends Node
## Gives the focus to controls, and shows its ring only to players who use the keyboard.

static var _uses_keyboard := false
## Asked for the focus while a screen lay over it.
static var _waiting: Control


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		if not _uses_keyboard:
			_uses_keyboard = true
			_show_ring()
	elif event is InputEventMouseButton or event is InputEventScreenTouch:
		_uses_keyboard = false


static func give(control: Control) -> void:
	if not control or not control.is_visible_in_tree():
		return
	if control.get_focus_mode_with_override() == Control.FOCUS_NONE:
		_waiting = control
		return
	control.grab_focus(not _uses_keyboard)


## After a screen was closed: to what waited for the focus, or back to before.
static func give_back(before: Control) -> void:
	var control := _waiting if is_instance_valid(_waiting) else before
	_waiting = null
	if is_instance_valid(control):
		give(control)


## The control may have received its focus while the mouse was in use.
func _show_ring() -> void:
	var control := get_viewport().gui_get_focus_owner()
	if control:
		control.release_focus()
		control.grab_focus()


## To the next (1) or the previous (-1) control, in a circle. False when nothing had the focus.
static func move(viewport: Viewport, direction: int) -> bool:
	var control := viewport.gui_get_focus_owner()
	if control == null:
		return false
	give(control.find_next_valid_focus() if direction > 0 else control.find_prev_valid_focus())
	return true
