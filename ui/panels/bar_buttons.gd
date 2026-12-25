class_name BarButtons
extends HFlowContainer
## The buttons that are there all the time. How many stand in a row depends on their place.
## Freeze comes last, so that the others stay where they are when it appears.

signal freeze_toggled(is_frozen: bool)
signal case_file_requested
signal settings_requested

const FREEZE_TEXT := "Freeze time"
const UNFREEZE_TEXT := "Let time run"

@onready var _freeze: Button = %Freeze
@onready var _case_file: Button = %CaseFileButton
@onready var _settings: Button = %SettingsButton


func _ready() -> void:
	_freeze.toggled.connect(_on_freeze_toggled)
	_case_file.pressed.connect(case_file_requested.emit)
	_settings.pressed.connect(settings_requested.emit)


func set_freeze_visible(should_show: bool) -> void:
	_freeze.visible = should_show


func set_freeze_pressed(is_pressed: bool) -> void:
	_freeze.set_pressed_no_signal(is_pressed)
	_freeze.text = UNFREEZE_TEXT if is_pressed else FREEZE_TEXT


## Points at the button that stops time.
func hint_freeze(is_needed: bool) -> void:
	if is_needed:
		Motion.beckon(_freeze)


func set_case_file_visible(should_show: bool) -> void:
	_case_file.visible = should_show


func _on_freeze_toggled(is_frozen: bool) -> void:
	set_freeze_pressed(is_frozen)
	freeze_toggled.emit(is_frozen)
