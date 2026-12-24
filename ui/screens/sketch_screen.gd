class_name SketchScreen
extends OverlayScreen
## The player gives the child in the drawing a new face.

signal pinned

@onready var _pad: SketchPad = %SketchPad
@onready var _smile: Button = %Smile
@onready var _undo: Button = %Undo
@onready var _pin: Button = %PinUp


func _ready() -> void:
	_smile.pressed.connect(_pad.draw_small_smile)
	_undo.pressed.connect(_pad.undo)
	_pin.pressed.connect(pinned.emit)
	_pad.strokes_changed.connect(_update_buttons)


func start() -> void:
	_pad.clear()


func strokes() -> Array[PackedVector2Array]:
	return _pad.strokes.duplicate()


func first_focus() -> Control:
	return _smile


func _update_buttons() -> void:
	_undo.disabled = _pad.strokes.is_empty()
	_pin.disabled = _pad.strokes.is_empty()
