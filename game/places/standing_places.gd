class_name StandingPlaces
extends Node2D
## A group of places, one for each character in a scene. Drag the markers in the editor.
##
## Everybody walks on the same line, so only the horizontal position counts.


## The horizontal place of each character, in room units. Later markers stand in front.
func by_actor() -> Dictionary[StringName, float]:
	var places: Dictionary[StringName, float] = {}
	for child in get_children():
		var place := child as StandingPlace
		if place != null:
			places[place.actor_id] = place.global_position.x
	return places
