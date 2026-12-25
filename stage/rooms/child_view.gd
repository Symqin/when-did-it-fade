class_name ChildView
extends Node2D
## The room as she saw it when she was small: crayon drawings over the real things, and the
## child herself. It is seen only while time is frozen, and it is the only thing that moves
## then. Every room has its own scene for it.
##
## Her game is in the GamePlayer: "start" is how it begins, and "step_1" and so on lead from
## one press to the next.

const _START := &"start"
const VANISH_SECONDS := 0.6

## False as soon as she begins to disappear.
var _is_here := false
var _fading: Tween

## Draws everything into the room, or takes it away again.
@onready var _drawing_player: AnimationPlayer = %DrawingPlayer
@onready var _game_player: AnimationPlayer = %GamePlayer


func _ready() -> void:
	hide()


func appear(steps_done: int) -> void:
	if _is_here:
		return
	_is_here = true
	if _fading:
		_fading.kill()
	modulate.a = 1.0
	show()
	var reached := _START if steps_done == 0 else StringName("step_%d" % steps_done)
	if _game_player.has_animation(reached):
		_game_player.play(reached)
		_game_player.seek(_game_player.current_animation_length, true)
	_drawing_player.play(&"appear")


## Everything fades together, however far the game has come.
func vanish() -> void:
	if not _is_here:
		return
	_is_here = false
	_fading = create_tween()
	_fading.tween_property(self, "modulate:a", 0.0, VANISH_SECONDS)
	_fading.tween_callback(hide)


## Await it.
func play_step(id: StringName) -> void:
	_game_player.play(id)
	await _game_player.animation_finished
