class_name EndingPage
extends RefCounted
## The last page of the case file, after any of the endings.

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


## The same page with this hour wherever a field leaves room for it.
func with_hour(hour: String) -> EndingPage:
	var page := EndingPage.new()
	page.heading = heading
	page.stamp = stamp
	page.menu = menu
	for field in fields:
		page.fields[field] = tr(fields[field]).replace("%s", hour)
	return page
