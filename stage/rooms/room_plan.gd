class_name RoomPlan
extends RefCounted
## Where things are in a room, read from its scene without showing it.
##
## The story takes the areas of its spots from here, and photos what they show. Pictures are
## only named here and loaded when they are seen, or all rooms would fill the memory of a phone.

const SCENES: Dictionary[StringName, String] = {
	&"room_childhood": "res://stage/rooms/childhood_room.tscn",
	&"room_kitchen": "res://stage/rooms/kitchen_room.tscn",
	&"room_classroom": "res://stage/rooms/classroom_room.tscn",
	&"room_hall": "res://stage/rooms/hall_room.tscn",
	&"room_station": "res://stage/rooms/station_room.tscn",
	&"room_office": "res://stage/rooms/office_room.tscn",
	&"room_present": "res://stage/rooms/present_room.tscn",
	&"room_corridor": "res://stage/rooms/corridor_room.tscn",
}

static var _plans: Dictionary[StringName, RoomPlan] = {}

## Area of each spot in room units, by the id of the spot.
var spot_areas: Dictionary[StringName, Rect2] = {}
## Ids that more than one spot of the room has.
var repeated_ids: Array[StringName] = []
var backdrop: Texture2D:
	get:
		return load(_backdrop_path)
## Files of the drawings that photos show in place of the room, by the id of the spot.
var closeups: Dictionary[StringName, String] = {}

var _backdrop_path: String


## An unknown room has an empty plan; the StoryValidator reports it.
static func of(room: StringName) -> RoomPlan:
	if not _plans.has(room):
		var plan := RoomPlan.new()
		if SCENES.has(room):
			plan._read((load(SCENES[room]) as PackedScene).instantiate())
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
			closeups[spot.id] = spot.closeup.resource_path
	_backdrop_path = (room.get_node(^"%Backdrop") as Sprite2D).texture.resource_path
	room.free()
