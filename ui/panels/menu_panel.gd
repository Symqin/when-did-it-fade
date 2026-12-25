class_name MenuPanel
extends VBoxContainer
## A sentence, a few buttons, or both.

signal option_chosen(value: StringName)

## How long a menu without a recommended answer waits before Enter can choose one.
const READING_SECONDS := 0.6
const PRIMARY_BUTTON := &"PrimaryButton"

@export var button_scene: PackedScene

var _layout: ScreenLayout

@onready var _prompt: Label = %Prompt
@onready var _options: HFlowContainer = %Options


func apply_layout(layout: ScreenLayout) -> void:
	_layout = layout
	_fit_options()


func show_menu(text: String, options: Array[MenuOption]) -> void:
	for old_button in _options.get_children():
		_options.remove_child(old_button)
		old_button.queue_free()
	for option in options:
		_add_button(option)
	_prompt.visible = not text.is_empty()
	_prompt.text = text
	_fit_options()
	if not options.any(func(option: MenuOption) -> bool: return option.is_primary):
		# Whoever pressed Enter through the dialogue must not choose without having read.
		await get_tree().create_timer(READING_SECONDS).timeout
	KeyboardFocus.give(_first_choice())


func _add_button(option: MenuOption) -> void:
	var button: Button = button_scene.instantiate()
	button.text = option.text
	if option.is_primary:
		button.theme_type_variation = PRIMARY_BUTTON
	button.pressed.connect(option_chosen.emit.bind(option.value))
	_options.add_child(button)


func _first_choice() -> Button:
	for button: Button in _options.get_children():
		if button.theme_type_variation == PRIMARY_BUTTON:
			return button
	return _options.get_child(0) if _options.get_child_count() > 0 else null


func _fit_options() -> void:
	for button: Button in _options.get_children():
		button.custom_minimum_size.x = (
				_layout.option_width if _prompt.visible else _layout.bare_option_width)
		button.size_flags_horizontal = (
				Control.SIZE_EXPAND_FILL if _layout.is_stacked else Control.SIZE_FILL)
