class_name WalkCourse
extends RefCounted
## Carries a character along the floor: starting, gliding, stopping and turning around.

signal arrived
## A walk at full speed is coming to its end: the body sinks into the knees.
signal stopping

## Characters stay between these, in room units.
const MIN_X := 34.0
const MAX_X := 606.0
## Close and slow enough to count as arrived, in room units and room units per second.
const ARRIVAL_DISTANCE := 2.5
const ARRIVAL_SPEED := 16.0
## The character slows down when the target is nearer than top speed divided by this.
const BRAKING := 5.0
## Stopping is felt when the walk has slowed down to this part of full speed.
const STOPPING_AMOUNT := 0.6
## How many times per second a turn would fit, from one side to the other and back.
const TURN_SPEED := 11.0
## The narrowest a figure gets in a turn. Any less looks like a needle.
const NARROWEST := 0.42

var x := 0.0
var velocity := 0.0
## 0 standing, 1 walking.
var amount := 0.0
## From -1 (looks left) to 1 (looks right); in between the figure turns like paper.
var turn := 1.0

var _top_speed: float
var _target_x := 0.0
var _is_under_way := false
var _is_striding := false


func _init(top_speed: float) -> void:
	_top_speed = top_speed


func place_at(new_x: float, facing: int) -> void:
	x = new_x
	turn = float(facing)
	_target_x = new_x
	velocity = 0.0
	amount = 0.0
	_is_striding = false


func head_for(new_x: float) -> void:
	_target_x = new_x
	_is_under_way = true


func is_near(some_x: float) -> bool:
	return absf(some_x - x) < ARRIVAL_DISTANCE and absf(velocity) < ARRIVAL_SPEED


## Ends the order to walk, whether or not the place was reached.
func finish() -> void:
	if _is_under_way:
		_is_under_way = false
		arrived.emit()


func advance(delta: float, facing: int) -> void:
	var wanted := clampf((_target_x - x) * BRAKING, -_top_speed, _top_speed)
	velocity += (wanted - velocity) * _part(delta, 8.0)
	x += velocity * delta
	var walking := clampf(absf(velocity) / _top_speed * 1.5, 0.0, 1.0)
	amount += (walking - amount) * _part(delta, 11.0)
	if amount > 0.95:
		_is_striding = true
	elif _is_striding and amount < STOPPING_AMOUNT:
		_is_striding = false
		stopping.emit()
	turn = move_toward(turn, float(facing), delta * TURN_SPEED)
	if _is_under_way and is_near(_target_x):
		finish()


## Horizontal size of the paper figure: 1 or -1 seen in full, smaller during a turn.
func paper_width() -> float:
	var side := -1.0 if turn < 0.0 else 1.0
	return side * maxf(NARROWEST, sin(absf(turn) * PI / 2.0))


## The part of the remaining way to go in this frame; the same at any frame rate.
func _part(delta: float, speed: float) -> float:
	return 1.0 - exp(-delta * speed)


## How far one cycle of the walk carries a figure of full size. Read from the animation, so that
## planted feet hold however it is edited: in the first half of the walk the left foot stands
## on the floor and the body passes over it.
static func measure_cycle(walk: Animation, foot: String) -> float:
	var track := walk.find_track(NodePath(foot + ":position:x"), Animation.TYPE_BEZIER)
	var way := (walk.bezier_track_interpolate(track, 0.0)
			- walk.bezier_track_interpolate(track, walk.length / 2.0))
	return absf(way) * 2.0 / walk.length
