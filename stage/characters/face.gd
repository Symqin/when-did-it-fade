class_name Face
extends Node
## Shows the mood on the face. Blinks now and then, and hides every change in a blink.
## A new feeling starts with its strongest face, and the eyes open again soon after.
## The mouth moves while the character speaks; its rhythm is in speaking.tres.

@export var expressions: Expressions
@export var eyes: Sprite2D
## Brows and mouth are parts of the same picture; each shows its own region of it.
@export var brows: Sprite2D
@export var mouth: Sprite2D
## Seconds between two blinks.
@export_range(0.5, 20.0, 0.1) var shortest_pause := 1.6
@export_range(0.5, 20.0, 0.1) var longest_pause := 5.0
## How long the eyes stay as they are when a feeling has just come up.
@export_range(0.0, 10.0, 0.1, "suffix:s") var peak_seconds := 1.8

var mood: StringName
## Set by the animation "speak": the mouth has the other shape of its mood.
var is_mouth_talking := false:
	set(value):
		is_mouth_talking = value
		_show_mouth()

## Set by the animation "speak": 1 is the mouth as it is drawn, less is half closed.
var mouth_opening := 1.0:
	set(value):
		mouth_opening = value
		mouth.scale.y = _mouth_height * value

var _time_rate := 1.0
var _until_blink := randf_range(1.0, 3.0)
var _speech_left := 0.0
var _peak_left := 0.0
## The last feeling that was acted out; calming down in between does not count.
var _last_feeling: StringName

@onready var _blinking: AnimationPlayer = $Blinking
@onready var _speaking: AnimationPlayer = $Speaking
@onready var _mouth_height := mouth.scale.y


func _process(delta: float) -> void:
	if _peak_left > 0.0:
		_peak_left -= delta * _time_rate
		if _peak_left <= 0.0:
			_blink()
	else:
		_until_blink -= delta * _time_rate
		if _until_blink < 0.0 and expressions.closed_eyes.has(mood):
			_blink()
	if _speech_left > 0.0:
		_speech_left -= delta * _time_rate
		if _speech_left <= 0.0:
			be_quiet()


func set_time_rate(rate: float) -> void:
	_time_rate = rate
	_blinking.speed_scale = rate
	_speaking.speed_scale = rate


## Acts out a feeling. A new one is strongest at first.
func change_to(new_mood: StringName) -> void:
	var is_new := new_mood != _last_feeling
	_last_feeling = new_mood
	if is_new and expressions.peak_eyes.has(new_mood):
		_peak_left = peak_seconds
		mood = new_mood
		_blink()
	else:
		calm_down_to(new_mood)


## Changes the face without acting anything out.
func calm_down_to(new_mood: StringName) -> void:
	if new_mood != mood:
		_peak_left = 0.0
		mood = new_mood
		_blink()


## Moves the mouth for this long, or until be_quiet. While time is frozen it stays closed.
func speak(seconds: float) -> void:
	if _time_rate <= 0.0:
		return
	_speech_left = seconds
	_speaking.play(&"speak")


func be_quiet() -> void:
	_speech_left = 0.0
	_speaking.stop()
	is_mouth_talking = false
	mouth_opening = 1.0


## Called by the blink when the lids come down.
func close_eyes() -> void:
	if expressions.closed_eyes.has(mood):
		eyes.texture = expressions.closed_eyes[mood]


## Called by the blink while the eyes are closed.
func show_mood() -> void:
	var drawings := expressions.peak_eyes if _peak_left > 0.0 else expressions.eyes
	eyes.texture = drawings[mood]
	_show_mouth()


func _show_mouth() -> void:
	if mood:
		var mouths := expressions.talking_mouths if is_mouth_talking else expressions.mouths
		mouth.texture = mouths[mood]
		brows.texture = mouths[mood]


func _blink() -> void:
	_until_blink = randf_range(shortest_pause, longest_pause)
	if _blinking.is_playing() and _blinking.current_animation_position < 0.05:
		return
	_blinking.stop(true)
	_blinking.play(&"blink")
