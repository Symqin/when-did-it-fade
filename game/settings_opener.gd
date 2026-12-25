class_name SettingsOpener
extends Node
## Opens the settings whenever the player asks for them, and keeps what was changed.

signal title_requested

var _ui: GameUi
var _is_open := false


## Call once. From then on the button in the interface works.
func begin(ui: GameUi) -> void:
	_ui = ui
	ui.settings_requested.connect(open)


func open() -> void:
	if _is_open:
		return
	_is_open = true
	var wants_title := await _ui.show_settings(GameState.settings, true)
	_is_open = false
	GameState.save_settings()
	if wants_title:
		title_requested.emit()
