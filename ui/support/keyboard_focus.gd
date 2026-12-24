class_name KeyboardFocus
extends Node
## Gives the focus to controls, and shows its ring only to players who use the keyboard.

static var _uses_keyboard := false


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		if not _uses_keyboard:
			_uses_keyboard = true
			_show_ring()
	elif event is InputEventMouseButton or event is InputEventScreenTouch:
		_uses_keyboard = false


static func give(control: Control) -> void:
	if control and control.is_visible_in_tree():
		control.grab_focus(not _uses_keyboard)


## The control may have received its focus while the mouse was in use.
func _show_ring() -> void:
	var control := get_viewport().gui_get_focus_owner()
	if control:
		control.release_focus()
		control.grab_focus()
