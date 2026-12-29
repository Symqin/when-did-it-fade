class_name PhotoPrint
extends Control
## The photo that was just taken, seen for a moment like a print in the hand. It lies in the
## corner of the picture next to the photo counter and slides over to it. Nothing waits for it,
## and presses go through it.

## What it lies on.
@export var picture: Control
## Knows where the photos are counted.
@export var investigation: InvestigationPanel
## Its height, as a part of the height of the picture.
@export_range(0.1, 0.6, 0.01) var share_of_picture := 0.29
## Between the print and the edge of the picture.
@export_range(0.0, 100.0, 1.0) var margin := 16.0
@export_range(0.0, 3.0, 0.01, "suffix:s") var appear_seconds := 0.16
@export_range(0.0, 3.0, 0.01, "suffix:s") var seen_seconds := 0.44
@export_range(0.0, 3.0, 0.01, "suffix:s") var slide_seconds := 0.4
## It is this small when it reaches the counter.
@export_range(0.05, 1.0, 0.05) var last_size := 0.3

var _moving: Tween
## Below each other the picture is small and the words lie between it and the counter.
var _has_place := true

@onready var _card: PhotoCard = %Card


func apply_layout(layout: ScreenLayout) -> void:
	_has_place = not layout.is_stacked


func show_photo(photo: Photo) -> void:
	if not _has_place:
		return
	var paper := picture.get_global_rect()
	var counter := investigation.photo_counter().get_global_rect()
	if _moving:
		_moving.kill()
	_card.show_photo(photo, false)
	var full := Vector2.ONE * paper.size.y * share_of_picture / size.y
	var room_left := paper.grow(-margin)
	room_left.size -= size * full
	var corner := counter.get_center() - size * full / 2.0
	corner = corner.clamp(room_left.position, room_left.end)
	position = _place_of(corner + size * full / 2.0)
	scale = full
	_moving = create_tween()
	if Motion.is_reduced:
		modulate.a = 1.0
		show()
		_moving.tween_interval(appear_seconds + seen_seconds + slide_seconds)
	else:
		# The words take the place of the counter at once, so it stops above them.
		var ground := paper.grow_individual(0.0, 0.0, 0.0, -size.y * full.y * last_size / 2.0)
		_slide(full, _place_of(counter.get_center().clamp(ground.position, ground.end)))
	_moving.tween_callback(hide)


## Where it has to be for its middle to lie there. It grows around its middle, so unlike
## global_position this is right at any size.
func _place_of(middle: Vector2) -> Vector2:
	return get_parent_control().get_global_transform().affine_inverse() * middle - size / 2.0


func _slide(full: Vector2, goal: Vector2) -> void:
	modulate.a = 0.0
	scale = full * 0.92
	show()
	_moving.set_trans(Tween.TRANS_SINE)
	_moving.tween_property(self, "modulate:a", 1.0, appear_seconds)
	_moving.parallel().tween_property(self, "scale", full, appear_seconds).set_ease(Tween.EASE_OUT)
	_moving.tween_interval(seen_seconds)
	_moving.tween_property(self, "position", goal, slide_seconds)
	_moving.parallel().tween_property(self, "scale", full * last_size, slide_seconds)
	_moving.parallel().tween_property(
			self, "modulate:a", 0.0, slide_seconds / 2.0).set_delay(slide_seconds / 2.0)
