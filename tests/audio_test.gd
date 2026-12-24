class_name AudioTest
extends Node
## Every sound the game asks for has a player with something to play, and the music follows.

const CHARACTERS: Array[StringName] = [Actor.PHOTOGRAPHER, Actor.ARCHIVIST, Actor.WOMAN]


func run(check: Check) -> void:
	for effect_name: String in Sound.Effect:
		_test_player(check, Sound.effect_players.get(Sound.Effect[effect_name]), effect_name)
	for id in CHARACTERS:
		var player: AudioStreamPlayer = Sound.footstep_players.get(id)
		_test_player(check, player, "steps of " + id)
		check.is_true(player.stream is AudioStreamRandomizer, "steps of %s vary" % id)
	await _test_music(check)


func _test_player(check: Check, player: AudioStreamPlayer, what: String) -> void:
	check.is_true(player != null and player.stream != null, "a sound for " + what)
	check.is_true(player != null and player.bus == &"Effects", "the right bus for " + what)


func _test_music(check: Check) -> void:
	var music: Music = Sound.get_node("Music")
	var melody: AudioStreamPlayer = music.get_node("Melody")
	var ticking: AudioStreamPlayer = music.get_node("Ticking")
	check.are_equal(
			music.moods.size(), StoryLibrary.load_all().chapters.size(), "a mood for each chapter")
	check.is_true(melody.playing, "the melody plays from the start")
	check.is_true((melody.stream as AudioStreamOggVorbis).loop, "the melody goes on and on")
	check.is_true((ticking.stream as AudioStreamOggVorbis).loop, "the clock goes on and on")
	music.mood_seconds = 0.05
	Sound.set_chapter_mood(1)
	await get_tree().create_timer(0.2).timeout
	check.is_true(
			is_equal_approx(melody.volume_db, music.moods[1].volume_db), "the mood is reached")
	Sound.set_chapter_mood(0)
	await get_tree().create_timer(0.2).timeout
