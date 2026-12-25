class_name CloseEndingText
extends RefCounted
## Words of the ending in which the case is closed and the curtain opened.

## Name of the room in which it happens; see RoomPlan.
var room: StringName
var heading: String
var wall_color: Color
var decision: Array[DialogueLine] = []
var curtain: PromptedSpot
var curtain_open: Array[DialogueLine] = []
var pencil: PromptedSpot
var floor_drawing: PromptedSpot
var phone: PhoneText
var string: PromptedSpot
var card_none_recorded: CardText
var page: EndingPage


static func from_dict(data: Dictionary) -> CloseEndingText:
	var ending := CloseEndingText.new()
	ending.room = StringName(data["room"])
	var plan := RoomPlan.of(ending.room)
	ending.heading = data["heading"]
	ending.wall_color = Color(data["wall_color"])
	ending.decision = DialogueLine.list_from(data["decision"])
	ending.curtain = PromptedSpot.from_dict(data["curtain"], plan)
	ending.curtain_open = DialogueLine.list_from(data["curtain_open"])
	ending.pencil = PromptedSpot.from_dict(data["pencil"], plan)
	ending.floor_drawing = PromptedSpot.from_dict(data["floor_drawing"], plan)
	ending.phone = PhoneText.from_dict(data["phone"])
	ending.string = PromptedSpot.from_dict(data["string"], plan)
	ending.card_none_recorded = CardText.from_dict(data["card_none_recorded"])
	ending.page = EndingPage.from_dict(data["page"])
	return ending
