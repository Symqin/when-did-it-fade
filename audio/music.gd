class_name Music
extends Node
## The melodies of the game, one after the other with a rest between them. They move away
## from the listener, chapter by chapter.

const BUS := &"Music"
## Place of the low-pass filter among the effects of the bus.
const FILTER_INDEX := 0

## Played in this order, again and again. The first one belongs to the title and the end.
@export var melodies: Array[AudioStream] = []
## One mood for each chapter; later chapters use the last one.
@export var moods: Array[MusicMood] = []
## How long the melody takes to change from one mood to the next.
@export_range(0.0, 10.0, 0.1, "suffix:s") var mood_seconds := 3.0

@export_group("Silence")
## How long the melody takes to disappear, and to come back.
@export_range(0.0, 10.0, 0.1, "suffix:s") var hush_seconds := 1.5
@export_range(0.0, 10.0, 0.1, "suffix:s") var return_seconds := 2.0
## So quiet that nobody hears it stop.
@export_range(-80.0, -20.0, 1.0, "suffix:dB") var silent_db := -50.0

@export_group("Frozen time")
@export_range(100.0, 20000.0, 10.0, "exp", "suffix:Hz") var frozen_cutoff_hz := 380.0
## Added to the volume of the chapter.
@export_range(-40.0, 0.0, 0.5, "suffix:dB") var frozen_extra_db := -5.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var freeze_seconds := 0.5

var _mood: MusicMood
var _melody_index := 0
var _is_frozen := false
var _is_hushed := false
var _fade: Tween
var _filter: AudioEffectLowPassFilter

@onready var _melody: AudioStreamPlayer = %Melody
@onready var _ticking: AudioStreamPlayer = %Ticking
@onready var _rest: Timer = %Rest


func _ready() -> void:
	_mood = moods[0]
	_filter = AudioServer.get_bus_effect(AudioServer.get_bus_index(BUS), FILTER_INDEX)
	_filter.cutoff_hz = _mood.cutoff_hz
	_melody.volume_db = _mood.volume_db
	_melody.finished.connect(_on_melody_finished)
	_rest.timeout.connect(_play_next)
	restart()


func restart() -> void:
	_play(0)


func set_chapter_mood(chapter_index: int) -> void:
	_mood = moods[clampi(chapter_index, 0, moods.size() - 1)]
	_fade_to_mood(mood_seconds)


func set_frozen(is_frozen: bool) -> void:
	_is_frozen = is_frozen
	_fade_to_mood(freeze_seconds)


## Real silence, until resume() or restart(). The melody waits where it is.
func hush() -> void:
	_is_hushed = true
	_rest.stop()
	_fade_to_mood(hush_seconds)


## Goes on after a silence. Without one, nothing changes.
func resume() -> void:
	if not _is_hushed:
		return
	if _melody.has_stream_playback():
		_end_hush()
	else:
		_play_next()


func set_clock_ticking(is_ticking: bool) -> void:
	if is_ticking and not _ticking.playing:
		_ticking.play()
	elif not is_ticking:
		_ticking.stop()


func stop() -> void:
	_rest.stop()
	_melody.stop()
	_ticking.stop()


## In a silence nothing starts by itself.
func _on_melody_finished() -> void:
	if not _is_hushed:
		_rest.start()


func _play_next() -> void:
	_play((_melody_index + 1) % melodies.size())


func _play(index: int) -> void:
	_rest.stop()
	_melody_index = index
	_melody.stream = melodies[index]
	if _is_hushed:
		_end_hush()
	_melody.play()


func _end_hush() -> void:
	_is_hushed = false
	_melody.stream_paused = false
	_fade_to_mood(return_seconds)


func _fade_to_mood(seconds: float) -> void:
	if _fade != null:
		_fade.kill()
	var volume_db := _mood.volume_db + (frozen_extra_db if _is_frozen else 0.0)
	if _is_hushed:
		volume_db = silent_db
	var cutoff_hz := frozen_cutoff_hz if _is_frozen else _mood.cutoff_hz
	_fade = create_tween().set_parallel()
	if _melody.volume_db <= silent_db:
		# Out of a silence it can be heard from the start.
		_fade.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_fade.tween_property(_melody, "volume_db", volume_db, seconds)
	_fade.tween_property(_filter, "cutoff_hz", cutoff_hz, seconds)
	if _is_hushed:
		_fade.chain().tween_callback(_melody.set_stream_paused.bind(true))
