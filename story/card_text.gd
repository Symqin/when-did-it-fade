class_name CardText
extends RefCounted
## The words on a dark card between two scenes.

var title: String
var subtitle: String


static func from_dict(data: Dictionary) -> CardText:
	var card := CardText.new()
	card.title = data["title"]
	card.subtitle = data["subtitle"]
	return card
