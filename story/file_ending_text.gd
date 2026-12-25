class_name FileEndingText
extends RefCounted
## Words of the ending in which an hour is filed although it is not true.

## Name of the room in which it happens; see RoomPlan.
var room: StringName
var decision: Array[DialogueLine] = []
## Its title leaves room for the hour.
var card_filed: CardText
var alone: Array[DialogueLine] = []
var camera: PromptedSpot
var camera_found: Array[DialogueLine] = []
## Seen on the way back to the report.
var card_torn: CardText
var page: EndingPage


static func from_dict(data: Dictionary) -> FileEndingText:
	var ending := FileEndingText.new()
	ending.room = StringName(data["room"])
	ending.decision = DialogueLine.list_from(data["decision"])
	ending.card_filed = CardText.from_dict(data["card_filed"])
	ending.alone = DialogueLine.list_from(data["alone"])
	ending.camera = PromptedSpot.from_dict(data["camera"], RoomPlan.of(ending.room))
	ending.camera_found = DialogueLine.list_from(data["camera_found"])
	ending.card_torn = CardText.from_dict(data["card_torn"])
	ending.page = EndingPage.from_dict(data["page"])
	return ending
