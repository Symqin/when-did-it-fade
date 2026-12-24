class_name WidthLimit
extends MarginContainer
## Gives what is inside the width of the parent, but never more than `widest`.
##
## The limit is passed on to every container below, so that
## a label can be as wide as its text and still knows where to break the line.

@export_range(200.0, 4000.0) var widest := 4000.0


func _ready() -> void:
	(get_parent() as Control).resized.connect(_update)
	_update()


func _update() -> void:
	custom_maximum_size.x = minf(get_parent_area_size().x, widest)
