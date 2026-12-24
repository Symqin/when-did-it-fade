@tool
class_name RuledBox
extends StyleBox
## The lines of an index card: pale blue ones under the text, and perhaps a red one on top.
##
## It is a style and not a picture, because the distance of the lines must equal the height
## of a line of text, which each layout's theme sets. Fills whatever height the label has.

const RULE_COLOR := Color("bccfd6")
const RULE_WIDTH := 1.5
const TOP_COLOR := Color("d9897d")
const TOP_WIDTH := 2.0
## Where the blue line lies inside a line of text; 1 is the bottom.
const RULE_POSITION := 0.9

@export var has_top_line := false:
	set(value):
		has_top_line = value
		emit_changed()
## Distance between two lines in pixels.
@export var line_height := 32.0:
	set(value):
		line_height = value
		emit_changed()


func _draw(canvas_item: RID, rect: Rect2) -> void:
	if has_top_line:
		RenderingServer.canvas_item_add_rect(
				canvas_item, Rect2(rect.position, Vector2(rect.size.x, TOP_WIDTH)), TOP_COLOR)
	for line in int(rect.size.y / line_height):
		var y := rect.position.y + (line + RULE_POSITION) * line_height
		RenderingServer.canvas_item_add_rect(
				canvas_item, Rect2(rect.position.x, y, rect.size.x, RULE_WIDTH), RULE_COLOR)
