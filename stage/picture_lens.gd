class_name PictureLens
extends Control
## The window through which the picture is seen: fits the picture into it, and can come a little
## closer to one place. What is seen never reaches past the edge of the room.

## The part of the room that is seen; the drawn edge around it stays hidden.
const VISIBLE_PART := Rect2(4, 4, 632, 395)
## For players who want less motion, only this much of the way.
const CALM_SHARE := 0.35

## Coming closer is slower than going back.
@export_range(0.1, 10.0, 0.1, "suffix:s") var in_seconds := 2.6
@export_range(0.1, 10.0, 0.1, "suffix:s") var out_seconds := 1.4
@export var picture: Control

var _seen := VISIBLE_PART
var _leaning: Tween


func _ready() -> void:
	resized.connect(_fit_picture)
	_fit_picture()


## point: in room units. closeness: 1 shows the whole room, 2 half of its width.
func lean_in(point: Vector2, closeness: float) -> void:
	var share := CALM_SHARE if Cutscene.is_calm else 1.0
	var part := VISIBLE_PART.size / lerpf(1.0, closeness, share)
	var corner := (point - part / 2.0).clamp(VISIBLE_PART.position, VISIBLE_PART.end - part)
	_lean_to(Rect2(corner, part), in_seconds)


func lean_out() -> void:
	if _seen != VISIBLE_PART:
		_lean_to(VISIBLE_PART, out_seconds)


## At once, for a new room.
func reset() -> void:
	if _leaning:
		_leaning.kill()
	_show_part(VISIBLE_PART)


func _lean_to(part: Rect2, seconds: float) -> void:
	if _leaning:
		_leaning.kill()
	_leaning = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_leaning.tween_method(_show_part, _seen, part, seconds)


func _show_part(part: Rect2) -> void:
	_seen = part
	_fit_picture()


func _fit_picture() -> void:
	picture.scale = size / _seen.size
	picture.position = -_seen.position * picture.scale
