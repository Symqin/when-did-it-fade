class_name OrderCard
extends Button
## One of the things that are put in order: a few words, or the view out of a window.

const NUMBER := &"CardNumber"
## An empty ring that waits for a number.
const NO_NUMBER := &"CardNumberFree"

var id: StringName

var _photo: Photo

@onready var _number: Label = %Number
@onready var _window: Control = %Window
@onready var _view: PhotoView = %PhotoView
@onready var _words: Label = %Words


func show_words(new_id: StringName, words: String) -> void:
	id = new_id
	_window.hide()
	_set_words(words)


func show_window(photo: Photo, words: String, height: float) -> void:
	_window.custom_minimum_size.y = height
	id = photo.id
	_photo = photo
	_view.photo = photo
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_set_words(words)


## Its place in the order; 0 while it has none.
func show_number(number: int) -> void:
	_number.text = str(number) if number > 0 else ""
	_number.theme_type_variation = NUMBER if number > 0 else NO_NUMBER


func reveal_room() -> void:
	_set_words(_photo.room_title)


func _set_words(words: String) -> void:
	_words.text = words
	accessibility_name = words
