@tool
class_name GroundShadow
extends Sprite2D
## A shadow on the floor that stays under something and fades when that is lifted.

## What throws the shadow.
@export var caster: Node2D
## Beside the caster, in room units.
@export_range(-40.0, 40.0, 0.1) var beside := 0.0
## At this height above its place in the scene the shadow is gone; 0 never fades.
@export_range(0.0, 40.0, 0.5) var gone_at := 0.0
## Where the caster is when it touches the floor, in room units.
@export_range(-200.0, 0.0, 0.1) var touching_y := 0.0


func _process(_delta: float) -> void:
	if not caster:
		return
	var floor_plane: Node2D = get_parent()
	var place := floor_plane.global_transform.affine_inverse() * caster.global_position
	position.x = place.x + beside
	if gone_at > 0.0:
		self_modulate.a = clampf(1.0 - (touching_y - place.y) / gone_at, 0.0, 1.0)
