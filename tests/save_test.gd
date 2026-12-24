class_name SaveTest
extends RefCounted
## Progress survives a restart, and a missing or broken file does no harm.

const CHAPTER_COUNT := 4


func run(check: Check) -> void:
	_test_nothing_saved(check)
	_test_round_trip(check)
	_test_broken_files(check)
	_test_settings(check)
	GameState.delete_progress()
	GameState.start_new_case()


func _test_nothing_saved(check: Check) -> void:
	GameState.delete_progress()
	check.is_true(not GameState.load_progress(CHAPTER_COUNT), "nothing to load at first")


func _test_round_trip(check: Check) -> void:
	GameState.start_new_case()
	GameState.chapter_index = 2
	GameState.is_faded = true
	GameState.add_photo(&"cal")
	GameState.add_photo(&"bear")
	GameState.add_photo(&"cal")
	GameState.save_progress()
	GameState.start_new_case()
	check.is_true(GameState.load_progress(CHAPTER_COUNT), "saved progress loads")
	check.are_equal(GameState.chapter_index, 2, "chapter")
	check.are_equal(GameState.photos, [&"cal", &"bear"] as Array[StringName], "photos in order")
	check.is_true(GameState.is_faded, "faded colours")
	check.is_true(not GameState.load_progress(2), "a chapter that does not exist is refused")


func _test_broken_files(check: Check) -> void:
	var broken: Array[String] = [
		"", "{", "[]", "null", "{}",
		'{"version": 99, "chapter_index": 1, "photos": [], "is_faded": false}',
		'{"version": "1", "chapter_index": 1, "photos": [], "is_faded": false}',
		'{"version": 1, "chapter_index": "one", "photos": [], "is_faded": false}',
		'{"version": 1, "chapter_index": -1, "photos": [], "is_faded": false}',
		'{"version": 1, "chapter_index": 1, "photos": 5, "is_faded": false}',
	]
	for content in broken:
		_write(GameState.PROGRESS_FILE, content)
		check.is_true(not GameState.load_progress(CHAPTER_COUNT), "refused: " + content)
		check.are_equal(GameState.chapter_index, 0, "a new case after: " + content)


func _test_settings(check: Check) -> void:
	GameState.set_sound_on(false)
	GameState.is_sound_on = true
	GameState.load_settings()
	check.is_true(not GameState.is_sound_on, "sound stays off")
	DirAccess.remove_absolute(GameState.folder.path_join(GameState.SETTINGS_FILE))
	GameState.load_settings()
	check.is_true(GameState.is_sound_on, "sound is on without a settings file")


func _write(file_name: String, content: String) -> void:
	var file := FileAccess.open(GameState.folder.path_join(file_name), FileAccess.WRITE)
	file.store_string(content)
