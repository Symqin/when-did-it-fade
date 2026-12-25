class_name SpotLayer
extends Control
## Holds the spots of the room that is shown.
##
## They leave the room for this place because the keyboard finds a control only when all
## its parents are controls too.

signal pressed(spot_id: StringName)

var _spots: Array[SpotButton] = []


## Takes over the spots of a room. Their container is a child of this layer already.
func receive(spots: Array[SpotButton]) -> void:
	_spots = spots
	for spot in _spots:
		spot.pressed.connect(pressed.emit.bind(spot.id))


## Only these can be pressed; those in done_ids look finished.
func offer(spots: Array[Spot], done_ids: Array[StringName]) -> void:
	withdraw()
	for spot in spots:
		var button := _find(spot.id)
		if button:
			button.offer(spot.label, spot.id in done_ids)
		else:
			push_error("The room has no spot '%s'" % spot.id)


func withdraw() -> void:
	for spot in _spots:
		spot.withdraw()


func hint(ids: Array[StringName]) -> void:
	for spot in _spots:
		if spot.id in ids:
			spot.hint(false)


func glimpse() -> void:
	for spot in _spots:
		spot.hint(true)


func clear() -> void:
	_spots = []
	for old in get_children():
		remove_child(old)
		old.queue_free()


func _find(id: StringName) -> SpotButton:
	for spot in _spots:
		if spot.id == id:
			return spot
	return null
