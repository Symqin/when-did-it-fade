class_name GamepadLaterRoomsTest
extends GamepadTest
## The rest of the rooms, and everything that asks for one thing only.


func _init() -> void:
	_rooms = range(4, _story.chapters.size())
