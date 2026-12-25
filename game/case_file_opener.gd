class_name CaseFileOpener
extends Node
## Opens the case file whenever the player asks for it.

var _ui: GameUi
var _story: StoryLibrary
var _is_open := false


## Call once. From then on the button in the interface works.
func begin(ui: GameUi, story: StoryLibrary) -> void:
	_ui = ui
	_story = story
	ui.case_file_requested.connect(_on_requested)


func _on_requested() -> void:
	if _is_open:
		return
	_is_open = true
	await _ui.show_case_file(
			_story.find_photos(_this_room_first(GameState.photos)),
			_story.hours_on(GameState.photos),
			_story.find_notes(_this_room_first(GameState.notes())))
	_is_open = false


func _this_room_first(spot_ids: Array[StringName]) -> Array[StringName]:
	var here := _story.chapters[GameState.chapter_index].photo_ids()
	var sorted: Array[StringName] = spot_ids.filter(
			func(id: StringName) -> bool: return id in here)
	sorted.append_array(spot_ids.filter(func(id: StringName) -> bool: return id not in here))
	return sorted
