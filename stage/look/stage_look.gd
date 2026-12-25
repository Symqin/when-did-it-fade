class_name StageLook
extends AnimationPlayer
## The colours of the whole picture: normal, frozen (glowing, with pale people) or faded.
## Each look is an animation; they blend, so a look can change at any moment.

var is_frozen := false:
	set(value):
		is_frozen = value
		_change()
var is_faded := false:
	set(value):
		is_faded = value
		_change()

## People turn pale under these two ...
@onready var _veil_layers: Array[CanvasItem] = [%RoomCopy, %Veil]
## ... and everything changes colour under these.
@onready var _color_layers: Array[CanvasItem] = [%PictureCopy, %Look]


func _ready() -> void:
	animation_finished.connect(_hide_idle_layers.unbind(1))
	play(&"normal")


func _change() -> void:
	var look := &"frozen" if is_frozen else &"faded" if is_faded else &"normal"
	if assigned_animation != look:
		play(look)
		for layer: CanvasItem in _veil_layers + _color_layers:
			layer.show()


## Copying the screen costs time, so the layers are there only while they do something.
func _hide_idle_layers() -> void:
	for layer in _veil_layers:
		layer.visible = is_frozen
	for layer in _color_layers:
		layer.visible = is_frozen or is_faded
