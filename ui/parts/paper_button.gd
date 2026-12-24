class_name PaperButton
extends Button
## A paper label that gives way a little under the finger and makes a sound.

const PRESSED_OFFSET := Vector2(0, 2)
const PRESSED_SCALE := Vector2(0.98, 0.98)

@export var sound: Sound.Effect = Sound.Effect.CLICK
## Off when the sound depends on what the press leads to.
@export var plays_sound := true


func _ready() -> void:
	button_down.connect(_give_way.bind(true))
	button_up.connect(_give_way.bind(false))
	pressed.connect(_play_sound)


func _give_way(is_down: bool) -> void:
	offset_transform_enabled = is_down and not Motion.is_reduced
	offset_transform_position = PRESSED_OFFSET
	offset_transform_scale = PRESSED_SCALE


func _play_sound() -> void:
	if plays_sound:
		Sound.play(sound)
