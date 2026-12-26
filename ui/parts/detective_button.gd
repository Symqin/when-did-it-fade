class_name DetectiveButton
extends PaperButton
## Chooses who works: a small portrait, the name, and how far that detective is.

@export var detective: StringName
@export var mood: StringName
@export var short_name: String
@export var empty_mark: Texture2D
@export var mark: Texture2D

@onready var _content: HBoxContainer = %Content
@onready var _face_paper: PanelContainer = %FacePaper
@onready var _name: Label = %Name
@onready var _tally: Tally = %Tally


func _ready() -> void:
	super()
	_tally.empty_mark = empty_mark
	_tally.mark = mark
	(%Face as Portrait).show_face(detective, mood)
	_name.text = short_name
	toggled.connect(_color_text)
	_content.minimum_size_changed.connect(_fit_content)


func apply_layout(layout: ScreenLayout) -> void:
	_face_paper.custom_minimum_size = layout.detective_face
	_fit_content()


func set_working(is_working: bool) -> void:
	set_pressed_no_signal(is_working)
	_color_text(is_working)


## The Archivist counts photos when she is alone with the camera.
func count_like(other: DetectiveButton) -> void:
	_tally.empty_mark = other.empty_mark
	_tally.mark = other.mark


## text says the same to those who cannot see the little pictures.
func show_task(done: int, needed: int, text: String) -> void:
	_tally.show_count(done, needed)
	tooltip_text = text
	accessibility_name = "%s, %s" % [short_name, text]


## A button does not grow with its children by itself.
func _fit_content() -> void:
	custom_minimum_size = (
			_content.get_combined_minimum_size()
			+ get_theme_stylebox("normal").get_minimum_size())


func _color_text(is_working: bool) -> void:
	var color := get_theme_color("font_pressed_color" if is_working else "font_color")
	_name.add_theme_color_override("font_color", color)
