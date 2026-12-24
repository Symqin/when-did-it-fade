extends Node
## Plays every sound of the game. Autoload "Sound", which is the scene sound.tscn.
##
## Each sound is a player in that scene, with its files, volume and pitch set there.
## CONTRACT: other folders use only what is declared here.

enum Effect {
	SHUTTER, CLICK, SELECT, PAGE, PAPER_OPEN, PAPER_PLACE,
	RIGHT, WRONG, CURTAIN, PENCIL, PIN,
}

const MASTER_BUS_INDEX := 0
## The same effect asked for twice within this time is heard once.
const REPEAT_GUARD_SECONDS := 0.05
## The audio thread needs this long to let go of sounds that were stopped.
const SHUT_DOWN_SECONDS := 0.25

## Which player belongs to which effect.
@export var effect_players: Dictionary[Effect, AudioStreamPlayer] = {}
## The steps of each character, by the id of the character.
@export var footstep_players: Dictionary[StringName, AudioStreamPlayer] = {}

@onready var _music: Music = %Music


func play(effect: Effect) -> void:
	var player := effect_players[effect]
	if player.playing and player.get_playback_position() < REPEAT_GUARD_SECONDS:
		return
	player.play()


func play_footstep(actor_id: StringName) -> void:
	footstep_players[actor_id].play()


## The music gets sparser and further away with every chapter. 0 is the title and chapter 1.
func set_chapter_mood(chapter_index: int) -> void:
	_music.set_chapter_mood(chapter_index)


## Frozen time: the music sounds far away.
func set_frozen(is_frozen: bool) -> void:
	_music.set_frozen(is_frozen)


## No clock in the story ticks, until the case is closed.
func set_clock_ticking(is_ticking: bool) -> void:
	_music.set_clock_ticking(is_ticking)


func set_enabled(is_on: bool) -> void:
	AudioServer.set_bus_mute(MASTER_BUS_INDEX, not is_on)


func is_enabled() -> bool:
	return not AudioServer.is_bus_mute(MASTER_BUS_INDEX)


## Await it before quitting; Godot reports sounds that still play at the end as leaks.
func shut_down() -> void:
	_music.stop()
	for player: AudioStreamPlayer in effect_players.values() + footstep_players.values():
		player.stop()
	await get_tree().create_timer(SHUT_DOWN_SECONDS, true, false, true).timeout
