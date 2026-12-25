class_name Cloth
extends Sprite2D
## A curtain that moves a little in the air, and stops with time itself.
## How it moves is set in its material, see cloth.gdshader.

var _time_rate := 1.0
var _clock := randf() * 60.0


func _process(delta: float) -> void:
	_clock += delta * _time_rate
	(material as ShaderMaterial).set_shader_parameter(&"clock", _clock)


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	_time_rate = rate
