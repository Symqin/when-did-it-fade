class_name OverlayScreen
extends PanelContainer
## Base of everything that covers the whole page. OverlayHost shows and hides it.

## The player is done with a screen that only shows something.
signal closed
## The button for the settings, on screens that have one.
signal settings_requested
## The button for the case file, on screens that have one.
signal case_file_requested

## Escape does the same as the button that closes the screen.
@export var closes_with_escape := false
## The screen below comes back when this one is closed.
@export var lies_over_others := false
## The story does not wait for this one: it is put away when the next screen opens.
@export var gives_way := false
## It fades away over whatever comes next, instead of being gone at once.
@export var leaves_softly := false
## The picture stays visible around it.
@export var shows_the_room := false
@export var has_opening_sound := true
@export var opening_sound: Sound.Effect = Sound.Effect.PAPER_OPEN


## The control that has the focus when the screen opens.
func first_focus() -> Control:
	return null


func _unhandled_input(event: InputEvent) -> void:
	if closes_with_escape and is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
