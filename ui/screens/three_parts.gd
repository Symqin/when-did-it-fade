class_name ThreeParts
extends BoxContainer
## Head, middle and foot below each other on an upright phone. Elsewhere the middle has the
## whole height, and head and foot share a column on its right.

@export var head: BoxContainer
@export var middle: Control
@export var foot: BoxContainer
## Width of the column with head and foot.
@export_range(200.0, 800.0) var side_column_width := 424.0


func apply_layout(layout: ScreenLayout) -> void:
	vertical = not layout.has_side_column
	foot.reparent(head if layout.has_side_column else self as Node, false)
	move_child(middle, 0 if layout.has_side_column else 1)
	head.custom_minimum_size.x = side_column_width if layout.has_side_column else 0.0
	head.custom_maximum_size.x = side_column_width if layout.has_side_column else -1.0
