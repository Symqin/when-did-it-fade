class_name MovingProp
extends Node2D
## A drawing that moves by its own animation, and stands still when time does.

@onready var _player: AnimationPlayer = $AnimationPlayer


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	_player.speed_scale = rate
