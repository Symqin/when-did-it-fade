class_name Robot
extends RefCounted
## Finds things in the running game the way a player does: buttons by their words, things in
## the room by what they are. It knows nothing about places or the size of the window.

var _main: Node


func _init(main: Node) -> void:
	_main = main


func stage() -> StageView:
	return _main.find_children("*", "StageView", true, false)[0]


## Finds a button by its own words or by those of a label on it.
func find_button(text: String) -> BaseButton:
	for button: BaseButton in _main.find_children("*", "BaseButton", true, false):
		if button.is_visible_in_tree() and not button.disabled and _words_on(button) == text:
			return button
	return null


## The node in the room that stands for this spot, or null when it cannot be pressed now.
func find_spot(spot_id: StringName) -> SpotButton:
	for button: SpotButton in stage().find_children("*", "SpotButton", true, false):
		if button.is_visible_in_tree() and button.id == spot_id:
			return button
	return null


## The card that stands for one of the things that are put in order.
func find_order_card(id: StringName) -> OrderCard:
	for card: OrderCard in _main.find_children("*", "OrderCard", true, false):
		if card.is_visible_in_tree() and card.id == id:
			return card
	return null


func is_text_visible(text: String) -> bool:
	for control: Control in _main.find_children("*", "Control", true, false):
		if control.is_visible_in_tree() and control.get(&"text") == text:
			return true
	return false


## Presses without a mouse, so nothing can be in the way.
func press(button: BaseButton) -> void:
	if button.toggle_mode:
		button.button_pressed = not button.button_pressed
	if button is SpotButton:
		(button as SpotButton).chosen.emit()
	else:
		button.pressed.emit()


## Like a key, but whatever key the action has.
static func press_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()


## The middle of a control in the window.
func middle_of(control: Control) -> Vector2:
	var on_canvas := control.get_global_transform_with_canvas() * (control.size / 2.0)
	return control.get_viewport().get_final_transform() * on_canvas


func _words_on(button: BaseButton) -> String:
	if button is Button and (button as Button).text != "":
		return (button as Button).text
	var labels := button.find_children("*", "Label", true, false)
	return (labels[0] as Label).text if not labels.is_empty() else ""


## Presses the first button for as long as it is there. True when the second one has come.
func press_through(text: String, next_text: String) -> bool:
	var button := find_button(text)
	if button != null:
		press(button)
	return find_button(next_text) != null
