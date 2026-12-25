class_name WidthLimit
extends MarginContainer
## Gives what is inside the width of the parent, but never more than `widest`.
##
## The limit is passed on to every container below, so that
## a label can be as wide as its text and still knows where to break the line.

@export_range(200.0, 4000.0) var widest := 4000.0


func _ready() -> void:
	(get_parent() as Control).resized.connect(_update)
	minimum_size_changed.connect(_shrink, CONNECT_DEFERRED)
	_update()


func _update() -> void:
	custom_maximum_size.x = minf(get_parent_area_size().x, widest)


## A paper that lies on the edge of the page grows with its words, but does not become
## smaller by itself. Without this it stays huge after a phone was turned while somebody spoke.
func _shrink() -> void:
	var lies_on_an_edge := not get_parent() is Container and anchor_top == anchor_bottom
	if lies_on_an_edge and size.y > get_combined_minimum_size().y:
		var edge := position.y + size.y
		size.y = 0.0
		position.y = edge - size.y
