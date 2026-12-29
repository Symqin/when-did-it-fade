extends Node
## Plays every sound of the game. Autoload "Sound", which is the scene sound.tscn.
##
## Each sound is a player in that scene, with its files, volume and pitch set there.
## CONTRACT: other folders use only what is declared here.

enum Effect {
	SHUTTER, CLICK, SELECT, PAGE, PAPER_OPEN, PAPER_PLACE,
	RIGHT, WRONG, CURTAIN, PENCIL, PIN, CHALK, FIRM_CHALK,
}

const MASTER_BUS_INDEX := 0
const MUSIC_BUS := &"Music"
const EFFECTS_BUS := &"Effects"
const VOICES_BUS := &"Voices"
## The same effect asked for twice within this time is heard once.
const REPEAT_GUARD_SECONDS := 0.05
## The audio thread needs this long to let go of sounds that were stopped.
const SHUT_DOWN_SECONDS := 0.25

## Which player belongs to which effect.
@export var effect_players: Dictionary[Effect, AudioStreamPlayer] = {}
## The steps of each character, by the id of the character.
@export var footstep_players: Dictionary[StringName, AudioStreamPlayer] = {}
## Only the detectives are heard, by the id of the speaker.
@export var voices: Dictionary[StringName, Voice] = {}

@onready var _music: Music = %Music
@onready var _ambience: Ambience = %Ambience


func play(effect: Effect) -> void:
	var player := effect_players[effect]
	if player.playing and player.get_playback_position() < REPEAT_GUARD_SECONDS:
		return
	player.play()


func play_footstep(actor_id: StringName) -> void:
	footstep_players[actor_id].play()


## A laugh, a sigh or a short word. The Voices in the scene list what each speaker has.
func react(speaker: StringName, reaction: StringName) -> void:
	voices[speaker].react(reaction)


func hush() -> void:
	for voice: Voice in voices.values():
		voice.stop()


## The music gets sparser and further away with every chapter. 0 is the title and chapter 1.
func set_chapter_mood(chapter_index: int) -> void:
	_music.set_chapter_mood(chapter_index)


## Starts with the first melody again, also when the music just takes a rest.
func restart_music() -> void:
	_music.restart()


## Real silence. It lasts until resume_music() or restart_music(), so whoever asks for it must
## call one of them; the title does as well, for players who leave in between.
func hush_music() -> void:
	_music.hush()


func resume_music() -> void:
	_music.resume()


## The rain, birds or fans of this room; silence for a room without any.
func enter_room(room: StringName) -> void:
	_ambience.enter_room(room)


## Frozen time: the music sounds far away, and the room is silent.
func set_frozen(is_frozen: bool) -> void:
	_music.set_frozen(is_frozen)
	_ambience.set_frozen(is_frozen)


## No clock in the story ticks, until the case is closed.
func set_clock_ticking(is_ticking: bool) -> void:
	_music.set_clock_ticking(is_ticking)


func set_enabled(is_on: bool) -> void:
	AudioServer.set_bus_mute(MASTER_BUS_INDEX, not is_on)


## All from 0 to 1.
func set_volumes(music: float, effects: float, voice: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(MUSIC_BUS), music)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(EFFECTS_BUS), effects)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(VOICES_BUS), voice)


func is_enabled() -> bool:
	return not AudioServer.is_bus_mute(MASTER_BUS_INDEX)


## Await it before quitting; Godot reports sounds that still play at the end as leaks.
func shut_down() -> void:
	_music.stop()
	_ambience.stop()
	hush()
	for player: AudioStreamPlayer in effect_players.values() + footstep_players.values():
		player.stop()
	await get_tree().create_timer(SHUT_DOWN_SECONDS, true, false, true).timeout
