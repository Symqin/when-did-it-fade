class_name ShadowSpot
extends RefCounted
## The child who can only be seen, and photographed, while time is frozen.

var id: StringName
var label: String
## The clickable area in room units. Like the place, it comes from the scene of the room.
var area: Rect2
## What a photo of her shows. Every room needs one.
var closeup_path: String
var lines: Array[DialogueLine]


static func from_dict(data: Dictionary, plan: RoomPlan) -> ShadowSpot:
	var shadow := ShadowSpot.new()
	shadow.id = StringName(data["id"])
	shadow.label = data["label"]
	shadow.area = plan.area_of(shadow.id)
	shadow.closeup_path = plan.closeups.get(shadow.id, "")
	shadow.lines = DialogueLine.list_from(data["lines"])
	return shadow


## The clickable area, in the form the stage understands.
func as_spot() -> Spot:
	var spot := Spot.new()
	spot.id = id
	spot.label = label
	spot.area = area
	return spot
