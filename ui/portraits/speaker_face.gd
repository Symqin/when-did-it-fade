class_name SpeakerFace
extends AspectRatioContainer
## The face of one speaker. The drawings lie in View, which shows only the part inside it.

## The drawing for every mood. Empty for somebody who has only one face.
@export var moods: Dictionary[StringName, Texture2D] = {}


func show_mood(mood: StringName) -> void:
	if moods.has(mood):
		(%Drawing as TextureRect).texture = moods[mood]
	elif not moods.is_empty():
		push_warning("%s has no mood '%s'" % [name, mood])
