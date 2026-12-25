class_name Cutscene
extends Control
## A short scene without words, 640 x 400 units like a room. Every cutscene is a scene of its
## own; everything that happens in it, sounds included, is its animation "play".

## Not when it is taken away before its end; then nobody goes on.
signal finished

## The last picture stays until the next room is shown, so that nothing flashes in between.
@export var stays_at_the_end := false

@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_player.animation_finished.connect(finished.emit.unbind(1))
	_player.play(&"play")


func skip() -> void:
	_player.seek(_player.current_animation_length, true)
	_player.stop(true)
	finished.emit()
