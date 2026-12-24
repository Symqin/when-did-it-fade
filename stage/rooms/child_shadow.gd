class_name ChildShadow
extends Node2D
## The small shadow that is seen only while time is frozen. Its origin is the top left
## corner of the drawing; in every room it has its own place and size.

@onready var _player: AnimationPlayer = $AnimationPlayer


func appear() -> void:
	show()
	_player.play(&"appear")
