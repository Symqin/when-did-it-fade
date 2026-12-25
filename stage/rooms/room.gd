class_name Room
extends Control
## A room with everything that belongs to it: backdrop, kite, shadow, and the spots that can
## be pressed. One unit is one unit of the stage: the room is 640 x 400, the floor at 386.
##
## Every room is its own scene and inherits base_room.tscn.

## The colour of the light in this room, as it falls on the people.
@export var light_on_people: ShaderMaterial

## The kite, the clock, dust, rain, curtains: everything that stops with time.
var _moving_parts: Array[Node] = []

## Suspects stand here.
@onready var suspect_place: Marker2D = %SuspectPlace

@onready var _kite: Kite = %Kite
@onready var _child_shadow: ChildShadow = %ChildShadow
@onready var _spots: Control = %Spots
@onready var _look_player: AnimationPlayer = %LookPlayer


func _ready() -> void:
	_child_shadow.hide()
	_moving_parts = find_children("*").filter(
			func(part: Node) -> bool: return part.has_method(&"set_time_rate"))


## 1 is normal speed, 0 stops everything that moves by itself.
func set_time_rate(rate: float) -> void:
	for part in _moving_parts:
		part.call(&"set_time_rate", rate)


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


# --- what only the corridor or the last room can do; see CorridorRoom and PresentRoom ---

func show_progress(_number: int) -> void:
	pass


func show_floor_drawing(_is_shown: bool) -> void:
	pass


func show_camera_left() -> void:
	pass


func open_curtain() -> void:
	await get_tree().process_frame


func roll_pencil_in() -> void:
	await get_tree().process_frame


func take(_id: StringName) -> void:
	pass


func pin_drawing(_strokes: Array[PackedVector2Array]) -> void:
	pass
