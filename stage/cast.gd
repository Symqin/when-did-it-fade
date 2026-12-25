class_name Cast
extends Node2D
## The characters on the stage: brings them in, sends them away and finds them.

## A foot of this character touched the ground.
signal stepped(actor_id: StringName)

## Everybody who can walk through the rooms, by id.
@export var character_scenes: Dictionary[StringName, PackedScene] = {}

var _time_rate := 1.0
## Everybody who was ever present. Those who left are hidden and not freed, so that an
## order from an interrupted scene never reaches a freed object.
var _actors: Dictionary[StringName, Actor] = {}


## Makes exactly these characters present, standing at the given places.
func gather(places: Dictionary[StringName, float]) -> void:
	for id in _actors:
		if not places.has(id):
			_actors[id].leave()
	for id in places:
		if not _actors.has(id):
			_add(id)
		_actors[id].enter_at(places[id])
		# Those named later stand in front.
		_actors[id].move_to_front()


## Null when that character is not present.
func find(id: StringName) -> Actor:
	var known: Actor = _actors.get(id)
	return known if known and known.visible else null


func set_time_rate(rate: float) -> void:
	_time_rate = rate
	for actor: Actor in _actors.values():
		actor.set_time_rate(rate)


func _add(id: StringName) -> void:
	var actor: Actor = character_scenes[id].instantiate()
	actor.stepped.connect(stepped.emit.bind(id))
	_actors[id] = actor
	add_child(actor)
	actor.set_time_rate(_time_rate)
