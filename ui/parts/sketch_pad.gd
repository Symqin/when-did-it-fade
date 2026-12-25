class_name SketchPad
extends AspectRatioContainer
## A child's drawing with an empty face, and the red lines the player draws on it.

signal strokes_changed

## A stroke gets a new point when the pencil moved this far.
const STEP := 0.7
const LEFT_EYE: PackedVector2Array = [Vector2(143, 70), Vector2(143, 75)]
const RIGHT_EYE: PackedVector2Array = [Vector2(168, 70), Vector2(168, 75)]
const MOUTH: PackedVector2Array = [
	Vector2(144, 90), Vector2(149, 93.2), Vector2(154, 95), Vector2(159, 94.8),
	Vector2(164, 92.8), Vector2(169, 89),
]

## The drawing's own units; strokes are kept in them.
@export var units := Vector2(300, 210)
@export var stroke_scene: PackedScene

var strokes: Array[PackedVector2Array] = []

var _is_drawing := false

@onready var _paper: Control = %Paper
@onready var _drawing: Node2D = %Drawing
@onready var _lines: Node2D = %Lines


func _ready() -> void:
	_paper.gui_input.connect(_on_paper_input)
	_paper.resized.connect(_fit_drawing)
	visibility_changed.connect(_lift_pencil)
	_fit_drawing()


func clear() -> void:
	show_strokes([])


func undo() -> void:
	show_strokes(strokes.slice(0, -1))


func draw_small_smile() -> void:
	Sound.play(Sound.Effect.PENCIL)
	show_strokes([LEFT_EYE, RIGHT_EYE, MOUTH])


func show_strokes(new_strokes: Array[PackedVector2Array]) -> void:
	_is_drawing = false
	strokes.clear()
	for line in _lines.get_children():
		_lines.remove_child(line)
		line.queue_free()
	for stroke in new_strokes:
		_add_stroke(stroke)
	strokes_changed.emit()


func _on_paper_input(event: InputEvent) -> void:
	# Touches arrive as mouse events too.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_is_drawing = event.pressed
		if _is_drawing:
			Sound.play(Sound.Effect.PENCIL)
			_add_stroke([_to_units(event.position)])
			strokes_changed.emit()
		_paper.accept_event()
	elif event is InputEventMouseMotion and _is_drawing:
		_continue_stroke(_to_units(event.position))
		_paper.accept_event()


## Whoever comes back from the settings starts a new line.
func _lift_pencil() -> void:
	_is_drawing = false


func _add_stroke(points: PackedVector2Array) -> void:
	strokes.append(points)
	var line: Line2D = stroke_scene.instantiate()
	# A Line2D needs two points; two in the same place make a dot of its round ends.
	line.points = points if points.size() > 1 else points + points
	_lines.add_child(line)


func _continue_stroke(point: Vector2) -> void:
	var stroke := strokes[-1]
	if stroke[-1].distance_to(point) < STEP:
		return
	stroke.append(point)
	strokes[-1] = stroke
	(_lines.get_child(-1) as Line2D).points = stroke


func _fit_drawing() -> void:
	_drawing.scale = _paper.size / units


func _to_units(point: Vector2) -> Vector2:
	return (point / _paper.size * units).clamp(Vector2.ZERO, units)
