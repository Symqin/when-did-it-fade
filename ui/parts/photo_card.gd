class_name PhotoCard
extends Button
## A photo with its label, pinned to a board. It can be chosen when it is shown that way.

const CAPTION := &"PhotoCaption"
const CHOSEN_CAPTION := &"PhotoCaptionChosen"

@export var pin: Texture2D
@export var chosen_pin: Texture2D

var photo: Photo
## In the case file, where photos of all rooms lie together.
var names_the_room := false

@onready var _view: PhotoView = %PhotoView
@onready var _caption: Label = %Caption
@onready var _pin: TextureRect = %Pin


func _ready() -> void:
	toggled.connect(_show_choice)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and photo != null:
		_write_caption()


func show_photo(new_photo: Photo, can_be_chosen: bool) -> void:
	photo = new_photo
	disabled = not can_be_chosen
	focus_mode = Control.FOCUS_ALL if can_be_chosen else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS if can_be_chosen else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = (
			Control.CURSOR_POINTING_HAND if can_be_chosen else Control.CURSOR_ARROW)
	_view.photo = photo
	_write_caption()


func _write_caption() -> void:
	accessibility_name = tr(photo.label)
	_caption.text = tr(photo.label)
	if names_the_room:
		_caption.text += "\n" + photo.room_title


func set_chosen(is_chosen: bool) -> void:
	set_pressed_no_signal(is_chosen)
	_show_choice(is_chosen)


## The height that the name needs beyond its first line.
func extra_name_height() -> float:
	return (_caption.get_line_count() - 1) * _caption.get_line_height()


## Where a string is tied, in the coordinates of the canvas; also while the card is lifted.
func pin_position() -> Vector2:
	var lifted := offset_transform_position + _pin.offset_transform_position
	return get_global_transform() * (Vector2(size.x / 2.0, 0.0) + lifted)


## The right one is picked up, and its pin goes in again as it is laid back.
func settle() -> void:
	const PIN_HEIGHT := 16.0
	Motion.lift(self)
	if Motion.is_reduced:
		return
	var tween := _pin.create_tween().set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
			_pin, "offset_transform_position:y", -PIN_HEIGHT, 0.5 * Motion.LIFT_SECONDS).set_ease(Tween.EASE_OUT)
	tween.tween_property(
			_pin, "offset_transform_position:y", 0.0, 0.5 * Motion.LIFT_SECONDS).set_ease(Tween.EASE_IN)


func _show_choice(is_chosen: bool) -> void:
	_pin.texture = chosen_pin if is_chosen else pin
	_caption.theme_type_variation = CHOSEN_CAPTION if is_chosen else CAPTION
