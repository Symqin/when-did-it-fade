class_name PageShape
extends Control
## One arrangement of the page. Page puts its parts into the places that are named here.

const ROOM_SECONDS := 0.5

@export var picture_slot: PictureSlot
@export var heading_slot: Control
## A phone held sideways has no line to spare. The card before each room says where we are.
@export var has_heading := true
@export var buttons_slot: Control
## For dialogue and menus.
@export var panel_slot: Control
## For the investigation and for sentences that ask to press something in the picture.
@export var strip_slot: Control
## For the main menu.
@export var menu_slot: Control
## Empty when the strip has a place that the picture cannot use.
@export var strip_room: Control

var _tween: Tween

@onready var _room_height := strip_room.custom_minimum_size.y if strip_room else 0.0


## Without the strip, as on the title screen, the picture takes the whole height, and the
## heading makes way for the title that is painted in the picture.
func set_strip_room(is_needed: bool, is_soft := true) -> void:
	if not has_heading or not is_needed or not is_soft:
		heading_slot.visible = has_heading and is_needed
	elif not heading_slot.visible:
		Motion.fade_in(heading_slot, ROOM_SECONDS)
	if not strip_room:
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_tween.tween_property(
			strip_room, "custom_minimum_size:y", _room_height if is_needed else 0.0,
			Motion.seconds(ROOM_SECONDS) if is_soft else 0.0)
