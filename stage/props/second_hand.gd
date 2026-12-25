class_name SecondHand
extends Node2D
## The second hand of a wall clock. It jumps once a second, and stops with time itself.

## Seconds a jump takes.
@export_range(0.01, 0.5, 0.01, "suffix:s") var jump_seconds := 0.11
## How far the hand swings past its mark, as a part of the jump.
@export_range(0.0, 1.0, 0.05) var recoil := 0.35

var _time_rate := 1.0
var _time := 0.0


func _ready() -> void:
	_time = randf_range(0.0, 60.0)


func _process(delta: float) -> void:
	_time += delta * _time_rate
	var jump := clampf(fmod(_time, 1.0) / jump_seconds, 0.0, 1.0)
	var past := sin(jump * PI) * recoil
	rotation = (floorf(_time) + jump + past) * TAU / 60.0


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	_time_rate = rate
