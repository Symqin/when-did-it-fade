extends Node2D
## Shows every character in every mood and pose, moving. Run the scene and look.
##
## Below them: one walk of each character in a strip, from the start to standing still
## after a turn, so that sliding feet and stiff hair are easy to see. Time stops for each
## picture of the strip when its moment has come.

const COLUMN_WIDTH := 86.0
const ROW_HEIGHT := 212.0
const FIRST_COLUMN := 45.0
## Seconds between two pictures of the strip.
const STRIP_INTERVAL := 0.16
const STRIP_LENGTH := 13
const WALK_START := 300.0
const WALK_DISTANCE := 130.0
## When the character is told to turn back, in pictures.
const TURN_BACK_AT := 8

const MOODS: Array[StringName] = [
	&"excited", &"happy", &"soft", &"think", &"tired", &"cry", &"shock"]
const POSES: Array[Actor.Pose] = [
	Actor.Pose.AIM, Actor.Pose.THINK, Actor.Pose.REACH, Actor.Pose.STARTLE, Actor.Pose.SAD,
	Actor.Pose.BEND]

@export var characters: Array[PackedScene] = []


func _ready() -> void:
	get_window().size_changed.connect(_fit_window)
	_fit_window()
	for row in characters.size():
		_add_moods_and_poses(characters[row], row)
		for column in STRIP_LENGTH:
			_add_walk(characters[row], row + characters.size(), column)


func _fit_window() -> void:
	var size := Vector2(
			FIRST_COLUMN + COLUMN_WIDTH * STRIP_LENGTH, ROW_HEIGHT * characters.size() * 2.0)
	var fitted := get_viewport_rect().size / size
	scale = Vector2.ONE * minf(fitted.x, fitted.y)


func _add_moods_and_poses(character: PackedScene, row: int) -> void:
	for column in MOODS.size() + POSES.size() + 1:
		var actor := _add_actor(character, row, column)
		if column < MOODS.size():
			actor.set_mood(MOODS[column])
		elif column < MOODS.size() + POSES.size():
			actor.pose = POSES[column - MOODS.size()]
		else:
			actor.is_talking = true
			actor.speak(3600.0)


func _add_walk(character: PackedScene, row: int, column: int) -> void:
	var actor := _add_actor(character, row, column)
	actor.walk_to(WALK_START + WALK_DISTANCE)
	if column > TURN_BACK_AT:
		await get_tree().create_timer(TURN_BACK_AT * STRIP_INTERVAL).timeout
		actor.walk_to(WALK_START)
		await get_tree().create_timer((column - TURN_BACK_AT) * STRIP_INTERVAL).timeout
	else:
		await get_tree().create_timer(maxf(0.01, column * STRIP_INTERVAL)).timeout
	actor.set_time_rate(0.0)
	# The strip shows one place of the floor; the way that was walked is taken off again.
	actor.get_parent().position.x -= actor.position.x - WALK_START


## Each one walks on a floor of its own, which is moved to its place on the sheet.
func _add_actor(character: PackedScene, row: int, column: int) -> Actor:
	var ground := Node2D.new()
	ground.position = Vector2(
			FIRST_COLUMN + column * COLUMN_WIDTH - WALK_START, ROW_HEIGHT * (row + 1) - 8.0)
	add_child(ground)
	var actor: Actor = character.instantiate()
	ground.add_child(actor)
	actor.enter_at(WALK_START)
	return actor
