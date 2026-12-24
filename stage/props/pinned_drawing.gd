class_name PinnedDrawing
extends Node2D
## The child's drawing on the board, with the face that the player drew, under a red pin.

## One pencil line; its colour and width are set in this scene.
@export var pencil_stroke: PackedScene

@onready var _strokes: Node2D = %Strokes
@onready var _animations: AnimationPlayer = %AnimationPlayer


## Shows the drawing with these lines, given in the units of the drawing (300 x 210).
func pin(strokes: Array[PackedVector2Array]) -> void:
	for old in _strokes.get_children():
		old.queue_free()
	for stroke in strokes:
		if not stroke.is_empty():
			_add_stroke(stroke)
	show()
	_animations.stop()
	_animations.play(&"arrive")
	_animations.advance(0.0)


func _add_stroke(stroke: PackedVector2Array) -> void:
	var line: Line2D = pencil_stroke.instantiate()
	line.points = stroke
	if stroke.size() == 1:
		# A line needs two points; its round ends turn this into a dot.
		line.add_point(stroke[0] + Vector2(0.1, 0.0))
	_strokes.add_child(line)
