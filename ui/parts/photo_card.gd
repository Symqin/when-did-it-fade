class_name PhotoCard
extends Button
## A photo with its label, pinned to a board. It can be chosen when it is shown that way.

const CAPTION := &"PhotoCaption"
const CHOSEN_CAPTION := &"PhotoCaptionChosen"

@export var pin: Texture2D
@export var chosen_pin: Texture2D

var photo: Photo

@onready var _view: PhotoView = %PhotoView
## In the case file, where photos of all rooms lie together.
var names_the_room := false

@onready var _caption: Label = %Caption
@onready var _pin: TextureRect = %Pin


func _ready() -> void:
	toggled.connect(_show_choice)


func show_photo(new_photo: Photo, can_be_chosen: bool) -> void:
	photo = new_photo
	disabled = not can_be_chosen
	focus_mode = Control.FOCUS_ALL if can_be_chosen else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_PASS if can_be_chosen else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape = (
			Control.CURSOR_POINTING_HAND if can_be_chosen else Control.CURSOR_ARROW)
	accessibility_name = tr(photo.label)
	_view.photo = photo
	_caption.text = tr(photo.label)
	if not can_be_chosen and names_the_room:
		_caption.text += "\n" + photo.room_title


func set_chosen(is_chosen: bool) -> void:
	set_pressed_no_signal(is_chosen)
	_show_choice(is_chosen)


## The height that the name needs beyond its first line.
func extra_name_height() -> float:
	return (_caption.get_line_count() - 1) * _caption.get_line_height()


## Where a string is tied, in the coordinates of the canvas.
func pin_position() -> Vector2:
	return get_global_transform() * Vector2(size.x / 2.0, 0.0)


func _show_choice(is_chosen: bool) -> void:
	_pin.texture = chosen_pin if is_chosen else pin
	_caption.theme_type_variation = CHOSEN_CAPTION if is_chosen else CAPTION
