class_name CorridorRoom
extends Room
## The corridor between two rooms. Each time there is one more door behind the detectives,
## the light is a little weaker, and their shadows on the wall are closer together.
##
## How it looks after each chapter is the animation "progress": the key at second 3 is the
## third corridor.

## How near the shadows come to each other; at 0.5 they are one. The animation sets it.
@export_range(-0.5, 0.5, 0.01) var closeness := 0.0

var _people: Cast

@onready var _progress_player: AnimationPlayer = %ProgressPlayer
@onready var _photographer: WallShadow = %PhotographerShadow
@onready var _archivist: WallShadow = %ArchivistShadow


func _process(_delta: float) -> void:
	if not _people:
		return
	var photographer := _people.find(_photographer.caster_id)
	var archivist := _people.find(_archivist.caster_id)
	_photographer.follow(photographer, archivist, closeness)
	_archivist.follow(archivist, photographer, closeness)


func receive_people(people: Cast) -> void:
	_people = people


## number: 1 for the corridor after the first chapter.
func show_progress(number: int) -> void:
	_progress_player.play(&"progress")
	_progress_player.seek(number, true)
	_progress_player.pause()
