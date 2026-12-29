class_name AudioTest
extends Node
## Every sound the game asks for has a player with something to play, and the music follows.

const CHARACTERS: Array[StringName] = [Actor.PHOTOGRAPHER, Actor.ARCHIVIST, Actor.WOMAN]
const STORY_FOLDER := "res://story/data"


func run(check: Check) -> void:
	for effect_name: String in Sound.Effect:
		_test_player(check, Sound.effect_players.get(Sound.Effect[effect_name]), effect_name)
	for id in CHARACTERS:
		var player: AudioStreamPlayer = Sound.footstep_players.get(id)
		_test_player(check, player, "steps of " + id)
		check.is_true(player.stream is AudioStreamRandomizer, "steps of %s vary" % id)
	_test_voices(check)
	await _test_music(check)
	await _test_silence(check)
	await _test_ambience(check)


func _test_player(check: Check, player: AudioStreamPlayer, what: String) -> void:
	check.is_true(player != null and player.stream != null, "a sound for " + what)
	check.is_true(player != null and player.bus == &"Effects", "the right bus for " + what)


func _test_voices(check: Check) -> void:
	var used: Dictionary[StringName, bool] = {}
	for file in DirAccess.get_files_at(STORY_FOLDER):
		_check_reactions(check, JSON.parse_string(FileAccess.get_file_as_string(
				STORY_FOLDER.path_join(file))), used)
	for id in Sound.voices:
		var voice := Sound.voices[id]
		check.are_equal(voice.bus, Sound.VOICES_BUS, "the voice bus for " + id)
		for reaction in voice.reactions:
			check.is_true(used.has(StringName(voice.name + reaction)),
					"%s of %s is in the story" % [reaction, voice.name])
	Sound.react(DialogueLine.PHOTOGRAPHER, &"laugh")
	check.is_true(Sound.voices[DialogueLine.PHOTOGRAPHER].playing, "a laugh is heard")
	Sound.hush()
	check.is_true(not Sound.voices[DialogueLine.PHOTOGRAPHER].playing, "the laugh is cut off")


## Looks through a whole story file for lines with a reaction.
func _check_reactions(check: Check, data: Variant, used: Dictionary[StringName, bool]) -> void:
	if data is Array:
		for item: Variant in data:
			_check_reactions(check, item, used)
	elif data is Dictionary:
		if data.has("reaction"):
			var voice: Voice = Sound.voices.get(StringName(data["who"]))
			var reaction := StringName(data["reaction"])
			var is_known := voice != null and voice.reactions.has(reaction)
			check.is_true(is_known, "a sound for: " + data["text"])
			if is_known:
				used[StringName(voice.name + reaction)] = true
		for value: Variant in data.values():
			_check_reactions(check, value, used)


func _test_music(check: Check) -> void:
	var music: Music = Sound.get_node("Music")
	var melody: AudioStreamPlayer = music.get_node("Melody")
	var ticking: AudioStreamPlayer = music.get_node("Ticking")
	check.are_equal(
			music.moods.size(), StoryLibrary.load_all().chapters.size(), "a mood for each chapter")
	check.is_true(melody.playing, "the melody plays from the start")
	for stream: AudioStreamOggVorbis in music.melodies:
		check.is_true(not stream.loop, "a melody ends, so that the next one can follow")
	melody.finished.emit()
	(music.get_node("Rest") as Timer).timeout.emit()
	check.are_equal(melody.stream, music.melodies[1], "another melody follows after a rest")
	Sound.restart_music()
	check.are_equal(melody.stream, music.melodies[0], "and the first one comes back")
	check.is_true((ticking.stream as AudioStreamOggVorbis).loop, "the clock goes on and on")
	music.mood_seconds = 0.05
	Sound.set_chapter_mood(1)
	await get_tree().create_timer(0.2).timeout
	check.is_true(
			is_equal_approx(melody.volume_db, music.moods[1].volume_db), "the mood is reached")
	Sound.set_chapter_mood(0)
	await get_tree().create_timer(0.2).timeout


## Real silence at the end of the story, and nothing that ends it by accident.
func _test_silence(check: Check) -> void:
	var music: Music = Sound.get_node("Music")
	var melody: AudioStreamPlayer = music.get_node("Melody")
	music.hush_seconds = 0.05
	music.return_seconds = 0.05
	Sound.resume_music()
	check.is_true(not melody.stream_paused, "nothing to come back from")
	Sound.hush_music()
	await get_tree().create_timer(0.2).timeout
	check.is_true(melody.stream_paused, "the melody is silent")
	Sound.set_chapter_mood(0)
	Sound.set_frozen(false)
	await get_tree().create_timer(0.2).timeout
	check.is_true(is_equal_approx(melody.volume_db, music.silent_db), "a mood does not end the silence")
	Sound.resume_music()
	await get_tree().create_timer(0.2).timeout
	_check_music_is_heard(check, "after a silence")
	Sound.hush_music()
	melody.stop()
	melody.finished.emit()
	check.is_true((music.get_node("Rest") as Timer).is_stopped(), "nothing starts in a silence")
	Sound.resume_music()
	await get_tree().create_timer(0.2).timeout
	_check_music_is_heard(check, "also when the melody had ended")
	Sound.hush_music()
	Sound.restart_music()
	await get_tree().create_timer(0.2).timeout
	_check_music_is_heard(check, "and when it starts again")


func _check_music_is_heard(check: Check, when: String) -> void:
	var music: Music = Sound.get_node("Music")
	var melody: AudioStreamPlayer = music.get_node("Melody")
	check.is_true(melody.playing and not melody.stream_paused, "music " + when)
	check.is_true(is_equal_approx(melody.volume_db, music.moods[0].volume_db), "loud enough " + when)


func _test_ambience(check: Check) -> void:
	var ambience: Ambience = Sound.get_node("Ambience")
	for room in ambience.players:
		var player := ambience.players[room]
		check.is_true(RoomPlan.SCENES.has(room), "a room called " + room)
		check.is_true((player.stream as AudioStreamOggVorbis).loop, "%s goes on and on" % player.name)
		_test_player(check, player, room)
	ambience.fade_seconds = 0.05
	ambience.freeze_seconds = 0.05
	var rain := ambience.players[&"room_station"]
	var wanted := rain.volume_db
	Sound.enter_room(&"room_station")
	await get_tree().create_timer(0.2).timeout
	check.is_true(rain.playing and is_equal_approx(rain.volume_db, wanted), "it rains at the waiting room")
	check.is_true(ambience.players[&"room_kitchen"] != rain, "but no longer in the kitchen")
	Sound.set_frozen(true)
	await get_tree().create_timer(0.2).timeout
	check.is_true(not rain.playing, "the rain is not heard while time is frozen")
	Sound.set_frozen(false)
	await get_tree().create_timer(0.2).timeout
	check.is_true(rain.playing, "and goes on afterwards")
	Sound.enter_room(&"room_corridor")
	await get_tree().create_timer(0.2).timeout
	check.is_true(not rain.playing, "the corridor is silent")
