class_name Portrait
extends MarginContainer
## Holds the face of whoever speaks.

@export var faces: Dictionary[StringName, PackedScene] = {}

var _shown: StringName
var _face: SpeakerFace
## The last mood of everybody who has spoken.
var _last_feelings: Dictionary[StringName, StringName] = {}


## id: a speaker or a suspect. Suspects have no moods.
func show_face(id: StringName, mood := &"") -> void:
	if id != _shown:
		_change_face(id)
	if _face:
		_face.show_mood(mood)


## As show_face, but a new feeling starts with its strongest face.
func act(id: StringName, mood: StringName) -> void:
	show_face(id, mood)
	if _face and mood and _last_feelings.get(id) != mood:
		_last_feelings[id] = mood
		_face.show_mood(mood, true)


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
