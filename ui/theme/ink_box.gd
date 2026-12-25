@tool
class_name InkBox
extends StyleBox
## A piece of paper with an uneven, hand-inked outline, stretched to any size.
##
## StyleBoxTexture cannot do this: it has one texture and one colour, and it draws the edge at
## the texture's own size, while this lays a sheet, a repeated pattern and an outline in three
## colours over each other. As a StyleBox it is still set up in the theme and shown there.
##
## The drawings are white, so one pair of them serves every colour of paper and ink.
## Always set the content margins: a StyleBox written in a script has none of its own.

## The drawings are made twice as large as they appear, to stay sharp on phones.
const DRAWING_SCALE := 2.0
const SHADOW_OFFSET := Vector2(2, 5)

## The sheet. Without a drawing the whole rectangle is filled.
@export var fill: Texture2D:
	set(value):
		fill = value
		emit_changed()
@export var fill_color := Color.WHITE:
	set(value):
		fill_color = value
		emit_changed()
## Laid over the sheet in its own size, repeated: paper grain or cork.
@export var pattern: Texture2D:
	set(value):
		pattern = value
		emit_changed()
@export var outline: Texture2D:
	set(value):
		outline = value
		emit_changed()
@export var outline_color := Color.BLACK:
	set(value):
		outline_color = value
		emit_changed()
## A sheet that lies loosely on the board. Transparent for none.
@export var shadow_color := Color.TRANSPARENT:
	set(value):
		shadow_color = value
		emit_changed()
## Width of the edge that keeps its shape while the rest is stretched, in pixels.
@export_range(2.0, 30.0) var edge := 12.8:
	set(value):
		edge = value
		emit_changed()


func _draw(canvas_item: RID, rect: Rect2) -> void:
	if fill and shadow_color.a > 0.0:
		_draw_stretched(canvas_item, Rect2(rect.position + SHADOW_OFFSET, rect.size), fill, shadow_color)
	if fill:
		_draw_stretched(canvas_item, rect, fill, fill_color)
	else:
		RenderingServer.canvas_item_add_rect(canvas_item, rect, fill_color)
	if pattern:
		RenderingServer.canvas_item_add_texture_rect(
				canvas_item, rect.grow(-edge), pattern.get_rid(), true)
	if outline:
		_draw_stretched(canvas_item, rect, outline, outline_color)


## Corners keep their size, sides stretch along one axis, the middle along both.
func _draw_stretched(
		canvas_item: RID, rect: Rect2, drawing: Texture2D, color: Color) -> void:
	var from := _slices(Vector2.ZERO, drawing.get_size(), edge * DRAWING_SCALE)
	var to := _slices(rect.position, rect.size, edge)
	for row in 3:
		for column in 3:
			RenderingServer.canvas_item_add_texture_rect_region(
					canvas_item, _cell(to, column, row), drawing.get_rid(),
					_cell(from, column, row), color)


## The four lines, in both axes, that cut a rectangle into nine cells.
func _slices(start: Vector2, size: Vector2, width: float) -> PackedVector2Array:
	var corner := Vector2.ONE * width
	corner = corner.min(size / 2.0)
	return [start, start + corner, start + size - corner, start + size]


func _cell(slices: PackedVector2Array, column: int, row: int) -> Rect2:
	var top_left := Vector2(slices[column].x, slices[row].y)
	var bottom_right := Vector2(slices[column + 1].x, slices[row + 1].y)
	return Rect2(top_left, bottom_right - top_left)
