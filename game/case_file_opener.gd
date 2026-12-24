class_name CaseFileOpener
extends Node
## Opens the case file whenever the player asks for it.

var is_open := false

var _ui: GameUi
var _story: StoryLibrary


## Call once. From then on the button in the interface works.
func begin(ui: GameUi, story: StoryLibrary) -> void:
	_ui = ui
	_story = story
	ui.case_file_requested.connect(_on_requested)


func _on_requested() -> void:
	if is_open:
		return
	is_open = true
	await _ui.show_case_file(
			_story.find_photos(GameState.photos), _story.hours_on(GameState.photos))
	is_open = false
