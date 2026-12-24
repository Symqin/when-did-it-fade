extends Control
## Shows the suspects, the kite as it hangs in every room, and the pinned drawing.
##
## Press E to let everybody enter and to pin the drawing, T to talk, F to stop time gently.

## How fast time slows down and picks up again.
@export_range(1.0, 20.0, 0.5) var time_easing := 7.0

var _is_frozen := false
var _time_rate := 1.0

@onready var _suspects: Node2D = %Suspects
@onready var _windows: Node2D = %Windows
@onready var _drawing: PinnedDrawing = %PinnedDrawing


func _ready() -> void:
	_enter()


func _process(delta: float) -> void:
	var wanted := 0.0 if _is_frozen else 1.0
	_time_rate = lerpf(wanted, _time_rate, exp(-delta * time_easing))
	for suspect: SuspectFigure in _suspects.get_children():
		suspect.set_time_rate(_time_rate)
	for window in _windows.get_children():
		(window.get_node("Kite") as Kite).set_time_rate(_time_rate)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match (event as InputEventKey).keycode:
		KEY_E:
			_enter()
		KEY_T:
			for suspect: SuspectFigure in _suspects.get_children():
				suspect.is_talking = not suspect.is_talking
		KEY_F:
			_is_frozen = not _is_frozen


func _enter() -> void:
	for suspect: SuspectFigure in _suspects.get_children():
		suspect.enter()
	var smile := PackedVector2Array([Vector2(140, 90), Vector2(150, 97), Vector2(162, 88)])
	var eyes: Array[PackedVector2Array] = [[Vector2(143, 70)], [Vector2(160, 70)], smile]
	_drawing.pin(eyes)
