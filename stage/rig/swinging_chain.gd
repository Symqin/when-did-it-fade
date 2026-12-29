class_name SwingingChain
extends Bone2D
## Lets hair or cloth swing: this bone and those below it bend softly from root to tip.
##
## Three springs follow each other, so the tip starts late, trails behind and settles last.
## They are set off by how the parent really moves. The pose of the bones in the scene is
## the shape at rest: turn the bones in the editor to style the hair.

const LONGEST_FRAME := 0.05
const LONGEST_STEP := 1.0 / 120.0
## Faster than anybody moves: the chain was put somewhere else.
const JUMP_SPEED := 4000.0

@export_group("Springs")
## How fast the root swings back, in radians per second.
@export_range(1.0, 40.0, 0.1) var stiffness := 8.0
## 1 stops without swinging back, less swings longer.
@export_range(0.05, 1.5, 0.01) var damping := 0.35
## The same for the middle and the tip, which follow the root.
@export_range(1.0, 40.0, 0.1) var tip_stiffness := 12.0
@export_range(0.05, 1.5, 0.01) var tip_damping := 0.5

@export_group("What sets it off")
## How far it trails behind, in radians for a speed of 1000 units per second.
@export_range(0.0, 4.0, 0.01) var drag := 0.3
## How hard starts, stops and jolts throw it.
@export_range(0.0, 20.0, 0.1) var inertia := 1.0
## 1 always hangs straight down, 0 turns with the head.
@export_range(0.0, 1.0, 0.01) var gravity := 0.3
## Thrown around when the figure turns, in radians per second.
@export_range(0.0, 10.0, 0.1) var turn_swing := 1.0
## How much it is squeezed and stretched by going up and down.
@export_range(0.0, 2.0, 0.01) var bounce := 0.5
## Slow movement in still air, in radians at the tip.
@export_range(0.0, 0.3, 0.005) var breeze := 0.03

@export_group("Shape of the bend")
## How much of the swing the root and the tip take.
@export_range(0.0, 3.0, 0.05) var root_share := 0.4
@export_range(0.0, 3.0, 0.05) var tip_share := 1.4
## How much a curl of the resting shape opens in a strong swing.
@export_range(0.0, 1.0, 0.05) var open_curl := 0.0
## The furthest swing to the left and to the right of the drawing, in radians.
@export_range(0.0, 1.5, 0.01) var limit_left := 0.9
@export_range(0.0, 1.5, 0.01) var limit_right := 0.9

var _time_rate := 1.0
var _clock := randf() * 20.0
var _bones: Array[Bone2D] = []
var _rest_angles := PackedFloat32Array()
var _rest_places := PackedVector2Array()
## The way the hair hangs, seen from the parent.
var _hanging := Vector2.DOWN
var _rest_tilt := 0.0

var _angles := PackedFloat32Array([0.0, 0.0, 0.0])
var _speeds := PackedFloat32Array([0.0, 0.0, 0.0])
var _stretch := 0.0
var _stretch_speed := 0.0

var _last_place := Vector2.ZERO
var _last_velocity := Vector2.ZERO
var _last_side := 1.0
var _is_settled := false

@onready var _holder: Node2D = get_parent()
@onready var _ground := StillGround.under(self)


func _ready() -> void:
	var bone: Bone2D = self
	while bone:
		_bones.append(bone)
		_rest_angles.append(bone.rotation)
		_rest_places.append(bone.position)
		bone = _next_bone(bone)
	_hanging = Vector2.from_angle(rotation)
	if _bones.size() > 1:
		var tip := _bones[-1]
		_hanging = (_holder.global_transform.affine_inverse() * tip.global_position
				- position).normalized()
	_rest_tilt = _tilt_of(_holder.global_transform)


func set_time_rate(rate: float) -> void:
	_time_rate = rate


## Forgets all swinging; for a character that is put somewhere else.
func settle() -> void:
	_angles.fill(0.0)
	_speeds.fill(0.0)
	_stretch = 0.0
	_stretch_speed = 0.0
	_last_velocity = Vector2.ZERO
	_is_settled = false


func _process(delta: float) -> void:
	var time := minf(delta, LONGEST_FRAME) * _time_rate
	if time <= 0.0 or not is_visible_in_tree():
		return
	_clock += time
	var frame := StillGround.frame_of(_holder, _ground)
	var size := frame.y.length()
	var side := signf(frame.determinant())
	var place := (frame * _rest_places[0]) / size
	if not _is_settled:
		_is_settled = true
		_last_place = place
		_last_side = side
	if side != _last_side:
		_turn_around(side)
	# From here on in the directions of the drawing, which may be mirrored.
	var velocity := (place - _last_place) / time * Vector2(side, 1.0)
	_last_place = place
	if velocity.length() > JUMP_SPEED:
		settle()
		return
	var hanging := frame.basis_xform(_hanging) / size * Vector2(side, 1.0)
	_push(velocity - _last_velocity, hanging)
	_last_velocity = velocity

	var tilt := wrapf(_tilt_of(frame) - _rest_tilt, -PI, PI)
	var target := hanging.cross(-velocity) * drag / 1000.0 - tilt * gravity
	var count := ceili(time / LONGEST_STEP)
	for i in count:
		_advance(target, time / count)
	_bend_bones()


func _push(change: Vector2, hanging: Vector2) -> void:
	_speeds[0] += hanging.cross(-change) * inertia / 1000.0
	_stretch_speed -= change.dot(hanging) * bounce


func _advance(target: float, step: float) -> void:
	_pull(0, target, stiffness, damping, step)
	_pull(1, _angles[0], tip_stiffness, tip_damping, step)
	_pull(2, _angles[1], tip_stiffness, tip_damping, step)
	_stretch_speed -= (_stretch * 256.0 + _stretch_speed * 9.0) * step
	_stretch += _stretch_speed * step


func _pull(link: int, target: float, speed: float, damp: float, step: float) -> void:
	_speeds[link] += ((target - _angles[link]) * speed * speed
			- _speeds[link] * 2.0 * damp * speed) * step
	_angles[link] += _speeds[link] * step


## The mirrored figure keeps its hair where it was in the room; then it swings home.
func _turn_around(side: float) -> void:
	_last_side = side
	_last_velocity.x = -_last_velocity.x
	for link in 3:
		_angles[link] = -_angles[link]
		_speeds[link] = -_speeds[link]
	_speeds[0] += turn_swing * signf(_angles[0])


func _bend_bones() -> void:
	var last := maxi(1, _bones.size() - 1)
	var stretched := 1.0 + clampf(_stretch, -14.0, 14.0) * 0.01
	var curled := 1.0 - open_curl * minf(1.0, absf(_angles[2]))
	var before := 0.0
	for i in _bones.size():
		var along := float(i) / last
		var turned := _swing_at(along)
		if i == 0:
			_bones[i].rotation = _rest_angles[i] + turned
		else:
			_bones[i].rotation = _rest_angles[i] * curled + turned - before
			_bones[i].position = _rest_places[i] * stretched
		before = turned


## A smooth curve through the three springs, softly held within the limits.
func _swing_at(along: float) -> float:
	var rest := 1.0 - along
	var swing := (rest * rest * _angles[0] + 2.0 * along * rest * _angles[1]
			+ along * along * _angles[2]) * lerpf(root_share, tip_share, along)
	swing += sin(_clock * 1.5 - along * 2.6) * breeze * along
	# Turning clockwise moves hanging hair to the left.
	var limit := limit_left if swing > 0.0 else limit_right
	return limit * tanh(swing / limit) if limit > 0.0 else 0.0


## The angle of a frame as it is in the drawing, whether or not that is mirrored.
func _tilt_of(frame: Transform2D) -> float:
	return (frame.x * Vector2(signf(frame.determinant()), 1.0)).angle()


func _next_bone(bone: Bone2D) -> Bone2D:
	for child in bone.get_children():
		if child is Bone2D and not child is SwingingChain:
			return child
	return null
