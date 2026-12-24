class_name Portrait
extends MarginContainer
## Holds the face of whoever speaks.

@export var faces: Dictionary[StringName, PackedScene] = {}

var _shown: StringName
var _face: SpeakerFace


## id: a speaker or a suspect. Suspects have no moods.
func show_face(id: StringName, mood := &"") -> void:
	if id != _shown:
		_change_face(id)
	if _face:
		_face.show_mood(mood)


func _change_face(id: StringName) -> void:
	_shown = id
	if _face:
		_face.queue_free()
		_face = null
	if not faces.has(id):
		push_warning("There is no face for '%s'" % id)
		return
	_face = faces[id].instantiate()
	add_child(_face)
