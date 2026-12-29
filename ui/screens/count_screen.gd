class_name CountScreen
extends OverlayScreen
## Eyes closed, face to the wall. The chalk numbers of all rooms come back, stop at seven, and
## wait. How they appear and sound is in the AnimationPlayer: "count_to_seven", then "count_8"
## to "count_10". The button is hidden there while a number is written.

const _FIRST := 8

var _text: CountText
## How many of the last numbers the player has said.
var _said := 0

@onready var _next: Button = %Next
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_next.pressed.connect(_on_next_pressed)
	_player.animation_finished.connect(_on_animation_finished)
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()


func fill(text: CountText) -> void:
	_text = text
	_said = 0
	_next.disabled = true
	_name_next()
	_player.play(&"count_to_seven")
	_player.advance(0.0)


## Called by the animations.
func write_with_chalk() -> void:
	Sound.play(Sound.Effect.CHALK)


func write_firmly() -> void:
	Sound.play(Sound.Effect.FIRM_CHALK)


## Nobody counts while the settings lie over the wall.
func _on_visibility_changed() -> void:
	_player.speed_scale = 1.0 if is_visible_in_tree() else 0.0


func _on_next_pressed() -> void:
	_next.disabled = true
	if _said == _text.numbers.size():
		closed.emit()
		return
	_player.play(StringName("count_%d" % (_FIRST + _said)))
	_said += 1
	_player.advance(0.0)
	_name_next()


func _name_next() -> void:
	_next.text = _text.ready if _said == _text.numbers.size() else _text.numbers[_said]


func _on_animation_finished(_animation: StringName) -> void:
	_next.disabled = false
	KeyboardFocus.give(_next)
