class_name Voice
extends AudioStreamPlayer
## The short sounds a speaker makes before some lines: a laugh, a sigh, a "Hey".
##
## The story files say which line has one, under "reaction".

## The recording of each reaction. Several takes of one are a randomizer.
@export var reactions: Dictionary[StringName, AudioStream] = {}


func react(reaction: StringName) -> void:
	stream = reactions[reaction]
	play()
