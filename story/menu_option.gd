class_name MenuOption
extends RefCounted
## One button in a menu.

var text: String
var value: StringName
## The button most players want; drawn stronger.
var is_primary: bool


func _init(p_text: String, p_value: StringName, p_is_primary := false) -> void:
	text = p_text
	value = p_value
	is_primary = p_is_primary
