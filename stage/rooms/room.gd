class_name Room
extends Control
## A room with everything that belongs to it: backdrop, kite, shadow, and the spots that can
## be pressed. One unit is one unit of the stage: the room is 640 x 400, the floor at 386.
##
## Every room is its own scene and inherits base_room.tscn.

## The colour of the light in this room, as it falls on the people.
@export var light_on_people: ShaderMaterial

## Suspects stand here.
@onready var suspect_place: Marker2D = %SuspectPlace

@onready var _kite: Kite = %Kite
@onready var _child_shadow: ChildShadow = %ChildShadow
@onready var _spots: Control = %Spots
@onready var _second_hand: SecondHand = %SecondHand
@onready var _dust: CPUParticles2D = %Dust
@onready var _look_player: AnimationPlayer = %LookPlayer


func _ready() -> void:
	_child_shadow.hide()


## 1 is normal speed, 0 stops everything that moves by itself.
func set_time_rate(rate: float) -> void:
	_kite.set_time_rate(rate)
	_second_hand.set_time_rate(rate)
	_dust.speed_scale = rate


## The kite turns pale like the people while time is frozen.
func set_frozen(is_frozen: bool) -> void:
	if is_frozen:
		_look_player.play(&"freeze")
	elif _look_player.assigned_animation == &"freeze":
		_look_player.play_backwards(&"freeze")


func show_shadow(is_shown: bool) -> void:
	if is_shown:
		_child_shadow.appear()
	else:
		_child_shadow.hide()


## The spots belong to the room but lie in front of the people, so the stage takes them.
func hand_over_spots(new_parent: Control) -> Array[SpotButton]:
	_spots.reparent(new_parent, false)
	var spots: Array[SpotButton] = []
	spots.assign(_spots.get_children())
	return spots
