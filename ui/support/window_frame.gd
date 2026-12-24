class_name WindowFrame
extends Node
## Opens the game maximised on a desktop and keeps the window from becoming too small.
##
## The project setting for a maximised window would also win over --resolution, which the
## tests use to look at the game in the shape of a phone. A window that was given a size
## keeps it and may become as small as a phone.

const START_WIDTH := "display/window/size/window_width_override"
const START_HEIGHT := "display/window/size/window_height_override"

## In pixels.
@export var smallest_size := Vector2i(960, 600)


func _ready() -> void:
	if OS.has_feature("mobile") or OS.has_feature("web") or Engine.is_embedded_in_editor():
		return
	var start_size := Vector2i(
			ProjectSettings.get_setting(START_WIDTH), ProjectSettings.get_setting(START_HEIGHT))
	if get_window().size == start_size and DisplayServer.get_name() != "headless":
		get_window().min_size = smallest_size
		get_window().mode = Window.MODE_MAXIMIZED
