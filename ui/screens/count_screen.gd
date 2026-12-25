class_name CountScreen
extends OverlayScreen
## Eyes closed, face to the wall. The chalk numbers of all rooms come back, stop at seven, and
## wait. How they appear is in the AnimationPlayer: "count_to_seven", then "count_8" to
## "count_10".

const _FIRST := 8

var _text: CountText
## How many of the last numbers the player has said.
var _said := 0

@onready var _next: Button = %Next
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_next.pressed.connect(_on_next_pressed)
	_player.animation_finished.connect(_on_animation_finished)


func fill(text: CountText) -> void:
	_text = text
	_said = 0
	_player.play(&"count_to_seven")


func _on_next_pressed() -> void:
	_next.disabled = true
	if _said == _text.numbers.size():
		closed.emit()
		return
	_player.play(StringName("count_%d" % (_FIRST + _said)))
	_said += 1


func _on_animation_finished(_animation: StringName) -> void:
	_next.text = _text.ready if _said == _text.numbers.size() else _text.numbers[_said]
	_next.disabled = false
	KeyboardFocus.give(_next)
