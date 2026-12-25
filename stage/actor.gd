class_name Actor
extends Node2D
## A jointed paper character that walks, gestures and shows feelings.
##
## This script only follows orders. The postures and movements are animations of the scene
## (stage/characters/*.tscn), blended by its AnimationTree.
## CONTRACT: other folders use only what is declared here.

signal arrived
## A foot touched the ground.
signal stepped

enum Pose { NONE, AIM, THINK, REACH, STARTLE, SAD, BEND, PULL }

const PHOTOGRAPHER := &"photographer"
const ARCHIVIST := &"archivist"
const WOMAN := &"woman"

const _POSE_ANIMATIONS: Dictionary[Pose, StringName] = {
	Pose.AIM: &"aim", Pose.THINK: &"think", Pose.REACH: &"reach",
	Pose.STARTLE: &"startle", Pose.SAD: &"sad",
	Pose.BEND: &"bend", Pose.PULL: &"pull",
}
## Seconds it takes to get into a posture: a shock is quick, grief is slow. All others take
## the time that is set in the AnimationTree.
const _POSTURE_SECONDS: Dictionary[StringName, float] = {
	&"startle": 0.16, &"mood_shock": 0.18, &"reach": 0.42, &"think": 0.42, &"bend": 0.5,
	&"pull": 0.9,
	&"sad": 0.75, &"mood_cry": 0.6, &"mood_tired": 0.6, &"mood_soft": 0.45,
}
const _LONGEST_FRAME := 0.05
## Turning around is not worth it for a shorter way, in room units.
const _TURNING_DISTANCE := 3.0
## Steps are heard above this part of the full walk.
const _AUDIBLE_WALK := 0.3
## Slow walking takes shorter steps, down to this part of a full one.
const _SHORTEST_STEP := 0.35
## How fast talking and waving begin and end.
const _GESTURE_SPEED := 6.0
## Listeners need a moment before they react.
const _LISTEN_SPEED := 2.2

@export var id: StringName
## The feeling the character has when nothing is going on.
@export var resting_mood: StringName
## Waves while talking in this mood; empty for never.
@export var waving_mood: StringName
## Room units per second.
@export_range(20.0, 400.0, 1.0) var top_speed := 120.0
## How much of the posture of a mood is lost in a walk.
@export_range(0.0, 1.0, 0.01) var posture_lost_in_walk := 0.6

## What this character can carry; every hand has its own drawing of it.
@export var held_things: Array[CanvasItem] = []

## Changing the pose blends softly into it.
var pose := Pose.NONE
var is_talking := false
## Leans in and nods while somebody else speaks.
var is_listening := false
## 1 looks to the right, -1 to the left.
var facing := 1

var _time_rate := 1.0
var _talk := 0.0
var _listen := 0.0
var _wave := 0.0
var _posture: StringName
## A new posture waits until the last change is finished, so that nothing ever jumps.
var _posture_change_left := 0.0
## How far one cycle of the walk animation carries the figure, in room units.
var _cycle_length := 0.0
var _swinging: Array[SwingingChain] = []
## Everything on the character that moves by itself.
var _moving_parts: Array[Node] = []

@onready var _course := WalkCourse.new(top_speed)
@onready var _figure: Node2D = %Figure
@onready var _figure_size := _figure.scale
@onready var _face: Face = %Face
@onready var _animations: AnimationPlayer = %AnimationPlayer
@onready var _tree: AnimationTree = %AnimationTree
@onready var _posture_change: AnimationNodeTransition = (
		(_tree.tree_root as AnimationNodeBlendTree).get_node(&"Posture"))
@onready var _usual_change_time := _posture_change.xfade_time


func _ready() -> void:
	_course.arrived.connect(arrived.emit)
	_course.stopping.connect(_tree.set.bind(
			&"parameters/Stop/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE))
	_cycle_length = _measure_walk_cycle()
	_swinging.assign(find_children("*", "SwingingChain"))
	_moving_parts = find_children("*").filter(
			func(part: Node) -> bool: return part.has_method(&"set_time_rate"))
	_tree.set(&"parameters/IdleStart/seek_request", randf() * 6.0)
	_face.mood = resting_mood
	_face.show_mood()
	_course.place_at(position.x, facing)
	_take_posture()
	_apply()


func _process(delta: float) -> void:
	if not visible or _time_rate <= 0.0:
		return
	var time := minf(delta, _LONGEST_FRAME) * _time_rate
	_course.advance(time, facing)
	var is_waving := is_talking and pose == Pose.NONE and _face.mood == waving_mood
	var part := 1.0 - exp(-time * _GESTURE_SPEED)
	_talk = lerpf(_talk, 1.0 if is_talking else 0.0, part)
	_listen = lerpf(
			_listen, 1.0 if is_listening else 0.0, 1.0 - exp(-time * _LISTEN_SPEED))
	_wave = lerpf(_wave, 1.0 if is_waving else 0.0, part)
	_posture_change_left -= time
	if _posture_change_left <= 0.0:
		_take_posture()
	_apply()
	_tree.advance(time)


## 1 is normal, 0 stops everything that moves on the character.
func set_time_rate(rate: float) -> void:
	if rate == _time_rate:
		return
	_time_rate = rate
	for part in _moving_parts:
		part.call(&"set_time_rate", rate)


## Shows a feeling: excited, happy, soft, think, tired, cry or shock. Blinks on the change.
func set_mood(mood: StringName) -> void:
	if _face.expressions.has(mood):
		_face.change_to(mood)


## Carries something, or puts it down.
func hold(is_holding: bool) -> void:
	for thing in held_things:
		thing.visible = is_holding


## The feeling the character has when nothing is going on.
func rest() -> void:
	_face.calm_down_to(resting_mood)


## Moves the mouth for this long, or until it is told to be quiet.
func speak(seconds: float) -> void:
	_face.speak(seconds)


func be_quiet() -> void:
	_face.be_quiet()


## Walks to x in room units. Await it to know when the character is there; a new order
## ends the earlier one, so waiting never hangs.
func walk_to(x: float) -> void:
	_course.finish()
	var target := clampf(x, StageView.MIN_X, StageView.MAX_X)
	if not visible:
		# Nobody sees the way, and time does not pass for those who are not present.
		place_at(target)
		return
	if absf(target - position.x) > _TURNING_DISTANCE:
		facing = 1 if target > position.x else -1
	_course.head_for(target)
	if not _course.is_near(target):
		await arrived


## Puts the character at x without walking.
func place_at(x: float) -> void:
	_course.finish()
	_course.place_at(x, facing)
	_apply()
	for chain in _swinging:
		chain.settle()


# --- only for the stage ---

## Appears at x, calm and looking to the right.
func enter_at(x: float) -> void:
	pose = Pose.NONE
	is_talking = false
	is_listening = false
	be_quiet()
	facing = 1
	rest()
	place_at(x)
	_take_posture()
	# The change from the last posture is over before anybody sees it.
	_tree.advance(_posture_change.xfade_time)
	show()


## Disappears. Whoever awaits walk_to goes on.
func leave() -> void:
	hide()
	_course.finish()


# --- inside ---

## Called by the walk animation when a foot comes down.
func _on_foot_down() -> void:
	if _course.amount > _AUDIBLE_WALK:
		stepped.emit()


func _apply() -> void:
	position.x = _course.x
	_figure.scale.x = _figure_size.x * _course.paper_width()
	var walking := _course.amount
	var step := _cycle_length * maxf(walking, _SHORTEST_STEP)
	_tree.set(&"parameters/WalkSpeed/scale", absf(_course.velocity) / step)
	_tree.set(&"parameters/Walk/blend_amount", walking)
	_tree.set(&"parameters/PostureInWalk/blend_amount", walking * posture_lost_in_walk)
	_tree.set(&"parameters/Idle/add_amount", 1.0 - walking)
	_tree.set(&"parameters/Talk/add_amount", _talk)
	_tree.set(&"parameters/Listen/add_amount", _listen * (1.0 - walking))
	if waving_mood:
		_tree.set(&"parameters/Wave/blend_amount", _wave * (1.0 - walking))


func _take_posture() -> void:
	var wanted := StringName("mood_" + _face.mood)
	if pose != Pose.NONE and _animations.has_animation(_POSE_ANIMATIONS[pose]):
		wanted = _POSE_ANIMATIONS[pose]
	if wanted != _posture:
		_posture = wanted
		_posture_change.xfade_time = _POSTURE_SECONDS.get(wanted, _usual_change_time)
		_posture_change_left = _posture_change.xfade_time
		_tree.set(&"parameters/Posture/transition_request", String(wanted))


## Read from the animation, so that planted feet hold however it is edited: in the first
## half of the walk the left foot stands on the floor and the body passes over it.
func _measure_walk_cycle() -> float:
	var walk := _animations.get_animation(&"walk")
	var foot := NodePath(str(get_path_to(%FootLeft)) + ":position:x")
	var track := walk.find_track(foot, Animation.TYPE_BEZIER)
	var way := (walk.bezier_track_interpolate(track, 0.0)
			- walk.bezier_track_interpolate(track, walk.length / 2.0))
	return absf(way) * 2.0 * _figure_size.y / walk.length
