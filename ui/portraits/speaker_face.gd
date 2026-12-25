class_name SpeakerFace
extends AspectRatioContainer
## The face of one speaker. The drawings lie in View, which shows only the part inside it.

## The drawing for every mood. Empty for somebody who has only one face.
@export var moods: Dictionary[StringName, Texture2D] = {}
## The drawing for a feeling that has just come up. A mood may do without.
@export var peaks: Dictionary[StringName, Texture2D] = {}
## As long as on the stage.
@export_range(0.0, 10.0, 0.1, "suffix:s") var peak_seconds := 1.8

var _peak: Tween


func show_mood(mood: StringName, is_new_feeling := false) -> void:
	if _peak != null:
		_peak.kill()
	if moods.has(mood):
		if is_new_feeling and peaks.has(mood):
			_show(peaks[mood])
			_peak = create_tween()
			_peak.tween_callback(_show.bind(moods[mood])).set_delay(peak_seconds)
		else:
			_show(moods[mood])
	elif not moods.is_empty():
		push_warning("%s has no mood '%s'" % [name, mood])


func _show(drawing: Texture2D) -> void:
	(%Drawing as TextureRect).texture = drawing
