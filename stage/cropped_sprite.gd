class_name CroppedSprite
extends Sprite2D
## A drawing in a photo: it shows only the part of itself that lies inside the photo.
##
## Photos hang at an angle, and a clipping Control can only cut along the screen; so the
## picture itself is cut. In the scene it is placed whole, in room units.

@onready var _place := position
@onready var _drawing_scale := scale


## Region is the part of the room in the photo. Place and size can differ from room to room.
func show_part(region: Rect2, place := _place, size := 1.0) -> void:
	scale = _drawing_scale * size
	var covered := Rect2(place + offset * scale, texture.get_size() * scale)
	var seen := covered.intersection(region)
	visible = seen.has_area()
	region_enabled = true
	region_rect = Rect2((seen.position - covered.position) / scale, seen.size / scale)
	position = seen.position - offset * scale
