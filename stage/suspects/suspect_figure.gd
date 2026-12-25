class_name SuspectFigure
extends Node2D
## Somebody who is questioned. The origin is on the floor, between the feet.
##
## How they stand, sway, talk and come in is made in the scenes: pictures, bones and the
## animations idle, loose_parts, habit and talk, which the AnimationTree adds up.
## The hands have a player of their own: everybody has other gestures, "rest" and "talk".
## Everybody comes and goes in an own way, too: "enter" and "leave" in ways/*.tres.

signal entered
## A foot touches the floor; the ways call step at that moment.
signal stepped

## How quickly the body joins in when talking starts, and rests when it stops.
@export_range(1.0, 20.0, 0.5) var talk_easing := 6.0
## Everybody starts at another moment of their idle animations, up to this many seconds.
@export_range(0.0, 60.0, 1.0, "suffix:s") var latest_start := 40.0

var is_talking := false:
	set(value):
		if value != is_talking:
			is_talking = value
			_hands.play(&"talk" if value else &"rest")

var _time_rate := 1.0
var _talk_amount := 0.0

@onready var _animations: AnimationTree = %AnimationTree
@onready var _hands: AnimationPlayer = %Hands
@onready var _way_player: AnimationPlayer = %WayPlayer


func _ready() -> void:
	_animations.active = true
	_way_player.animation_finished.connect(_on_way_finished)
	_animations.set(&"parameters/Start/seek_request", randf() * latest_start)
	_hands.advance(randf() * _hands.current_animation_length)


func _process(delta: float) -> void:
	var wanted := 1.0 if is_talking else 0.0
	_talk_amount = lerpf(wanted, _talk_amount, exp(-delta * _time_rate * talk_easing))
	_animations.set(&"parameters/Talking/add_amount", _talk_amount)


## Comes in from the side; entered follows when the figure has arrived.
func enter() -> void:
	_way_player.play(&"enter")
	# Without this the figure would stand at its place for one frame.
	_way_player.advance(0.0)


## Goes back to the side and is freed there. Whoever still waits for the entrance goes on.
func leave() -> void:
	is_talking = false
	_way_player.play(&"leave")
	entered.emit()


func step() -> void:
	stepped.emit()


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	_time_rate = rate
	_animations.set(&"parameters/Time/scale", rate)
	_hands.speed_scale = rate


func _on_way_finished(way: StringName) -> void:
	if way == &"enter":
		entered.emit()
	else:
		queue_free()
