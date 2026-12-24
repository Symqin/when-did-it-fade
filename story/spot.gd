class_name Spot
extends RefCounted
## Something in a room that can be photographed or examined.

var id: StringName
var label: String
## Clickable area in room units (a room is 640 x 400). It comes from the scene of the room.
var area: Rect2
var photographer_line: String
var archivist_line: String


static func from_dict(data: Dictionary, plan: RoomPlan) -> Spot:
	var spot := Spot.new()
	spot.id = StringName(data["id"])
	spot.label = data["label"]
	spot.area = plan.area_of(spot.id)
	spot.photographer_line = data.get("photographer", "")
	spot.archivist_line = data.get("archivist", "")
	return spot
