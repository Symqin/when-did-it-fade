class_name CorridorsText
extends RefCounted
## The way from each room to the next.

## Name of the room; see RoomPlan.
var room: StringName
var heading: String
var wall_color: Color
## In the order in which they are walked: one after each chapter but the last.
var corridors: Array[CorridorText] = []


static func from_dict(data: Dictionary) -> CorridorsText:
	var text := CorridorsText.new()
	text.room = StringName(data["room"])
	text.heading = data["heading"]
	text.wall_color = Color(data["wall_color"])
	for item: Dictionary in data["corridors"]:
		text.corridors.append(CorridorText.from_dict(item))
	return text
