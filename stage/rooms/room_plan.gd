class_name RoomPlan
extends RefCounted
## Where things are in a room, read from its scene without showing it.
##
## The story takes the areas of its spots from here, and photos what they show.

const SCENES: Dictionary[StringName, PackedScene] = {
	&"room_childhood": preload("res://stage/rooms/childhood_room.tscn"),
	&"room_kitchen": preload("res://stage/rooms/kitchen_room.tscn"),
	&"room_classroom": preload("res://stage/rooms/classroom_room.tscn"),
	&"room_hall": preload("res://stage/rooms/hall_room.tscn"),
	&"room_station": preload("res://stage/rooms/station_room.tscn"),
	&"room_office": preload("res://stage/rooms/office_room.tscn"),
	&"room_present": preload("res://stage/rooms/present_room.tscn"),
	&"room_corridor": preload("res://stage/rooms/corridor_room.tscn"),
}

static var _plans: Dictionary[StringName, RoomPlan] = {}

## Area of each spot in room units, by the id of the spot.
var spot_areas: Dictionary[StringName, Rect2] = {}
## Ids that more than one spot of the room has.
var repeated_ids: Array[StringName] = []
var backdrop: Texture2D
## Drawings that photos show in place of the room, by the id of the spot.
var closeups: Dictionary[StringName, Texture2D] = {}
## False in a room whose window is empty.
var has_kite: bool
var kite_position: Vector2
var kite_scale: float
var shadow_position: Vector2
var shadow_scale: float


## An unknown room has an empty plan; the StoryValidator reports it.
static func of(room: StringName) -> RoomPlan:
	if not _plans.has(room):
		var plan := RoomPlan.new()
		if SCENES.has(room):
			plan._read(SCENES[room].instantiate())
		_plans[room] = plan
	return _plans[room]


## An empty rectangle when the room has no such spot.
func area_of(spot_id: StringName) -> Rect2:
	return spot_areas.get(spot_id, Rect2())


func _read(room: Node) -> void:
	for spot: SpotButton in room.get_node(^"%Spots").get_children():
		if spot_areas.has(spot.id):
			repeated_ids.append(spot.id)
		spot_areas[spot.id] = spot.get_rect()
		if spot.closeup != null:
			closeups[spot.id] = spot.closeup
	backdrop = (room.get_node(^"%Backdrop") as Sprite2D).texture
	var kite: Node2D = room.get_node(^"%Kite")
	has_kite = (kite.get_parent() as Control).visible
	kite_position = (kite.get_parent() as Control).position + kite.position
	kite_scale = kite.scale.x
	var shadow: Node2D = room.get_node(^"%ChildShadow")
	shadow_position = shadow.position
	shadow_scale = shadow.scale.x
	room.free()
