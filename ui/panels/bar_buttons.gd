class_name BarButtons
extends HFlowContainer
## The buttons that are there all the time. How many stand in a row depends on their place.

signal freeze_toggled(is_frozen: bool)
signal case_file_requested
signal sound_toggled(is_on: bool)

const FREEZE_TEXT := "Freeze time"
const UNFREEZE_TEXT := "Let time run"
const SOUND_ON_TEXT := "Sound on"
const SOUND_OFF_TEXT := "Sound off"

@onready var _freeze: Button = %Freeze
@onready var _case_file: Button = %CaseFileButton
@onready var _sound: Button = %SoundSwitch


func _ready() -> void:
	_freeze.toggled.connect(_on_freeze_toggled)
	_case_file.pressed.connect(case_file_requested.emit)
	_sound.toggled.connect(_on_sound_toggled)


func set_freeze_visible(should_show: bool) -> void:
	_freeze.visible = should_show


func set_freeze_pressed(is_pressed: bool) -> void:
	_freeze.set_pressed_no_signal(is_pressed)
	_freeze.text = UNFREEZE_TEXT if is_pressed else FREEZE_TEXT


func set_case_file_visible(should_show: bool) -> void:
	_case_file.visible = should_show


func set_sound_on(is_on: bool) -> void:
	_sound.set_pressed_no_signal(is_on)
	_sound.text = SOUND_ON_TEXT if is_on else SOUND_OFF_TEXT


func _on_freeze_toggled(is_frozen: bool) -> void:
	set_freeze_pressed(is_frozen)
	freeze_toggled.emit(is_frozen)


func _on_sound_toggled(is_on: bool) -> void:
	set_sound_on(is_on)
	sound_toggled.emit(is_on)
