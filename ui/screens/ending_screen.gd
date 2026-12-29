class_name EndingScreen
extends OverlayScreen
## The last page of the case file: the drawing as the player left it, and the form filled in.
## A page with a last_line stops in front of it, and the player fills it in.

signal option_chosen(value: StringName)

## How far "appear" goes while the last field is still empty.
@export_range(0.0, 4.0, 0.05, "suffix:s") var stop_before_last_line := 2.85
## The word on the button that fills it in is short.
@export_range(0.0, 600.0, 10.0, "suffix:px") var last_line_button_width := 240.0

var _page: EndingPage
var _is_last_line_empty := false

@onready var _heading: Label = %Heading
@onready var _stamp: Label = %Stamp
@onready var _pad: SketchPad = %SketchPad
@onready var _crossed_out: TextureRect = %CrossedOut
@onready var _fields: GridContainer = %Fields
@onready var _menu: MenuPanel = %MenuPanel
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_menu.option_chosen.connect(_on_option_chosen)
	_player.animation_finished.connect(_on_animation_finished)
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _page != null:
		_write_fields()


## The picture is as large as the screen allows beside the form.
func apply_layout(layout: ScreenLayout) -> void:
	_pad.custom_minimum_size = layout.last_drawing_size
	_crossed_out.custom_minimum_size = layout.last_drawing_size


func first_focus() -> Control:
	return _menu.first_choice()


## Without strokes the face is still crossed out.
func fill(page: EndingPage, strokes: Array[PackedVector2Array]) -> void:
	_page = page
	_is_last_line_empty = page.last_line != null
	_heading.text = page.heading
	_stamp.text = page.stamp
	_crossed_out.visible = strokes.is_empty()
	_pad.visible = not strokes.is_empty()
	_pad.show_strokes(strokes)
	_write_fields()
	var end := _player.get_animation(&"appear").length
	if _is_last_line_empty:
		end = stop_before_last_line
	_menu.custom_minimum_size.y = 0.0
	_menu.show_menu(page.menu.text, page.menu.options)
	_set_menu_ready(not _is_last_line_empty)
	_player.play_section(&"appear", 0.0, end)
	if Motion.is_reduced:
		_player.seek(end, true)
		# After such a jump Godot does not always say that the animation is over.
		_player.stop(true)
		# By then the page is on the screen, and its parts have their size.
		for frame in 2:
			await get_tree().process_frame
		_on_animation_finished(&"appear")


## Called by the animations.
func press_stamp() -> void:
	Sound.play(Sound.Effect.PAPER_PLACE)


func _write_fields() -> void:
	var words := PackedStringArray()
	for field in _page.fields:
		words.append_array([field, _page.value_of(field)])
	for i in _fields.get_child_count():
		(_fields.get_child(i) as Label).text = words[i] if i < words.size() else ""


func _on_option_chosen(value: StringName) -> void:
	if not _is_last_line_empty:
		option_chosen.emit(value)
		return
	_is_last_line_empty = false
	_menu.show_menu(_page.menu.text, _page.menu.options)
	_set_menu_ready(false)
	_player.play(&"last_line_still" if Motion.is_reduced else &"last_line")


func _on_animation_finished(animation: StringName) -> void:
	if animation == &"appear" and _is_last_line_empty:
		_ask_for_last_line()
	if _menu.modulate.a < 1.0 and animation != &"offer_menu":
		_set_menu_ready(true)
		_player.play(&"offer_menu")
		_player.seek(_player.current_animation_length if Motion.is_reduced else 0.0, true)


## This menu takes as much room as the one that follows, so that the paper stays where it is.
func _ask_for_last_line() -> void:
	_menu.custom_minimum_size.y = _menu.size.y
	_menu.show_menu(_page.last_line.text, _page.last_line.options)
	var button := _menu.first_choice() as PaperButton
	button.sound = Sound.Effect.PENCIL
	button.custom_minimum_size.x = maxf(button.custom_minimum_size.x, last_line_button_width)


## Its place on the page is kept while it cannot be seen or used yet.
func _set_menu_ready(is_ready: bool) -> void:
	_menu.modulate.a = 1.0 if is_ready else 0.0
	for button: Button in _menu.find_children("*", "Button", true, false):
		button.disabled = not is_ready
	if is_ready:
		KeyboardFocus.give(_menu.first_choice())


## Nothing is written while the settings lie over the page.
func _on_visibility_changed() -> void:
	_player.speed_scale = 1.0 if is_visible_in_tree() else 0.0
