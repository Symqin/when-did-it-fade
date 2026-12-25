class_name FilledButton
extends MarginContainer
## Lies in a button and makes it as high as what is written on it. A button by itself only
## knows the size of its own text.

@onready var _button: Button = get_parent()
@onready var _least_height := _button.custom_minimum_size.y


func _ready() -> void:
	# Words that wrap know their height only after the width is settled.
	minimum_size_changed.connect(_fit_button, CONNECT_DEFERRED)
	resized.connect(_fit_button, CONNECT_DEFERRED)
	_fit_button()


func _fit_button() -> void:
	_button.custom_minimum_size.y = maxf(_least_height, get_combined_minimum_size().y)
