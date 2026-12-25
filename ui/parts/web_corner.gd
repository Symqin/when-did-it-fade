class_name WebCorner
extends Control
## Keeps the corner free where the page of itch.io lays its own button over the game.


func _ready() -> void:
	visible = OS.has_feature("web")
