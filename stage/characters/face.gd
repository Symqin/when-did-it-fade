class_name Face
extends Node
## Shows the mood on the face. Blinks now and then, and hides every change in a blink.

@export var expressions: Expressions
@export var eyes: Sprite2D
@export var mouth: Sprite2D
## Seconds between two blinks.
@export_range(0.5, 20.0, 0.1) var shortest_pause := 1.6
@export_range(0.5, 20.0, 0.1) var longest_pause := 5.0

var mood: StringName

var _time_rate := 1.0
var _until_blink := randf_range(1.0, 3.0)

@onready var _blinking: AnimationPlayer = $Blinking


func _process(delta: float) -> void:
	_until_blink -= delta * _time_rate
	if _until_blink < 0.0:
		_blink()


func set_time_rate(rate: float) -> void:
	_time_rate = rate
	_blinking.speed_scale = rate


func change_to(new_mood: StringName) -> void:
	if new_mood != mood:
		mood = new_mood
		_blink()


## Called by the blink while the eyes are closed.
func show_mood() -> void:
	eyes.texture = expressions.eyes[mood]
	mouth.texture = expressions.mouths[mood]


func _blink() -> void:
	_until_blink = randf_range(shortest_pause, longest_pause)
	if _blinking.is_playing() and _blinking.current_animation_position < 0.05:
		return
	_blinking.stop(true)
	_blinking.play(&"blink")
