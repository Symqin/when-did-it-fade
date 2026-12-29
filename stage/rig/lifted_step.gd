class_name LiftedStep
extends Marker2D
## Lifts a foot while it moves to another place, so that a new stance is a small step.
##
## The parent marker is animated; the shoe and the ankle hang on this one. A foot that is
## planted during a walk stays in one place of the room and is not lifted.

const LONGEST_FRAME := 0.05

@export_range(0.0, 60.0, 0.5, "suffix:px") var highest_step := 14.0
## The speed of the foot, in units per second, at which it is lifted about three quarters.
@export_range(10.0, 1000.0, 1.0) var full_speed := 150.0
@export_range(1.0, 60.0, 0.5) var softness := 22.0
## Height of the animated marker while the foot is on the floor.
@export var ground_y := -20.0

var _time_rate := 1.0
var _last_x := 0.0
var _height := 0.0

@onready var _foot: Node2D = get_parent()
@onready var _ground := StillGround.under(self)


func set_time_rate(rate: float) -> void:
	_time_rate = rate


func _process(delta: float) -> void:
	var time := minf(delta, LONGEST_FRAME) * _time_rate
	if time <= 0.0:
		return
	var frame := StillGround.frame_of(_foot, _ground)
	var x := frame.origin.x / frame.y.length()
	var speed := absf(x - _last_x) / time
	_last_x = x
	var wanted := highest_step * tanh(speed / full_speed)
	# The step of a walk already lifts the foot.
	wanted = maxf(0.0, wanted + minf(0.0, _foot.position.y - ground_y))
	_height = lerpf(_height, wanted, 1.0 - exp(-softness * time))
	position.y = -_height
