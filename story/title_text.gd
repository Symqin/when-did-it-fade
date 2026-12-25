class_name TitleText
extends RefCounted
## Words of the main menu.

var heading: String
var wall_color: Color
var prompt: String
var continue_case: String
var new_case: String
var load_case: String
var settings: String
var watch_animations: String
var quit: String
## Above the saved cases.
var load_question: String
## The same when every folder is full and a new case needs one of them.
var replace_question: String
## Asked before a new case replaces a saved one. Holds %d for the number of the case.
var start_over: StoryMenu


static func from_dict(data: Dictionary) -> TitleText:
	var title := TitleText.new()
	title.heading = data["heading"]
	title.wall_color = Color(data["wall_color"])
	title.prompt = data["prompt"]
	title.continue_case = data["continue"]
	title.new_case = data["new_case"]
	title.load_case = data["load_case"]
	title.settings = data["settings"]
	title.watch_animations = data["watch_animations"]
	title.quit = data["quit"]
	title.load_question = data["load_question"]
	title.replace_question = data["replace_question"]
	title.start_over = StoryMenu.from_dict(data["start_over"])
	return title
