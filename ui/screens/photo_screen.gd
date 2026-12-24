class_name PhotoScreen
extends OverlayScreen
## One large photo on the cork board, and a button to put it down.

@onready var _title: Label = %Title
@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _done: Button = %Done


func _ready() -> void:
	_done.pressed.connect(closed.emit)


func fill(title: String, photo: Photo, button_text: String) -> void:
	_title.text = title
	_done.text = button_text
	_grid.show_photos([photo], false)


func first_focus() -> Control:
	return _done
