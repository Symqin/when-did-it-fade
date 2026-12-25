class_name CorridorRoom
extends Room
## The corridor between two rooms. Each time there is one more door behind the detectives,
## the light is a little weaker, and their shadows on the wall are closer together.
##
## How it looks after each chapter is the animation "progress": the key at second 3 is the
## third corridor.

@onready var _progress_player: AnimationPlayer = %ProgressPlayer


## number: 1 for the corridor after the first chapter.
func show_progress(number: int) -> void:
	_progress_player.play(&"progress")
	_progress_player.seek(number, true)
	_progress_player.pause()
