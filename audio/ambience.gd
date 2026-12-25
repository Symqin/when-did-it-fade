class_name Ambience
extends Node
## The quiet sound of each room: rain at the window, birds, the fans of an office.
##
## Every ambience is a player below this node, with its file and volume set there. A room
## that is not in the list is silent. Nothing is heard while time is frozen.

const _SILENT_DB := -60.0

## Which player belongs to which room.
@export var players: Dictionary[StringName, AudioStreamPlayer] = {}
## How long one room fades into the next.
@export_range(0.0, 10.0, 0.1, "suffix:s") var fade_seconds := 1.6
@export_range(0.0, 10.0, 0.1, "suffix:s") var freeze_seconds := 0.5

## Null in a silent room.
var _current: AudioStreamPlayer
var _is_frozen := false
var _fade: Tween
## The volumes that are set in the scene.
var _volumes: Dictionary[AudioStreamPlayer, float] = {}


func _ready() -> void:
	for player: AudioStreamPlayer in players.values():
		_volumes[player] = player.volume_db


func enter_room(room: StringName) -> void:
	_current = players.get(room)
	_fade_to_current(fade_seconds)


func set_frozen(is_frozen: bool) -> void:
	_is_frozen = is_frozen
	_fade_to_current(freeze_seconds)


func stop() -> void:
	if _fade != null:
		_fade.kill()
	for player in _volumes:
		player.stop()


func _fade_to_current(seconds: float) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween().set_parallel()
	# Something always has to move, also in a room without any sound.
	_fade.tween_interval(seconds)
	for player in _volumes:
		if player == _current and not _is_frozen:
			if not player.playing:
				player.volume_db = _SILENT_DB
				player.play()
			_fade.tween_property(player, "volume_db", _volumes[player], seconds) \
					.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		elif player.playing:
			_fade.tween_property(player, "volume_db", _SILENT_DB, seconds) \
					.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_fade.tween_callback(player.stop).set_delay(seconds)
