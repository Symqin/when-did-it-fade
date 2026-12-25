class_name StoryMenu
extends RefCounted
## A sentence with buttons, as written in the story files.

var text: String
var options: Array[MenuOption] = []


static func from_dict(data: Dictionary) -> StoryMenu:
	var menu := StoryMenu.new()
	menu.text = data["text"]
	menu.options = options_from(data["options"])
	return menu


static func options_from(items: Array) -> Array[MenuOption]:
	var list: Array[MenuOption] = []
	for item: Dictionary in items:
		var option := MenuOption.new(
				item["text"], StringName(item["value"]), item.get("primary", false))
		option.is_way_back = item.get("way_back", false)
		list.append(option)
	return list
