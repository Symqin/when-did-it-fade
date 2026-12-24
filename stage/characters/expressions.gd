class_name Expressions
extends Resource
## The drawings of eyes and mouth for every mood of one character.

@export var eyes: Dictionary[StringName, Texture2D] = {}
@export var mouths: Dictionary[StringName, Texture2D] = {}


func has(mood: StringName) -> bool:
	return eyes.has(mood) and mouths.has(mood)
