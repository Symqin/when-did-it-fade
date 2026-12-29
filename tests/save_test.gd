class_name SaveTest
extends RefCounted
## Progress survives a restart, and a missing or broken file does no harm.

const CHAPTER_COUNT := 4


func run(check: Check) -> void:
	GameState.slot = 1
	_test_nothing_saved(check)
	_test_round_trip(check)
	_test_photo_is_safe_at_once(check)
	_test_next_round(check)
	_test_older_files(check)
	_test_broken_files(check)
	_test_unreadable_file_is_kept(check)
	_test_whole_new_file_is_used(check)
	_test_failure_is_told(check)
	_test_slots(check)
	_test_settings(check)
	GameState.delete_progress()
	GameState.start_new_case()


func _test_nothing_saved(check: Check) -> void:
	GameState.delete_progress()
	check.is_true(not GameState.load_progress(CHAPTER_COUNT), "nothing to load at first")


func _test_photo_is_safe_at_once(check: Check) -> void:
	GameState.start_new_case()
	GameState.take_photo(&"bear")
	GameState.start_new_case()
	GameState.load_progress(CHAPTER_COUNT)
	check.is_true(GameState.has_photo(&"bear"), "a photo is saved before anybody talks about it")


func _test_round_trip(check: Check) -> void:
	GameState.start_new_case()
	GameState.chapter_index = 2
	GameState.is_faded = true
	GameState.add_photo(&"cal")
	GameState.add_photo(&"bear")
	GameState.add_photo(&"cal")
	GameState.corridor_choices[&"office"] = CorridorText.ASK
	GameState.add_note(&"bear")
	GameState.start_new_case()
	check.is_true(GameState.load_progress(CHAPTER_COUNT), "saved progress loads")
	check.are_equal(GameState.chapter_index, 2, "chapter")
	check.are_equal(GameState.photos, [&"cal", &"bear"] as Array[StringName], "photos in order")
	check.is_true(GameState.is_faded, "faded colours")
	check.are_equal(GameState.corridor_choices.get(&"office"), CorridorText.ASK, "corridor choices")
	check.is_true(GameState.has_note(&"bear"), "finished steps")
	check.are_equal(GameState.notes(), [&"bear"] as Array[StringName], "notes")
	check.is_true(not GameState.load_progress(2), "a chapter that does not exist is refused")


## What was chosen before "Freeze time" is known in the next round, and only there.
func _test_next_round(check: Check) -> void:
	GameState.start_new_case()
	GameState.corridor_choices[&"office"] = CorridorText.ASK
	var at_the_report := GameState.snapshot()
	GameState.start_next_round()
	check.is_true(GameState.is_faded and GameState.corridor_choices.is_empty(), "a new round")
	GameState.save_progress()
	GameState.start_new_case()
	check.is_true(GameState.previous_choices.is_empty(), "a new case remembers nothing")
	GameState.slot = 2
	GameState.save_progress()
	GameState.load_progress(CHAPTER_COUNT)
	check.is_true(GameState.previous_choices.is_empty(), "nor does the case in another slot")
	GameState.delete_progress()
	GameState.slot = 1
	GameState.load_progress(CHAPTER_COUNT)
	check.are_equal(GameState.previous_choices.get(&"office"), CorridorText.ASK, "last time")
	GameState.corridor_choices[&"office"] = CorridorText.CHEER
	GameState.start_next_round()
	check.are_equal(GameState.previous_choices.get(&"office"), CorridorText.CHEER, "the last round")
	GameState.restore(at_the_report)
	check.is_true(GameState.previous_choices.is_empty(), "nothing after the way back to the report")
	check.are_equal(GameState.corridor_choices.get(&"office"), CorridorText.ASK, "but the choice")


## Version 0.9.7 did not write what was chosen in the round before.
func _test_older_files(check: Check) -> void:
	for is_faded: bool in [false, true]:
		_write(GameState.PROGRESS_FILES[0], JSON.stringify({
			"version": 3, "chapter_index": 1, "photos": ["bear"], "is_faded": is_faded,
			"corridor_choices": {"childhood_room": "cheer"}, "finished": ["childhood_room"]}))
		GameState.previous_choices[&"office"] = CorridorText.ASK
		check.is_true(GameState.load_progress(CHAPTER_COUNT), "an older file loads")
		check.are_equal(GameState.is_faded, is_faded, "its colours")
		check.are_equal(GameState.corridor_choices.get(&"childhood_room"), CorridorText.CHEER,
				"its choices")
		check.is_true(GameState.previous_choices.is_empty(), "it knows no round before")


func _test_broken_files(check: Check) -> void:
	var broken: Array[String] = [
		"", "{", "[]", "null", "{}",
		'{"version": 99, "chapter_index": 1, "photos": [], "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": "1", "chapter_index": 1, "photos": [], "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": 3, "chapter_index": "one", "photos": [], "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": 3, "chapter_index": -1, "photos": [], "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": 3, "chapter_index": 1, "photos": [], "corridor_choices": 5, "finished": [], "is_faded": false}',
		'{"version": 2, "chapter_index": 1, "photos": [], "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": 3, "chapter_index": 1, "photos": 5, "corridor_choices": {}, "finished": [], "is_faded": false}',
		'{"version": 3, "chapter_index": 1, "photos": [], "corridor_choices": {}, "finished": 5, "is_faded": false}',
	]
	for content in broken:
		_write(GameState.PROGRESS_FILES[0], content)
		check.is_true(not GameState.load_progress(CHAPTER_COUNT), "refused: " + content)
		check.are_equal(GameState.chapter_index, 0, "a new case after: " + content)


## A new case in its place must not destroy what might still be rescued.
func _test_unreadable_file_is_kept(check: Check) -> void:
	_write(GameState.PROGRESS_FILES[0], "{ broken")
	GameState.set_aside_unreadable_file()
	GameState.start_new_case()
	GameState.save_progress()
	check.is_true(GameState.load_progress(CHAPTER_COUNT), "the new case is saved")
	var kept := GameState.folder.path_join(GameState.PROGRESS_FILES[0] + GameState.UNREADABLE)
	check.are_equal(FileAccess.get_file_as_string(kept), "{ broken", "the damaged file is kept")
	var unfinished := GameState.folder.path_join(GameState.PROGRESS_FILES[0] + GameState.UNFINISHED)
	check.is_true(not FileAccess.file_exists(unfinished), "nothing half written is left")
	DirAccess.remove_absolute(kept)


## The app was closed between writing the new file and putting it in the place of the old one.
func _test_whole_new_file_is_used(check: Check) -> void:
	GameState.start_new_case()
	GameState.chapter_index = 3
	GameState.save_progress()
	var file := GameState.folder.path_join(GameState.PROGRESS_FILES[0])
	DirAccess.rename_absolute(file, file + GameState.UNFINISHED)
	check.is_true(GameState.load_progress(CHAPTER_COUNT), "the new file is read")
	check.are_equal(GameState.chapter_index, 3, "with all that is in it")
	GameState.delete_progress()
	check.is_true(not GameState.load_progress(CHAPTER_COUNT), "a closed case does not come back")


func _test_failure_is_told(check: Check) -> void:
	var told := [0]
	var count := func() -> void: told[0] += 1
	GameState.save_failed.connect(count)
	GameState.start_new_case()
	GameState.save_progress()
	check.are_equal(told[0], 0, "saving works")
	GameState.save_failed.emit()
	check.are_equal(told[0], 1, "whoever shows the note hears about a failure")
	GameState.save_failed.disconnect(count)
	GameState.delete_progress()


## Every slot keeps its own case, and closing one leaves the others alone.
func _test_slots(check: Check) -> void:
	GameState.delete_progress()
	for slot in range(1, GameState.SLOT_COUNT + 1):
		GameState.slot = slot
		GameState.start_new_case()
		GameState.chapter_index = slot
		GameState.save_progress()
	GameState.slot = 2
	GameState.delete_progress()
	var saved := GameState.saved_cases(CHAPTER_COUNT)
	check.are_equal(saved.size(), 2, "two cases are left")
	check.are_equal(saved[0].chapter_index, 1, "the first case")
	check.are_equal(saved[1].slot, 3, "the third case")
	check.is_true(not saved[0].saved_on().is_empty(), "with a date")
	for slot: int in [3, 1]:
		GameState.slot = slot
		GameState.delete_progress()


func _test_settings(check: Check) -> void:
	GameState.settings.is_sound_on = false
	GameState.settings.music_volume = 0.4
	GameState.save_settings()
	GameState.load_settings()
	check.is_true(not GameState.settings.is_sound_on, "sound stays off")
	check.are_equal(GameState.settings.music_volume, 0.4, "the volume stays")
	DirAccess.remove_absolute(GameState.folder.path_join(GameState.SETTINGS_FILE))
	GameState.load_settings()
	check.is_true(GameState.settings.is_sound_on, "sound is on without a settings file")


func _write(file_name: String, content: String) -> void:
	var file := FileAccess.open(GameState.folder.path_join(file_name), FileAccess.WRITE)
	file.store_string(content)
