class_name EndingScreen
extends OverlayScreen
## The last page of the case file: the drawing as the player left it, and the form filled in.

signal option_chosen(value: StringName)

@onready var _heading: Label = %Heading
@onready var _stamp: Label = %Stamp
@onready var _pad: SketchPad = %SketchPad
@onready var _crossed_out: TextureRect = %CrossedOut
@onready var _fields: GridContainer = %Fields
@onready var _menu: MenuPanel = %MenuPanel
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_menu.option_chosen.connect(option_chosen.emit)


## The picture is as large as the screen allows beside the form.
func apply_layout(layout: ScreenLayout) -> void:
	_pad.custom_minimum_size = layout.last_drawing_size
	_crossed_out.custom_minimum_size = layout.last_drawing_size


func first_focus() -> Control:
	return _menu.first_choice()


## Without strokes the face is still crossed out.
func fill(page: EndingPage, strokes: Array[PackedVector2Array]) -> void:
	_heading.text = page.heading
	_stamp.text = page.stamp
	_crossed_out.visible = strokes.is_empty()
	_pad.visible = not strokes.is_empty()
	_pad.show_strokes(strokes)
	var words := PackedStringArray()
	for field in page.fields:
		words.append_array([field, page.fields[field]])
	for i in _fields.get_child_count():
		(_fields.get_child(i) as Label).text = words[i] if i < words.size() else ""
	_menu.show_menu(page.menu.text, page.menu.options)
	_player.play(&"appear")
	if Motion.is_reduced:
		_player.advance(_player.current_animation_length)
