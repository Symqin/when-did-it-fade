class_name EndingPage
extends RefCounted
## The last page of the case file, after any of the endings.

var heading: String
var stamp: String
## What stands in the form, by the name of the field.
var fields: Dictionary[String, String] = {}
var menu: StoryMenu
## Asks the player to fill in the last field. Null when the page fills itself in.
var last_line: StoryMenu
## Stands wherever a field has room for it.
var hour := ""


static func from_dict(data: Dictionary) -> EndingPage:
	var page := EndingPage.new()
	page.heading = data["heading"]
	page.stamp = data["stamp"]
	page.fields.assign(data["fields"])
	page.menu = StoryMenu.from_dict(data["menu"])
	if data.has("last_line"):
		page.last_line = StoryMenu.from_dict(data["last_line"])
	return page


## The same page with this hour in it.
func with_hour(p_hour: String) -> EndingPage:
	var page := EndingPage.new()
	page.heading = heading
	page.stamp = stamp
	page.fields = fields
	page.menu = menu
	page.last_line = last_line
	page.hour = p_hour
	return page


## What stands in this field, in the language of the moment.
func value_of(field: String) -> String:
	return tr(fields[field]).replace("%s", hour)
