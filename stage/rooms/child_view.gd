class_name ChildView
extends Node2D
## The room as she saw it when she was small: crayon drawings over the real things, and the
## child herself. It is seen only while time is frozen, and it is the only thing that moves
## then. Every room has its own scene for it.
##
## Her game is in the GamePlayer: "start" is how it begins, and "step_1" and so on lead from
## one press to the next. "miss_1" is what happens when the first press goes wrong. Her sounds
## are in the same animations.

const _START := &"start"
const VANISH_SECONDS := 0.6
## How long she takes from any moment of a hold into what comes next.
const _HOLD_BLEND := 0.12
## Relief comes slower.
const _HELD_BLEND := 0.45

## Where she has to be held: "hold_" and "let_go_" with the id of the spot, the second one for
## letting go too early, and "held" for afterwards. What these move, her steps leave alone,
## except for the bubble she writes: there "held" is missing and the step takes over.
@export var hold_player: AnimationPlayer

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
	_show_end_of(_START)
	for step in steps_done:
		_show_end_of(StringName("step_%d" % (step + 1)))
	_drawing_player.play(&"appear")


## Everything fades together, however far the game has come.
func vanish() -> void:
	if not _is_here:
		return
	_is_here = false
	_fading = create_tween()
	_fading.tween_property(self, "modulate:a", 0.0, VANISH_SECONDS)
	_fading.tween_callback(hide)


## The player began to hold this spot.
func start_hold(spot_id: StringName) -> void:
	hold_player.play(StringName("hold_%s" % spot_id), _HOLD_BLEND)


## Too early: nothing is lost, she only has to start again.
func break_hold(spot_id: StringName) -> void:
	hold_player.play(StringName("let_go_%s" % spot_id), _HOLD_BLEND)


## Every step is shown, not just the last: each one moves only what it changes.
## Only the pictures: what she did before is not heard again.
func _show_end_of(id: StringName) -> void:
	if _game_player.has_animation(id):
		_game_player.play(id)
		_game_player.seek(_game_player.current_animation_length, true, true)


## Await it. Not every game has something for every id.
func play_step(id: StringName) -> void:
	if not _game_player.has_animation(id):
		return
	if hold_player != null:
		_end_hold()
	_game_player.play(id)
	await _game_player.animation_finished


func _end_hold() -> void:
	if hold_player.has_animation(&"held"):
		hold_player.play(&"held", _HELD_BLEND)
	else:
		hold_player.stop(true)
