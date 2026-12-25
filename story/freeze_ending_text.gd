class_name FreezeEndingText
extends RefCounted
## Words of the ending in which the detectives go back to the first room.

var wall_color: Color
var decision: Array[DialogueLine] = []
var card_first_room_again: CardText
var first_room_again: Array[DialogueLine] = []
var card_case_reopened: CardText
var page: EndingPage


static func from_dict(data: Dictionary) -> FreezeEndingText:
	var ending := FreezeEndingText.new()
	ending.wall_color = Color(data["wall_color"])
	ending.decision = DialogueLine.list_from(data["decision"])
	ending.card_first_room_again = CardText.from_dict(data["card_first_room_again"])
	ending.first_room_again = DialogueLine.list_from(data["first_room_again"])
	ending.card_case_reopened = CardText.from_dict(data["card_case_reopened"])
	ending.page = EndingPage.from_dict(data["page"])
	return ending
