class_name Room
extends Control
## A room with everything that belongs to it: backdrop, window, child, and the spots that can
## be pressed. One unit is one unit of the stage: the room is 640 x 400, the floor at 386.
##
## Every room is its own scene and inherits base_room.tscn.

## The colour of the light in this room, as it falls on the people.
@export var light_on_people: ShaderMaterial
## The room as the child saw it. The corridor has none.
@export var child_view: ChildView

## The friends outside, the clock, dust, rain, curtains: everything that stops with time.
var _moving_parts: Array[Node] = []

## Suspects stand here.
@onready var suspect_place: Marker2D = %SuspectPlace

@onready var _spots: Control = %Spots


func _ready() -> void:
	_moving_parts = find_children("*").filter(
			func(part: Node) -> bool: return part.has_method(&"set_time_rate"))


## 1 is normal speed, 0 stops everything that moves by itself.
func set_time_rate(rate: float) -> void:
	for part in _moving_parts:
		part.call(&"set_time_rate", rate)


func show_shadow(is_shown: bool, steps_done: int) -> void:
	if child_view == null:
		return
	if is_shown:
		child_view.appear(steps_done)
	else:
		child_view.vanish()


## The spots belong to the room but lie in front of the people, so the stage takes them.
func hand_over_spots(new_parent: Control) -> Array[SpotButton]:
	_spots.reparent(new_parent, false)
	var spots: Array[SpotButton] = []
	spots.assign(_spots.get_children())
	for spot in spots:
		if spot.hold_seconds > 0.0:
			spot.hold_started.connect(child_view.start_hold.bind(spot.id))
			spot.hold_broken.connect(child_view.break_hold.bind(spot.id))
	return spots


# --- what only the corridor or the last room can do; see CorridorRoom and PresentRoom ---

## Everybody who is in the room; the corridor shows their shadows.
func receive_people(_people: Cast) -> void:
	pass


func show_progress(_number: int) -> void:
	pass


func show_floor_drawing(_is_shown: bool) -> void:
	pass


## Await it. In every room this can be a step of the child's game, "step_1" and so on.
func act(id: StringName) -> void:
	if child_view:
		await child_view.play_step(id)
	else:
		await get_tree().process_frame


func pin_drawing(_strokes: Array[PackedVector2Array]) -> void:
	pass
