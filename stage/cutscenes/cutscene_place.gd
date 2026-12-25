class_name CutscenePlace
extends Control
## Where cutscenes are shown, in front of the room. A press skips one, but only while the note
## that says so is seen: the first press brings it, so that nobody loses a scene by mistake.
## At the first cutscene it comes by itself.

## Every cutscene by its id.
@export var scenes: Dictionary[StringName, PackedScene] = {}

## Null while there is none.
var _scene: Cutscene
var _is_playing := false
var _knows_how_to_skip := false

@onready var _picture: Control = %CutscenePicture
@onready var _note_player: AnimationPlayer = %SkipNotePlayer


func _unhandled_input(event: InputEvent) -> void:
	if _is_playing and event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_ask_to_skip()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if _is_playing:
			_ask_to_skip()


## Whether the story may name this cutscene. Its file has the name of its id.
static func has_scene(id: StringName) -> bool:
	return ResourceLoader.exists("res://stage/cutscenes/%s.tscn" % id)


## Await it. The ids are in the scene of this script.
func play(id: StringName) -> void:
	clear()
	_scene = scenes[id].instantiate()
	_picture.add_child(_scene)
	_is_playing = true
	show()
	if not _knows_how_to_skip:
		_knows_how_to_skip = true
		_note_player.play(&"show")
	await _scene.finished
	_is_playing = false
	_note_player.play(&"RESET")
	if not _scene.stays_at_the_end:
		clear()


func clear() -> void:
	hide()
	_is_playing = false
	_note_player.play(&"RESET")
	if _scene:
		var old := _scene
		_scene = null
		old.queue_free()


func _ask_to_skip() -> void:
	if _note_player.is_playing():
		_scene.skip()
	else:
		_note_player.play(&"show")
