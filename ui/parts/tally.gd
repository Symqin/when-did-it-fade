class_name Tally
extends Control
## A row of small pictures: as many as are needed, and those that are done lie on top.

## Width and height of one picture.
@export var mark_size := 28.0
## The place of a picture that is still missing.
@export var empty_mark: Texture2D:
	set(value):
		empty_mark = value
		if is_node_ready():
			_places.texture = value
@export var mark: Texture2D:
	set(value):
		mark = value
		if is_node_ready():
			_done.texture = value

@onready var _places: TextureRect = %Places
@onready var _done: TextureRect = %Done


func _ready() -> void:
	_places.texture = empty_mark
	_done.texture = mark


func show_count(done: int, needed: int) -> void:
	custom_minimum_size = Vector2(mark_size * needed, mark_size)
	_lay_out(_places, needed)
	_lay_out(_done, done)


## A tile is as large as its drawing, so the row is laid out in that size and then scaled.
func _lay_out(row: TextureRect, count: int) -> void:
	var tile := row.texture.get_size()
	row.scale = Vector2.ONE * mark_size / tile
	row.size = Vector2(tile.x * count, tile.y)
