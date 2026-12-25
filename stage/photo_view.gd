class_name PhotoView
extends Control
## Shows one photo at any size, without a frame. Keeps Photo.ASPECT.
##
## A photo is a real crop of the room it was taken in, with what was in the window then.

@export var grey_material: ShaderMaterial

var photo: Photo:
	set(value):
		photo = value
		if is_node_ready():
			_show_photo()

@onready var _picture: Node2D = %Picture
@onready var _backdrop: CroppedSprite = %Backdrop
@onready var _closeup: Sprite2D = %Closeup
@onready var _curtain: CroppedSprite = %Curtain
@onready var _kite: CroppedSprite = %Kite
@onready var _child_shadow: CroppedSprite = %ChildShadow
@onready var _detective: CroppedSprite = %Detective


func _ready() -> void:
	resized.connect(_fit_picture)
	_show_photo()


func _show_photo() -> void:
	_picture.visible = photo != null
	if not photo:
		return
	for drawing: Sprite2D in _picture.get_children():
		drawing.hide()
	var plan := RoomPlan.of(photo.room)
	_backdrop.texture = plan.backdrop
	_backdrop.show_part(photo.region)
	match photo.kind:
		Photo.Kind.SPOT when photo.closeup != null:
			_lay_closeup_over(photo.region)
		Photo.Kind.SPOT when photo.room == StageView.PRESENT_ROOM:
			_curtain.show_part(photo.region)
		Photo.Kind.SPOT when plan.has_kite:
			_kite.show_part(photo.region, plan.kite_position, plan.kite_scale)
		Photo.Kind.SHADOW:
			_child_shadow.show_part(photo.region, photo.shadow.position, photo.shadow.scale)
		Photo.Kind.LAST:
			_detective.show_part(photo.region)
	_picture.material = grey_material if photo.kind == Photo.Kind.SHADOW else null
	_fit_picture()


func _lay_closeup_over(region: Rect2) -> void:
	_closeup.texture = photo.closeup
	_closeup.position = region.position
	_closeup.scale = region.size / photo.closeup.get_size()
	_closeup.show()


## Puts the photo into the middle, as large as this control allows.
func _fit_picture() -> void:
	if not photo:
		return
	var width := minf(size.x, size.y * Photo.ASPECT)
	var paper := Vector2(width, width / Photo.ASPECT)
	_picture.scale = paper / photo.region.size
	_picture.position = (size - paper) / 2.0 - photo.region.position * _picture.scale
