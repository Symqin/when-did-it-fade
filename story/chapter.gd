class_name Chapter
extends RefCounted
## Everything that happens in one room.

var id: StringName
## "Chapter 1: Childhood room"
var title: String
## Name of the room; see RoomPlan.
var room: StringName
## Colour behind the picture while this chapter plays.
var wall_color: Color
var intro: Array[DialogueLine]
var spots: Array[Spot] = []
var shadow: ShadowSpot
## Said when all photos of the room are taken.
var photos_done: Array[DialogueLine]
var board: Array[BoardQuestion] = []
var suspects: Array[Suspect] = []
## Id of the spot that shows a clock, and its time. Empty when the room has none.
var clock_spot: StringName
var clock_time: String


static func from_dict(data: Dictionary) -> Chapter:
	var chapter := Chapter.new()
	chapter.id = StringName(data["id"])
	chapter.title = data["title"]
	chapter.room = StringName(data["room"])
	chapter.wall_color = Color(data["wall_color"])
	chapter.intro = DialogueLine.list_from(data["intro"])
	var plan := RoomPlan.of(chapter.room)
	for item: Dictionary in data["spots"]:
		chapter.spots.append(Spot.from_dict(item, plan))
	chapter.shadow = ShadowSpot.from_dict(data["shadow"], plan)
	chapter.photos_done = DialogueLine.list_from(data["photos_done"])
	for item: Dictionary in data["board"]:
		chapter.board.append(BoardQuestion.from_dict(item))
	for item: Dictionary in data["suspects"]:
		chapter.suspects.append(Suspect.from_dict(item))
	var clock: Dictionary = data.get("clock", {})
	chapter.clock_spot = StringName(clock.get("spot", ""))
	chapter.clock_time = clock.get("time", "")
	return chapter


## "Childhood room"
func short_title() -> String:
	return title.get_slice(": ", 1)


## "Chapter 1"
func number_title() -> String:
	return title.get_slice(": ", 0)


## Ids of all photos this chapter asks for, the shadow included.
func photo_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for spot in spots:
		ids.append(spot.id)
	ids.append(shadow.id)
	return ids


func find_spot(spot_id: StringName) -> Spot:
	for spot in spots:
		if spot.id == spot_id:
			return spot
	return null
