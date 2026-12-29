@tool
class_name SpotButton
extends Button
## Something in a room that can be pressed. Drag and stretch it over the thing it belongs to.
##
## In the editor its frame and id are always visible. In the game the frame appears when the
## pointer or the keyboard reaches it, or when the player asks for a hint. The line is
## drawn by pencil_frame.gdshader, its colours are in spot_theme.tres, the timing is in the
## two AnimationPlayers.
## It is a tool script only to show the id in the editor and to warn when there is none.

## It was pressed, and held for as long as it asks for.
signal chosen
## Only a spot that has to be held.
signal hold_started
## Let go too early.
signal hold_broken

## Fingers need this many units of the interface, however small the thing in the picture is.
const TOUCH_SIZE := 77.0
## After letting go early the bar runs empty this fast.
const _DRAIN_SECONDS := 0.3
const _DONE := &"SpotDone"
const _FRAME := &"SpotFrame"
const _FRAME_DONE := &"SpotFrameDone"

## The name of this thing in the story files.
@export var id: StringName:
	set(value):
		id = value
		if is_node_ready():
			_id_label.text = id
		update_configuration_warnings()

## What a photo of it shows, when that is more than this part of the room.
@export var closeup: Texture2D

## Has to be held down this long. Letting go early only means starting again.
@export_range(0.0, 5.0, 0.1, "suffix:s") var hold_seconds := 0.0
## The bar above it, where no finger is. Off where the picture itself shows how far it is.
@export var has_bar := true

var _is_done := false
## Null unless it is held right now.
var _holding: Tween
var _draining: Tween

@onready var _frame: Panel = %Frame
@onready var _done_mark: Node2D = %DoneMark
@onready var _id_label: Label = %IdLabel
@onready var _mark_player: AnimationPlayer = %MarkPlayer
@onready var _held: ProgressBar = %Held
@onready var _hint_player: AnimationPlayer = %HintPlayer


func _ready() -> void:
	_id_label.text = id
	if Engine.is_editor_hint():
		return
	_id_label.hide()
	_frame.modulate.a = 0.0
	mouse_entered.connect(_mark_player.play.bind(&"mark"))
	mouse_exited.connect(_mark_player.play_backwards.bind(&"mark"))
	if hold_seconds > 0.0:
		button_down.connect(_start_holding)
		button_up.connect(_let_go)
	else:
		pressed.connect(chosen.emit)
	hide()


func _start_holding() -> void:
	if _draining:
		_draining.kill()
	_held.value = 0.0
	_held.visible = has_bar
	_holding = create_tween()
	_holding.tween_property(_held, "value", 1.0, hold_seconds)
	_holding.tween_callback(_finish_holding)
	hold_started.emit()


func _finish_holding() -> void:
	_holding = null
	_held.hide()
	chosen.emit()


## Also comes after it was held long enough; then there is nothing to break off.
func _let_go() -> void:
	if _holding == null:
		return
	_holding.kill()
	_holding = null
	_draining = create_tween()
	_draining.tween_property(_held, "value", 0.0, _DRAIN_SECONDS * _held.value)
	_draining.tween_callback(_held.hide)
	hold_broken.emit()


## A small thing can also be pressed a little beside it, unless another one is nearer. What it
## lies on, like the bench below the phone, does not count.
func _has_point(point: Vector2) -> bool:
	var own_distance := _distance_to(point)
	if own_distance == 0.0 or Engine.is_editor_hint():
		return own_distance == 0.0
	var missing := (Vector2.ONE * _touch_size() - size).max(Vector2.ZERO) / 2.0
	if not Rect2(-missing, size + 2.0 * missing).has_point(point):
		return false
	for other in get_parent().get_children():
		if other is SpotButton and other.visible and not other.get_rect().encloses(get_rect()):
			if other._distance_to(point + position - other.position) < own_distance:
				return false
	return true


func _distance_to(point: Vector2) -> float:
	return point.distance_to(point.clamp(Vector2.ZERO, size))


## TOUCH_SIZE in the units of the room.
func _touch_size() -> float:
	return TOUCH_SIZE / get_global_transform_with_canvas().get_scale().x


func _get_configuration_warnings() -> PackedStringArray:
	return [] if id else ["The spot needs the id that it has in the story files."]


## Makes it something to press. A finished one has a tick and gives no hint.
func offer(label: String, is_done: bool) -> void:
	_is_done = is_done
	accessibility_name = label + (", done" if is_done else "")
	theme_type_variation = _DONE if is_done else &""
	_done_mark.visible = is_done
	_frame.theme_type_variation = _FRAME_DONE if is_done else _FRAME
	show()


func withdraw() -> void:
	_let_go()
	_hint_player.play(&"RESET")
	hide()


func hint(is_quiet: bool) -> void:
	if visible and not _is_done:
		_hint_player.stop()
		_hint_player.play(&"glimpse" if is_quiet else &"hint")
