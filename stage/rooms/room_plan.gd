class_name RoomPlan
extends RefCounted
## Where things are in a room, read from its scene without showing it.
##
## The story takes the areas of its spots from here, and photos what they show. Pictures are
## only named here and loaded when they are seen, or all rooms would fill the memory of a phone.
##
## Opening every room takes seconds. So the finished game reads all plans from FILE, which is
## written by itself whenever the game or its tests run from the editor.

const FILE := "res://stage/rooms/room_plans.json"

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
	if _plans.is_empty() and not OS.has_feature("editor"):
		_read_file()
	if not _plans.has(room):
		var plan := RoomPlan.new()
		if SCENES.has(room):
			plan._read((load(SCENES[room]) as PackedScene).instantiate())
		_plans[room] = plan
	return _plans[room]


## Keeps FILE the same as the scenes. Only where the project can be written.
static func refresh_file() -> void:
	var data := {}
	for room in SCENES:
		data[room] = of(room)._to_dict()
	var text := JSON.stringify(data, "\t") + "\n"
	if text != FileAccess.get_file_as_string(FILE):
		var file := FileAccess.open(FILE, FileAccess.WRITE)
		file.store_string(text)


static func _read_file() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	for room: String in data:
		_plans[StringName(room)] = _from_dict(data[room])


static func _from_dict(data: Dictionary) -> RoomPlan:
	var plan := RoomPlan.new()
	plan._backdrop_path = data["backdrop"]
	for id: String in data["spots"]:
		var area: Array = data["spots"][id]
		plan.spot_areas[StringName(id)] = Rect2(area[0], area[1], area[2], area[3])
	for id: String in data["closeups"]:
		plan.closeups[StringName(id)] = data["closeups"][id]
	return plan


func _to_dict() -> Dictionary:
	var spots := {}
	for id in spot_areas:
		var area := spot_areas[id]
		spots[id] = [area.position.x, area.position.y, area.size.x, area.size.y]
	return { "backdrop": _backdrop_path, "spots": spots, "closeups": closeups }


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
