class_name Kite
extends Node2D
## The red kite behind the window. Place, scale and tint an instance of the scene.
##
## Its flight is the animation drift. This script moves only what hangs on the kite: the
## wave in the tail, and the string, which always ends at string_end.

## Where the string is held. Give every instance a marker of the room.
@export var string_end: Node2D

@export_group("Tail")
## How far the tail swings aside, at its beginning and at its end.
@export_range(0.0, 40.0, 0.5) var smallest_swing := 1.0
@export_range(0.0, 40.0, 0.5) var widest_swing := 16.0
## How fast the wave runs down the tail.
@export_range(0.0, 10.0, 0.1) var wave_speed := 2.6
## Bends in the tail: how many waves lie on it at once.
@export_range(0.0, 3.0, 0.05) var waves_on_tail := 1.0
## How much the wind lifts the end.
@export_range(0.0, 30.0, 0.5) var lift := 9.0
## How far the end stays behind when the kite moves.
@export_range(0.0, 4.0, 0.1) var drag := 1.4
## How strongly the ribbons flap, in radians.
@export_range(0.0, 1.0, 0.01, "radians_as_degrees") var ribbon_flap := 0.22

@export_group("String")
## The middle of the string swings after the kite by this part of its flight.
@export_range(0.0, 2.0, 0.1) var string_swing := 0.7
## The string hangs this far beside the straight line, in units of the room.
@export_range(-30.0, 30.0, 0.5) var string_belly := 7.0
## The string and the tail of a far kite never get thinner than this, in units of the room.
## Like the width of both lines it counts the soft edges, which are half of it.
@export_range(0.1, 4.0, 0.1) var thinnest_line := 1.5

const STRING_POINTS := 24
## Thinner lines would break into dots. They get this width, in pixels of the screen, and
## are more transparent instead.
const THINNEST_ON_SCREEN := 3.2
## The hanging parts follow the flight about this many seconds later.
const TRAILING_TIME := 0.5

var _time_rate := 1.0
var _clock := randf() * 20.0
## Where the kite was a moment ago.
var _trailing: Vector2

@onready var _drift: Node2D = %Drift
@onready var _flyer: Node2D = %Flyer
@onready var _tail: Line2D = %Tail
@onready var _ribbons: Node2D = %Ribbons
@onready var _string: Line2D = %String
@onready var _animations: Array[AnimationPlayer] = [%DriftAnimation, %FlutterAnimation]
@onready var _resting_tail := _tail.points
@onready var _tail_width := _tail.width
@onready var _string_width := _string.width
@onready var _resting_ribbons := _ribbons.get_children().map(
		func(ribbon: Node2D) -> Vector2: return ribbon.position)


func _ready() -> void:
	for animation in _animations:
		animation.play(animation.autoplay)
		animation.seek(randf() * animation.current_animation_length, true)
	_follow_flight()
	_trailing = _flight()


func _process(delta: float) -> void:
	var step := delta * _time_rate
	_clock += step
	_follow_flight()
	_trailing = _flight().lerp(_trailing, exp(-step / TRAILING_TIME))
	_wave_tail()
	_hang_string()


## 1 is normal speed, 0 stands still.
func set_time_rate(rate: float) -> void:
	_time_rate = rate
	for animation in _animations:
		animation.speed_scale = rate


func _flight() -> Vector2:
	return _drift.position + _flyer.position.rotated(_drift.rotation)


## A small kite is far away and moves less, but not as much less as it is smaller.
func _follow_flight() -> void:
	var farther := 1.0 / sqrt(_size()) - 1.0
	_flyer.position = (_drift.position * farther).rotated(-_drift.rotation)


func _wave_tail() -> void:
	_set_width(_tail, _tail_width)
	var line := _resting_tail.duplicate()
	for i in line.size():
		line[i] += _tail_offset(line[i].y)
	_tail.points = line
	for i in _resting_ribbons.size():
		var knot: Vector2 = _resting_ribbons[i]
		var ribbon: Node2D = _ribbons.get_child(i)
		var above := knot + Vector2.UP * 4.0
		var below := knot + Vector2.DOWN * 4.0
		ribbon.position = knot + _tail_offset(knot.y)
		ribbon.rotation = (below + _tail_offset(below.y)
				- above - _tail_offset(above.y)).angle() - PI / 2.0
		ribbon.skew = sin(_clock * 4.1 - _along(knot.y) * 10.0) * ribbon_flap


## 0 at the beginning of the tail, 1 at its end.
func _along(y: float) -> float:
	return inverse_lerp(_resting_tail[0].y, _resting_tail[-1].y, y)


## One wave travels down the tail and grows; a slower one makes it irregular.
func _tail_offset(y: float) -> Vector2:
	var along := _along(y)
	if along <= 0.0:
		return Vector2.ZERO
	var phase := along * waves_on_tail * TAU
	var swing := lerpf(smallest_swing, widest_swing, along) * minf(1.0, along * 10.0)
	var wave := (sin(_clock * wave_speed - phase) * swing
			+ sin(_clock * wave_speed * 0.42 - phase * 0.5) * swing * 0.45 * along)
	var dragged := (_flight() - _trailing).x * drag * along
	var lifted := absf(sin(_clock * wave_speed * 0.5 - along)) * lift * along * along
	return Vector2(wave - dragged, -lifted)


## Always under a little pull; its belly swings after the kite.
func _hang_string() -> void:
	var room_unit := 1.0 / _size()
	var kite := _flight()
	var end := to_local(string_end.global_position)
	var near_kite := Vector2(
			kite.x + 3.0 - _trailing.x * string_swing, lerpf(kite.y, end.y, 0.4))
	var near_end := Vector2(
			end.x + string_belly * room_unit + _trailing.x * string_swing,
			lerpf(kite.y, end.y, 0.72) + sin(_clock * 2.3) * room_unit)
	var line := PackedVector2Array()
	for i in STRING_POINTS:
		line.append(kite.bezier_interpolate(
				near_kite, near_end, end, i / (STRING_POINTS - 1.0)))
	_string.points = line
	_set_width(_string, _string_width)


func _set_width(line: Line2D, resting_width: float) -> void:
	var wanted := maxf(resting_width, thinnest_line / _size())
	var pixels_per_unit := maxf(0.01, get_screen_transform().y.length())
	line.width = maxf(wanted, THINNEST_ON_SCREEN / pixels_per_unit)
	line.self_modulate.a = wanted / line.width


func _size() -> float:
	return maxf(0.01, absf(scale.y))
