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

@export_group("Frozen time")
@export_range(100.0, 20000.0, 10.0, "exp", "suffix:Hz") var frozen_cutoff_hz := 380.0
## Added to the volume of the chapter.
@export_range(-40.0, 0.0, 0.5, "suffix:dB") var frozen_extra_db := -5.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var freeze_seconds := 0.5

var _mood: MusicMood
var _melody_index := 0
var _is_frozen := false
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
	_melody.finished.connect(_rest.start)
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


func set_clock_ticking(is_ticking: bool) -> void:
	if is_ticking and not _ticking.playing:
		_ticking.play()
	elif not is_ticking:
		_ticking.stop()


func stop() -> void:
	_rest.stop()
	_melody.stop()
	_ticking.stop()


func _play_next() -> void:
	_play((_melody_index + 1) % melodies.size())


func _play(index: int) -> void:
	_rest.stop()
	_melody_index = index
	_melody.stream = melodies[index]
	_melody.play()


func _fade_to_mood(seconds: float) -> void:
	if _fade != null:
		_fade.kill()
	var volume_db := _mood.volume_db + (frozen_extra_db if _is_frozen else 0.0)
	var cutoff_hz := frozen_cutoff_hz if _is_frozen else _mood.cutoff_hz
	_fade = create_tween().set_parallel()
	_fade.tween_property(_melody, "volume_db", volume_db, seconds)
	_fade.tween_property(_filter, "cutoff_hz", cutoff_hz, seconds)
