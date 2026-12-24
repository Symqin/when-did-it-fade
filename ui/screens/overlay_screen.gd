class_name OverlayScreen
extends PanelContainer
## Base of everything that covers the whole page. OverlayHost shows and hides it.

## The player is done with a screen that only shows something.
signal closed

## Escape does the same as the button that closes the screen.
@export var closes_with_escape := false


## The control that has the focus when the screen opens.
func first_focus() -> Control:
	return null


func _unhandled_key_input(event: InputEvent) -> void:
	if closes_with_escape and is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
