extends Node
## Start of the game: joins the picture and the interface, connects the sound, calls the director.

@onready var _stage: StageView = $StageView
@onready var _ui: GameUi = $GameUi
@onready var _director: Director = $Director


func _ready() -> void:
	get_tree().auto_accept_quit = false
	# The interface decides where the picture goes on each kind of screen.
	remove_child(_stage)
	_ui.mount_stage(_stage)
	_connect_sound()
	_director.begin(_stage, _ui)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		await Sound.shut_down()
		get_tree().quit()


func _connect_sound() -> void:
	Sound.set_enabled(GameState.is_sound_on)
	_ui.set_sound_on(GameState.is_sound_on)
	_ui.sound_toggled.connect(Sound.set_enabled)
	_ui.sound_toggled.connect(GameState.set_sound_on)
	_stage.footstep.connect(Sound.play_footstep)
