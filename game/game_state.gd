extends Node
## Progress and settings of the player. Autoload "GameState".
##
## Only this script reads and writes the player's files.

## Raise this when the meaning of the saved values changes; older files are then ignored.
const SAVE_VERSION := 1
const PROGRESS_FILE := "progress.json"
const SETTINGS_FILE := "settings.cfg"

## Where the files are kept. Tests use a folder of their own.
var folder := "user://"
var chapter_index := 0
## Ids of the photos in the case file, in the order in which they were taken.
var photos: Array[StringName] = []
## True after the ending "Freeze time": the case is played again with less colour.
var is_faded := false
var is_sound_on := true


func _ready() -> void:
	load_settings()


# --- progress ---

func start_new_case() -> void:
	chapter_index = 0
	photos.clear()
	is_faded = false


func has_photo(photo_id: StringName) -> bool:
	return photo_id in photos


func add_photo(photo_id: StringName) -> void:
	if not has_photo(photo_id):
		photos.append(photo_id)


func save_progress() -> void:
	var data := {
		"version": SAVE_VERSION,
		"chapter_index": chapter_index,
		"photos": photos,
		"is_faded": is_faded,
	}
	var file := FileAccess.open(_progress_path(), FileAccess.WRITE)
	if file == null:
		push_warning("Progress not saved: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))


## Returns false, and starts a new case, when there is no usable file.
func load_progress(chapter_count: int) -> bool:
	start_new_case()
	if not FileAccess.file_exists(_progress_path()):
		return false
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(_progress_path())) != OK:
		return false
	if parser.data is not Dictionary or not _is_usable(parser.data, chapter_count):
		return false
	var data: Dictionary = parser.data
	chapter_index = int(data["chapter_index"])
	is_faded = data["is_faded"]
	for photo_id: Variant in data["photos"]:
		add_photo(StringName(str(photo_id)))
	return true


func delete_progress() -> void:
	if FileAccess.file_exists(_progress_path()):
		DirAccess.remove_absolute(_progress_path())


# --- settings ---

func set_sound_on(is_on: bool) -> void:
	is_sound_on = is_on
	var settings := ConfigFile.new()
	settings.set_value("sound", "is_on", is_on)
	var error := settings.save(folder.path_join(SETTINGS_FILE))
	if error != OK:
		push_warning("Settings not saved: %s" % error_string(error))


func load_settings() -> void:
	is_sound_on = true
	var path := folder.path_join(SETTINGS_FILE)
	var settings := ConfigFile.new()
	if FileAccess.file_exists(path) and settings.load(path) == OK:
		is_sound_on = settings.get_value("sound", "is_on", true) == true


func _is_usable(data: Dictionary, chapter_count: int) -> bool:
	var version: Variant = data.get("version")
	var saved_index: Variant = data.get("chapter_index")
	return (version is float and version == SAVE_VERSION
			and saved_index is float and saved_index >= 0 and saved_index < chapter_count
			and data.get("photos") is Array
			and data.get("is_faded") is bool)


func _progress_path() -> String:
	return folder.path_join(PROGRESS_FILE)
