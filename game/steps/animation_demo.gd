class_name AnimationDemo
extends Node
## One action in the animation viewer. Freeing this node ends the action.

## A short rest at each end of the room.
@export_range(0.0, 5.0, 0.01, "suffix:s") var turn_seconds := 0.3
## From lifting the camera to the flash.
@export_range(0.0, 5.0, 0.01, "suffix:s") var aim_seconds := 0.56
@export_range(0.0, 5.0, 0.01, "suffix:s") var lower_camera_seconds := 0.5
## How long the fright lasts.
@export_range(0.0, 5.0, 0.01, "suffix:s") var surprise_seconds := 0.9

@export_group("In slow motion")
@export_range(0.0, 10.0, 0.01, "suffix:s") var slow_aim_seconds := 1.7
@export_range(0.0, 10.0, 0.01, "suffix:s") var slow_surprise_seconds := 2.6

var _stage: StageView
var _detectives: Detectives
var _is_slow: bool
var _photographer: Actor
var _archivist: Actor

@onready var _left_places: StandingPlaces = %LeftPlaces
@onready var _right_places: StandingPlaces = %RightPlaces


## Call once, before play.
func begin(stage: StageView, detectives: Detectives, is_slow: bool) -> void:
	_stage = stage
	_detectives = detectives
	_is_slow = is_slow
	_photographer = stage.actor(Actor.PHOTOGRAPHER)
	_archivist = stage.actor(Actor.ARCHIVIST)


## The names are the values in story/data/animation_viewer.json.
func play(action: StringName) -> void:
	_detectives.rest()
	_show_moods(&"excited", &"tired")
	if action == &"walk":
		_walk_up_and_down()
		return
	_detectives.stop(Actor.PHOTOGRAPHER)
	_detectives.stop(Actor.ARCHIVIST)
	match action:
		&"aim":
			_take_photo()
		&"think":
			_archivist.pose = Actor.Pose.THINK
			_show_moods(&"think", &"think")
		&"surprise":
			_surprise()
		&"sad":
			_set_poses(Actor.Pose.SAD)
			_show_moods(&"tired", &"cry")
		&"talk":
			_photographer.is_talking = true
			_photographer.set_mood(&"happy")


func _walk_up_and_down() -> void:
	while true:
		await _detectives.walk_all({
			Actor.PHOTOGRAPHER: _place_across_the_room(_photographer),
			Actor.ARCHIVIST: _place_across_the_room(_archivist),
		})
		await _wait(turn_seconds)


func _place_across_the_room(actor: Actor) -> float:
	var is_on_the_right := actor.position.x > Photo.ROOM_SIZE.x / 2.0
	var places := _left_places if is_on_the_right else _right_places
	return places.by_actor()[actor.id]


func _take_photo() -> void:
	_photographer.pose = Actor.Pose.AIM
	await _wait(slow_aim_seconds if _is_slow else aim_seconds)
	Sound.play(Sound.Effect.SHUTTER)
	if not Motion.is_reduced:
		_stage.flash()
	await _wait(lower_camera_seconds)
	_photographer.pose = Actor.Pose.NONE


func _surprise() -> void:
	_set_poses(Actor.Pose.STARTLE)
	_show_moods(&"shock", &"shock")
	await _wait(slow_surprise_seconds if _is_slow else surprise_seconds)
	_set_poses(Actor.Pose.NONE)


func _set_poses(pose: Actor.Pose) -> void:
	_photographer.pose = pose
	_archivist.pose = pose


func _show_moods(photographer_mood: StringName, archivist_mood: StringName) -> void:
	_photographer.set_mood(photographer_mood)
	_archivist.set_mood(archivist_mood)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
