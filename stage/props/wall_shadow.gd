class_name WallShadow
extends Sprite2D
## The shadow of one character on the wall. It walks, nods and turns round with that character,
## and is not there when the character is not.
##
## The pivot of the drawing is at the feet.

## Further apart than this, two shadows do not feel each other, in room units.
const _FAR := 220.0
## This near, they lean towards each other as much as they can.
const _NEAR := 110.0

## Who throws the shadow.
@export var caster_id: StringName
## Beside the caster, in room units.
@export_range(-100.0, 100.0, 1.0) var beside := 0.0
## How high the head is while the caster stands still, in room units.
@export_range(-300.0, 0.0, 0.5) var head_height := -190.0

@onready var _size := scale
@onready var _floor := position.y


## closeness: how much of the way to the other one the shadow goes; at 0.5 they are one.
func follow(caster: Actor, other: Actor, closeness: float) -> void:
	visible = caster != null
	if not caster:
		return
	var head := caster.head_place()
	position.x = caster.position.x + beside
	if other:
		var way := other.position.x - caster.position.x
		position.x += way * closeness * smoothstep(_FAR, _NEAR, absf(way))
	position.y = _floor + (head.y - head_height) * _size.y
	rotation = head.x / absf(head_height) * 0.5
	scale.x = _size.x * caster.turned()
