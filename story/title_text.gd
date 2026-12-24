class_name TitleText
extends RefCounted
## Words of the title menu.

var heading: String
var wall_color: Color
var prompt: String
## Holds %s for the name of the chapter.
var continue_case: String
var open_first_case: String
## Replaces open_first_case when there is a saved case.
var open_new_case: String
var watch_animations: String


static func from_dict(data: Dictionary) -> TitleText:
	var title := TitleText.new()
	title.heading = data["heading"]
	title.wall_color = Color(data["wall_color"])
	title.prompt = data["prompt"]
	title.continue_case = data["continue"]
	title.open_first_case = data["open_first_case"]
	title.open_new_case = data["open_new_case"]
	title.watch_animations = data["watch_animations"]
	return title
