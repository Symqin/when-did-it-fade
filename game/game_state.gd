extends Node
## Progress and settings of the player. Autoload "GameState".
##
## Only this script reads and writes the player's files.

## The case could not be written to a file. The player has to know.
signal save_failed

## Raise this when the meaning of the saved values changes; older files are then ignored.
const SAVE_VERSION := 3
## The player can keep this many cases. Each has a slot, counted from 1, and a file.
const SLOT_COUNT := 3
const PROGRESS_FILES: Array[String] = ["progress.json", "progress_2.json", "progress_3.json"]
const SETTINGS_FILE := "settings.cfg"
## Behind the name of a file that is being written, and of one that cannot be read.
const UNFINISHED := ".new"
const UNREADABLE := ".unreadable"
## Before the id of a spot among the finished steps: the Archivist has looked at it.
const NOTE := "note/"

## Where the files are kept. Tests use a folder of their own.
var folder := "user://"
## The case that is played.
var slot := 1
var chapter_index := 0
## Ids of the photos in the case file, in the order in which they were taken.
var photos: Array[StringName] = []
## Id of a chapter to what the player did in the corridor after it.
var corridor_choices: Dictionary[StringName, StringName] = {}
## The same for the round before "Freeze time". Empty in a new case and in older files.
var previous_choices: Dictionary[StringName, StringName] = {}
## Names of everything that does not have to be played again after a break: questions,
## suspects, chapters, and what the Archivist has looked at.
var finished: Array[StringName] = []
## True after the ending "Freeze time": the case is played again with less colour.
var is_faded := false
var settings := PlayerSettings.new()


func _ready() -> void:
	load_settings()


# --- progress ---

func start_new_case() -> void:
	chapter_index = 0
	photos.clear()
	corridor_choices.clear()
	previous_choices.clear()
	finished.clear()
	is_faded = false


## The same case once more after "Freeze time": paler, and what was chosen is not forgotten.
func start_next_round() -> void:
	var choices := corridor_choices.duplicate()
	start_new_case()
	previous_choices = choices
	is_faded = true


func has_photo(photo_id: StringName) -> bool:
	return photo_id in photos


func add_photo(photo_id: StringName) -> void:
	if not has_photo(photo_id):
		photos.append(photo_id)


## The photo is safe at once, also when the player leaves while somebody talks about it.
func take_photo(photo_id: StringName) -> void:
	add_photo(photo_id)
	save_progress()


func is_finished(step: StringName) -> bool:
	return step in finished


## Remembers the step and saves.
func finish(step: StringName) -> void:
	if not is_finished(step):
		finished.append(step)
	save_progress()


func has_note(spot_id: StringName) -> bool:
	return is_finished(StringName(NOTE + spot_id))


func add_note(spot_id: StringName) -> void:
	finish(StringName(NOTE + spot_id))


## Ids of the spots the Archivist has looked at, in that order.
func notes() -> Array[StringName]:
	var ids: Array[StringName] = []
	for step in finished:
		if step.begins_with(NOTE):
			ids.append(StringName(step.trim_prefix(NOTE)))
	return ids


## Everything about the case, to go back to later with restore.
func snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"photos": photos.duplicate(),
		"corridor_choices": corridor_choices.duplicate(),
		"previous_choices": previous_choices.duplicate(),
		"finished": finished.duplicate(),
		"is_faded": is_faded,
	}


func restore(data: Dictionary) -> void:
	start_new_case()
	chapter_index = int(data["chapter_index"])
	is_faded = data["is_faded"]
	for photo_id: Variant in data["photos"]:
		add_photo(StringName(str(photo_id)))
	for step: Variant in data["finished"]:
		finished.append(StringName(str(step)))
	_read_choices(data["corridor_choices"], corridor_choices)
	_read_choices(data.get("previous_choices"), previous_choices)


## Version 0.9.7 and older saved no previous choices.
func _read_choices(saved: Variant, choices: Dictionary[StringName, StringName]) -> void:
	if saved is Dictionary:
		for chapter_id: Variant in saved:
			choices[StringName(str(chapter_id))] = StringName(str(saved[chapter_id]))


## The old file stays until the new one is complete, so that a crash cannot spoil both.
func save_progress() -> void:
	var path := _progress_path()
	var file := FileAccess.open(path + UNFINISHED, FileAccess.WRITE)
	if file == null:
		_report_failure(error_string(FileAccess.get_open_error()))
		return
	var is_complete := file.store_string(JSON.stringify(snapshot(), "\t"))
	file.close()
	if not is_complete:
		_report_failure("there is no room for it")
		return
	var error := DirAccess.rename_absolute(path + UNFINISHED, path)
	if error != OK:
		_report_failure(error_string(error))


func _report_failure(reason: String) -> void:
	push_warning("Progress not saved: " + reason)
	save_failed.emit()


## Before a new case takes this slot: a damaged or outdated file gets another name.
func set_aside_unreadable_file() -> void:
	if FileAccess.file_exists(_progress_path()):
		DirAccess.rename_absolute(_progress_path(), _progress_path() + UNREADABLE)


## Returns false, and starts a new case, when there is no usable file.
func load_progress(chapter_count: int) -> bool:
	start_new_case()
	var data := _read_progress(slot, chapter_count)
	if data.is_empty():
		return false
	restore(data)
	return true


## The cases that can be opened, in the order of their slots.
func saved_cases(chapter_count: int) -> Array[SavedCase]:
	var saved: Array[SavedCase] = []
	for each_slot in range(1, SLOT_COUNT + 1):
		var data := _read_progress(each_slot, chapter_count)
		if not data.is_empty():
			var path := _progress_path(each_slot)
			var saved_at := FileAccess.get_modified_time(
					path if FileAccess.file_exists(path) else path + UNFINISHED)
			saved.append(SavedCase.from_dict(data, each_slot, saved_at))
	return saved


func delete_progress() -> void:
	for path: String in [_progress_path(), _progress_path() + UNFINISHED]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


# --- settings ---

func save_settings() -> void:
	var file := ConfigFile.new()
	settings.write_to(file)
	var error := file.save(folder.path_join(SETTINGS_FILE))
	if error != OK:
		push_warning("Settings not saved: %s" % error_string(error))


func load_settings() -> void:
	settings = PlayerSettings.new()
	var path := folder.path_join(SETTINGS_FILE)
	var file := ConfigFile.new()
	if FileAccess.file_exists(path) and file.load(path) == OK:
		settings.read_from(file)
	else:
		settings.follow_device()


## Empty when there is no usable file. When the game ended just before a new file got its name,
## that one is taken.
func _read_progress(from_slot: int, chapter_count: int) -> Dictionary:
	var path := _progress_path(from_slot)
	if not FileAccess.file_exists(path):
		path += UNFINISHED
	if not FileAccess.file_exists(path):
		return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or parser.data is not Dictionary:
		return {}
	return parser.data if _is_usable(parser.data, chapter_count) else {}


func _is_usable(data: Dictionary, chapter_count: int) -> bool:
	var version: Variant = data.get("version")
	var saved_index: Variant = data.get("chapter_index")
	return (version is float and version == SAVE_VERSION
			and saved_index is float and saved_index >= 0 and saved_index < chapter_count
			and data.get("photos") is Array
			and data.get("corridor_choices") is Dictionary
			and data.get("finished") is Array
			and data.get("is_faded") is bool)


func _progress_path(of_slot := slot) -> String:
	return folder.path_join(PROGRESS_FILES[of_slot - 1])
