class_name Page
extends Control
## The picture with its heading, its buttons and its papers, arranged by a PageShape.

## The one in the scene is the wide shape, so that the editor shows the page as it is played.
@export var shape: PageShape
@export var heading: Control
@export var buttons: Control
@export var panel: Control
@export var strip: Control
@export var menu: Control

var _has_strip_room := false

@onready var _picture: Control = %PictureFrame


func _ready() -> void:
	shape.picture_slot.place_changed.connect(_place_picture)
	shape.set_strip_room(_has_strip_room, false)


func change_shape(scene: PackedScene) -> void:
	if shape.scene_file_path == scene.resource_path:
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	var old_shape := shape
	shape = scene.instantiate()
	add_child(shape)
	heading.reparent(shape.heading_slot, false)
	buttons.reparent(shape.buttons_slot, false)
	strip.reparent(shape.strip_slot, false)
	panel.reparent(shape.panel_slot, false)
	menu.reparent(shape.menu_slot, false)
	remove_child(old_shape)
	old_shape.queue_free()
	shape.picture_slot.place_changed.connect(_place_picture)
	shape.set_strip_room(_has_strip_room, false)
	KeyboardFocus.give(focus_owner)


## To whatever can be pressed in the picture, when that is all there is to do.
func focus_picture() -> void:
	for button: BaseButton in _picture.find_children("*", "BaseButton", true, false):
		if button.is_visible_in_tree():
			KeyboardFocus.give(button)
			return


func set_strip_room(is_needed: bool) -> void:
	_has_strip_room = is_needed
	shape.set_strip_room(is_needed)


## The case begins: while the card hides the picture, the heading and the buttons come.
func _on_title_card_scene_changed() -> void:
	set_strip_room(true)
	if not buttons.visible:
		Motion.fade_in(buttons, PageShape.ROOM_SECONDS)


func _place_picture() -> void:
	_picture.position = shape.picture_slot.global_position - global_position
	_picture.size = shape.picture_slot.size
