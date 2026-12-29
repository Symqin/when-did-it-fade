class_name StageLook
extends AnimationPlayer
## The colours of the whole picture: normal, frozen (glowing, with pale people) or faded.
## Each look is an animation; they blend, so a look can change at any moment.

## How pale people turn while a hint is shown, and for how long.
const HINT_PALENESS := 0.65
const HINT_SECONDS := 2.2

const _FOR_A_HINT := ^"material:shader_parameter/for_a_hint"

var is_frozen := false:
	set(value):
		is_frozen = value
		_change()
var is_faded := false:
	set(value):
		is_faded = value
		_change()

var _hint: Tween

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
		layer.visible = is_frozen or _is_hinting()
	for layer in _color_layers:
		layer.visible = is_frozen or is_faded


## Turns everybody pale for a moment, so that nobody hides what a hint points at.
func let_through() -> void:
	if _hint:
		_hint.kill()
	for layer in _veil_layers:
		layer.show()
	_hint = create_tween()
	_hint.tween_property(_veil_layers[1], _FOR_A_HINT, HINT_PALENESS, 0.3)
	_hint.tween_interval(HINT_SECONDS)
	_hint.tween_property(_veil_layers[1], _FOR_A_HINT, 0.0, 0.5)
	_hint.finished.connect(_hide_idle_layers)


## The hint has done its work: whoever acts now is not seen through.
func end_hint() -> void:
	if not _is_hinting():
		return
	_hint.kill()
	_hint = create_tween()
	_hint.tween_property(_veil_layers[1], _FOR_A_HINT, 0.0, 0.25)
	_hint.finished.connect(_hide_idle_layers)


func _is_hinting() -> bool:
	return _hint != null and _hint.is_running()
