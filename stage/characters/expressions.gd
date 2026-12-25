class_name Expressions
extends Resource
## The drawings of eyes and mouth for every mood of one character.

@export var eyes: Dictionary[StringName, Texture2D] = {}
## The eyes when a feeling has just come up, squeezed shut for instance. A mood may do without.
@export var peak_eyes: Dictionary[StringName, Texture2D] = {}
## The eyes in the middle of a blink. A mood whose eyes are closed anyway does without, and
## does not blink.
@export var closed_eyes: Dictionary[StringName, Texture2D] = {}
@export var mouths: Dictionary[StringName, Texture2D] = {}
## The other shape of each mouth; talking goes back and forth between the two.
@export var talking_mouths: Dictionary[StringName, Texture2D] = {}


func has(mood: StringName) -> bool:
	return eyes.has(mood) and mouths.has(mood) and talking_mouths.has(mood)
