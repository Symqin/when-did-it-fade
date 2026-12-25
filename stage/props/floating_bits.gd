class_name FloatingBits
extends CPUParticles2D
## Dust or rain that hangs in the air while time stands still.


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	speed_scale = rate
