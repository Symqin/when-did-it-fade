class_name MenuPanel
extends VBoxContainer
## A sentence, a few buttons, or both.

signal option_chosen(value: StringName)

## How long a menu without a recommended answer waits before one can be chosen.
const READING_SECONDS := 0.6
const PRIMARY_BUTTON := &"PrimaryButton"
## An answer in a menu without a sentence: the answers are all there is, so they fill the paper.
const CHOICE_SLIP := &"ChoiceSlip"
const MOST_SLIPS := 3

@export var button_scene: PackedScene

var _layout: ScreenLayout
var _has_slips := false
## Whoever taps through the dialogue must not choose without having read.
var _can_choose := true
## Null in a menu that has to be answered.
var _way_back: MenuOption

@onready var _prompt: Label = %Prompt
@onready var _options: HFlowContainer = %Options


func _unhandled_input(event: InputEvent) -> void:
	if has_way_back() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		option_chosen.emit(_way_back.value)


## True while Escape can answer this menu. One that has been put away has no use for it.
func has_way_back() -> bool:
	return (_way_back != null and is_visible_in_tree()
			and first_choice().get_focus_mode_with_override() != FOCUS_NONE)


func apply_layout(layout: ScreenLayout) -> void:
	_layout = layout
	_fit_options()


func show_menu(text: String, options: Array[MenuOption]) -> void:
	for old_button in _options.get_children():
		_options.remove_child(old_button)
		old_button.queue_free()
	_way_back = null
	for option in options:
		_add_button(option)
		if option.is_way_back:
			_way_back = option
	_prompt.visible = not text.is_empty()
	_prompt.text = text
	_has_slips = text.is_empty() and options.size() <= MOST_SLIPS
	if _has_slips:
		for button: Button in _options.get_children():
			if button.theme_type_variation.is_empty():
				button.theme_type_variation = CHOICE_SLIP
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fit_options()
	_can_choose = options.any(func(option: MenuOption) -> bool: return option.is_primary)
	if not _can_choose:
		await get_tree().create_timer(READING_SECONDS).timeout
		_can_choose = true
	KeyboardFocus.give(first_choice())


func _add_button(option: MenuOption) -> void:
	var button: Button = button_scene.instantiate()
	button.text = option.text
	if option.is_primary:
		button.theme_type_variation = PRIMARY_BUTTON
	button.pressed.connect(_choose.bind(option.value))
	_options.add_child(button)


func _choose(value: StringName) -> void:
	if _can_choose:
		option_chosen.emit(value)


## The recommended answer, or the first one.
func first_choice() -> Button:
	for button: Button in _options.get_children():
		if button.theme_type_variation == PRIMARY_BUTTON:
			return button
	return _options.get_child(0) if _options.get_child_count() > 0 else null


func _fit_options() -> void:
	var width := _layout.option_width if _prompt.visible else _layout.bare_option_width
	if _has_slips:
		width = _layout.slip_width
	var fills_the_row := _layout.has_narrow_papers() or _has_slips
	for button: Button in _options.get_children():
		button.custom_minimum_size.x = width
		button.size_flags_horizontal = (
				Control.SIZE_EXPAND_FILL if fills_the_row else Control.SIZE_FILL)
