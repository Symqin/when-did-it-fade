@tool
class_name RoomGuide
extends Sprite2D
## A room behind the places, so that they can be judged in the editor. It is gone in the game.
##
## Only the name of the picture is in the scene: a texture there would be loaded in the game as
## well, and rooms are large. It is a tool script to show the picture in the editor.

@export_file("*.webp") var room: String:
	set(value):
		room = value
		if Engine.is_editor_hint():
			texture = load(room)


func _ready() -> void:
	if not Engine.is_editor_hint():
		queue_free()
