class_name CloseEndingText
extends RefCounted
## Words of the ending in which somebody counts to the end.

## Name of the room in which it happens; see RoomPlan.
var room: StringName
var heading: String
var wall_color: Color
var decision: Array[DialogueLine] = []
var wardrobe: PromptedSpot
## The wardrobe once more, after the count.
var hiding_place: PromptedSpot
var count: CountText
## Said when the doors are open.
var found: Array[DialogueLine] = []
var curtain: PromptedSpot
var curtain_open: Array[DialogueLine] = []
var pencil: PromptedSpot
var floor_drawing: PromptedSpot
var phone: PhoneText
var page: EndingPage

## Value of the choice in the last corridor to what she says about that door now.
var _last_door: Dictionary[StringName, Array] = {}


static func from_dict(data: Dictionary) -> CloseEndingText:
	var ending := CloseEndingText.new()
	ending.room = StringName(data["room"])
	var plan := RoomPlan.of(ending.room)
	ending.heading = data["heading"]
	ending.wall_color = Color(data["wall_color"])
	ending.decision = DialogueLine.list_from(data["decision"])
	ending.wardrobe = PromptedSpot.from_dict(data["wardrobe"], plan)
	ending.hiding_place = PromptedSpot.from_dict(data["hiding_place"], plan)
	var last_door: Dictionary = data["last_door"]
	for choice: String in last_door:
		ending._last_door[StringName(choice)] = DialogueLine.list_from(last_door[choice])
	ending.count = CountText.from_dict(data["count"])
	ending.found = DialogueLine.list_from(data["found"])
	ending.curtain = PromptedSpot.from_dict(data["curtain"], plan)
	ending.curtain_open = DialogueLine.list_from(data["curtain_open"])
	ending.pencil = PromptedSpot.from_dict(data["pencil"], plan)
	ending.floor_drawing = PromptedSpot.from_dict(data["floor_drawing"], plan)
	ending.phone = PhoneText.from_dict(data["phone"])
	ending.page = EndingPage.from_dict(data["page"])
	return ending


## Empty when nothing is known about that choice.
func lines_about_door(choice: StringName) -> Array[DialogueLine]:
	var none: Array[DialogueLine] = []
	return _last_door.get(choice, none)
