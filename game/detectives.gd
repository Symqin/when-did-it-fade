class_name Detectives
extends Node
## Moves the characters about: alone, together, or one strolling after the other.
## Also takes the photos, because that is something the Photographer does.

## The light of the flash: from now on there is a photo.
signal flashed
signal _all_arrived

## The second detective stays this far from the first, in room units.
@export_range(0.0, 300.0, 1.0) var polite_distance := 92.0
## Closer than this, and the second detective moves.
@export_range(0.0, 300.0, 1.0) var too_close := 74.0
## Further than this, and the second detective follows.
@export_range(0.0, 600.0, 1.0) var too_far := 150.0
## A place this near to a wall is not used for the second detective.
@export_range(0.0, 100.0, 1.0) var wall_margin := 6.0
## The second detective sets off this much later.
@export_range(0.0, 3.0, 0.01, "suffix:s") var stroll_delay := 0.26

## The part of the room that somebody hides who stands at x = 0.
@export var hidden_part := Rect2(-34.0, 186.0, 68.0, 200.0)

@export_group("Taking a photo")
## From lifting the camera to the flash.
@export_range(0.0, 3.0, 0.01, "suffix:s") var aim_seconds := 0.52
## From the flash to lowering the camera.
@export_range(0.0, 3.0, 0.01, "suffix:s") var lower_camera_seconds := 0.42
## From the flash to the first words about the photo.
@export_range(0.0, 3.0, 0.01, "suffix:s") var after_flash_seconds := 0.62

## Places in the room that nobody should stand in front of, if it can be helped.
var keep_clear: Array[Rect2] = []

var _stage: StageView
## Where everybody stands or is walking to.
var _goals: Dictionary[StringName, float] = {}
## Goes up whenever somebody is sent somewhere, so that an older stroll is given up.
var _orders := 0


## Call once, before anything else.
func begin(stage: StageView) -> void:
	_stage = stage


## Only these characters are present, standing at these places.
func cast(places: Dictionary[StringName, float]) -> void:
	_stage.cast(places)
	_goals = places.duplicate()
	_orders += 1


## Brings in one more, or lets one go; the others stay where they are.
func change_cast(comes: StringName, x: float, leaves := &"") -> void:
	var places: Dictionary[StringName, float] = {}
	for id in _goals:
		if id != leaves:
			places[id] = _stage.actor(id).position.x
	if comes != &"":
		places[comes] = x
	cast(places)


## Nobody turns round who is not there.
func face(id: StringName, direction: int) -> void:
	if _goals.has(id):
		_stage.actor(id).facing = direction


## Await it to know when the character is there.
func walk(id: StringName, x: float) -> void:
	_goals[id] = clampf(x, StageView.MIN_X, StageView.MAX_X)
	await _stage.actor(id).walk_to(_goals[id])


## Await it to know when everybody who is there has arrived.
func walk_all(goals: Dictionary[StringName, float]) -> void:
	_orders += 1
	var still_walking: Array[StringName] = goals.keys().filter(
			func(id: StringName) -> bool: return _goals.has(id))
	for id in still_walking.duplicate():
		_walk_one_of(id, goals[id], still_walking)
	while not still_walking.is_empty():
		await _all_arrived


## One detective goes first and the other strolls after. Await it for the arrival of the first.
func lead(id: StringName, x: float) -> void:
	_goals[id] = clampf(x, StageView.MIN_X, StageView.MAX_X)
	_orders += 1
	_stroll_after(id)
	await _stage.actor(id).walk_to(_goals[id])


## Steps aside from wherever the detective is at this moment.
func lead_by(id: StringName, distance: float) -> void:
	lead(id, _stage.actor(id).position.x + distance)


func stop(id: StringName) -> void:
	walk(id, _stage.actor(id).position.x)


## Everybody stands as if nothing is going on.
func rest() -> void:
	for id in _goals:
		var actor := _stage.actor(id)
		actor.pose = Actor.Pose.NONE
		actor.is_talking = false
		actor.rest()


## While time is frozen nobody can lift the camera; only the flash is seen.
func take_photo(is_frozen := false, taker := Actor.PHOTOGRAPHER) -> void:
	if not is_frozen and taker == Actor.PHOTOGRAPHER:
		_stage.actor(Actor.PHOTOGRAPHER).pose = Actor.Pose.AIM
		await get_tree().create_timer(aim_seconds).timeout
		_lower_camera()
	Sound.play(Sound.Effect.SHUTTER)
	if not Motion.is_reduced:
		_stage.flash()
	flashed.emit()
	await get_tree().create_timer(after_flash_seconds).timeout


func _lower_camera() -> void:
	await get_tree().create_timer(lower_camera_seconds).timeout
	var photographer := _stage.actor(Actor.PHOTOGRAPHER)
	if photographer != null and photographer.pose == Actor.Pose.AIM:
		photographer.pose = Actor.Pose.NONE


func _walk_one_of(id: StringName, x: float, still_walking: Array[StringName]) -> void:
	await walk(id, x)
	still_walking.erase(id)
	if still_walking.is_empty():
		_all_arrived.emit()


func _stroll_after(leader: StringName) -> void:
	var follower := Actor.ARCHIVIST if leader == Actor.PHOTOGRAPHER else Actor.PHOTOGRAPHER
	if not _goals.has(follower):
		return
	var leader_goal := _goals[leader]
	var distance := absf(leader_goal - _goals[follower])
	if distance >= too_close and distance <= too_far and _hidden_from(_goals[follower]) == 0.0:
		return
	var goal := _place_beside(leader_goal, _stage.actor(follower).position.x)
	var order := _orders
	await get_tree().create_timer(stroll_delay).timeout
	if order == _orders and _stage.actor(follower) != null:
		walk(follower, goal)


## Where to look at a thing from: on the side of the middle of the room, unless something
## that nobody has seen yet would be hidden there.
func place_before(area: Rect2, distance: float) -> float:
	var middle := area.get_center().x
	var side := -1.0 if middle > Photo.ROOM_SIZE.x / 2.0 else 1.0
	var away := area.size.x / 2.0 + distance
	return _best_of([middle + side * away, middle - side * away])


## On the side where the follower already is, unless there is no room or it hides something.
func _place_beside(leader_goal: float, follower_x: float) -> float:
	var side := -1.0 if follower_x < leader_goal else 1.0
	var between := (polite_distance + too_far) / 2.0
	return _best_of([
		leader_goal + side * polite_distance, leader_goal - side * polite_distance,
		leader_goal + side * between, leader_goal - side * between,
		leader_goal + side * too_far, leader_goal - side * too_far])


## The first of the places that hides the least.
func _best_of(places: Array[float]) -> float:
	var best := places[0]
	var least := INF
	for x in places:
		if x < StageView.MIN_X + wall_margin or x > StageView.MAX_X - wall_margin:
			continue
		if _hidden_from(x) < least:
			best = x
			least = _hidden_from(x)
	return best


## How much is hidden by somebody who stands here: 1 for each thing in its whole width.
func _hidden_from(x: float) -> float:
	var body := Rect2(hidden_part.position + Vector2(x, 0.0), hidden_part.size)
	var hidden := 0.0
	for place in keep_clear:
		hidden += body.intersection(place).size.x / place.size.x
	return hidden
