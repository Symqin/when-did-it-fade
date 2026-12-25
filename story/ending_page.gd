class_name EndingPage
extends RefCounted
## The last page of the case file, after either ending.

var heading: String
var stamp: String
## What stands in the form, by the name of the field.
var fields: Dictionary[String, String] = {}
var menu: StoryMenu


static func from_dict(data: Dictionary) -> EndingPage:
	var page := EndingPage.new()
	page.heading = data["heading"]
	page.stamp = data["stamp"]
	page.fields.assign(data["fields"])
	page.menu = StoryMenu.from_dict(data["menu"])
	return page
