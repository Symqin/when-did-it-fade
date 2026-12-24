class_name AnimationViewerText
extends RefCounted
## Words of the screen that shows what the characters can do.

var heading: String
var actions: Array[MenuOption] = []
var slow_motion: String
var normal_speed: String
var back: String


static func from_dict(data: Dictionary) -> AnimationViewerText:
	var viewer := AnimationViewerText.new()
	viewer.heading = data["heading"]
	viewer.actions = StoryMenu.options_from(data["actions"])
	viewer.slow_motion = data["slow_motion"]
	viewer.normal_speed = data["normal_speed"]
	viewer.back = data["back"]
	return viewer
