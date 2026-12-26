extends Node
## Start of the game: joins the picture and the interface, connects the sound, calls the director.

@onready var _stage: StageView = $StageView
@onready var _ui: GameUi = $GameUi
@onready var _director: Director = $Director
@onready var _settings_opener: SettingsOpener = $SettingsOpener


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	# The interface decides where the picture goes on each kind of screen.
	remove_child(_stage)
	_ui.mount_stage(_stage)
	_stage.footstep.connect(Sound.play_footstep)
	_stage.room_shown.connect(Sound.enter_room)
	_ui.settings_changed.connect(_apply_settings)
	GameState.save_failed.connect(($SaveNote as PaperNote).show_note)
	_apply_settings(GameState.settings)
	_settings_opener.begin(_ui)
	_settings_opener.title_requested.connect(_start_again)
	_director.quit_requested.connect(_quit)
	_director.begin(_stage, _ui)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		# A phone may end a game that is not in front without another word.
		GameState.save_settings()


## Escape closes the screen that is open. When there is none, it opens the settings.
func _unhandled_input(event: InputEvent) -> void:
	if _director.is_case_open and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_settings_opener.open()


## The back button of a phone does the same as Escape, and leaves the game at the title.
func _go_back() -> void:
	if not _director.is_case_open and not _ui.has_way_back():
		_quit()
		return
	var escape := InputEventAction.new()
	escape.action = &"ui_cancel"
	escape.pressed = true
	Input.parse_input_event(escape)


func _quit() -> void:
	GameState.save_settings()
	await Sound.shut_down()
	get_tree().quit()


func _apply_settings(settings: PlayerSettings) -> void:
	TranslationServer.set_locale(settings.language)
	Sound.set_enabled(settings.is_sound_on)
	Sound.set_volumes(settings.music_volume, settings.effects_volume, settings.voice_volume)
	Motion.is_reduced = settings.has_less_motion
	Cutscene.is_calm = settings.has_less_motion
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return # A phone gives the game its whole screen, and in a browser the page decides.
	var window := get_window()
	if settings.is_full_screen != (window.mode == Window.MODE_FULLSCREEN):
		window.mode = (
				Window.MODE_FULLSCREEN if settings.is_full_screen else Window.MODE_MAXIMIZED)


## Back to the title. A new game takes the place of this one, so that nothing that still
## waits for the player can disturb it. The case has been saved after its last step.
func _start_again() -> void:
	var tree := get_tree()
	var fresh := (load(scene_file_path) as PackedScene).instantiate()
	add_sibling(fresh)
	if tree.current_scene == self:
		tree.current_scene = fresh
	queue_free()
