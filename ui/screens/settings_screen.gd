class_name SettingsScreen
extends OverlayScreen
## Language, sound, picture and movement. Every change can be heard or seen at once.

signal changed(settings: PlayerSettings)
signal credits_requested

## Width of the names, in units.
const FIELD := 270.0
const SHORT_FIELD := 190.0
const ON := "On"
const OFF := "Off"

## True when the player closed the screen to go back to the title.
var wants_title := false

var _settings := PlayerSettings.new()

@onready var _fields: GridContainer = %Fields
@onready var _language: Button = %Language
@onready var _sound: Button = %SoundSwitch
@onready var _music: Slider = %MusicVolume
@onready var _effects: Slider = %EffectsVolume
@onready var _voices: Slider = %VoicesVolume
@onready var _full_screen: Button = %FullScreen
@onready var _less_motion: Button = %LessMotion
@onready var _saved_note: Label = %SavedNote
@onready var _leave: Button = %LeaveCase
@onready var _credits: Button = %Credits
@onready var _done: Button = %Done


func _ready() -> void:
	for switch: Button in [_sound, _full_screen, _less_motion]:
		switch.toggled.connect(_on_switched.bind(switch))
	for slider: Slider in [_music, _effects, _voices]:
		slider.value_changed.connect(_on_slid)
	_effects.drag_ended.connect(_let_hear)
	_voices.drag_ended.connect(_let_hear_voice)
	_language.pressed.connect(_on_language_pressed)
	_done.pressed.connect(closed.emit)
	_credits.pressed.connect(credits_requested.emit)
	_leave.pressed.connect(_on_leave_pressed)
	if OS.has_feature("web") or OS.has_feature("mobile"):
		(_fields.get_node("FullScreenField") as Control).hide()
		(_fields.get_node("FullScreenCell") as Control).hide()


func apply_layout(layout: ScreenLayout) -> void:
	_fields.columns = 4 if layout.is_low else 2
	# Two pairs in a row leave little room for the sliders.
	for field in _fields.find_children("*Field", "Label"):
		(field as Label).custom_minimum_size.x = SHORT_FIELD if layout.is_sideways else FIELD


## can_leave: a case is open, and the player may go back to the title.
func fill(settings: PlayerSettings, can_leave: bool) -> void:
	wants_title = false
	_settings = settings
	_language.text = PlayerSettings.LANGUAGES[settings.language]
	_show_switch(_sound, settings.is_sound_on)
	_show_switch(_full_screen, settings.is_full_screen)
	_show_switch(_less_motion, settings.has_less_motion)
	_music.set_value_no_signal(settings.music_volume)
	_effects.set_value_no_signal(settings.effects_volume)
	_voices.set_value_no_signal(settings.voice_volume)
	_leave.visible = can_leave
	# In the middle of a case nobody wants to read them, and the place is needed.
	_credits.visible = not can_leave
	_saved_note.visible = can_leave


func first_focus() -> Control:
	return _done


func _show_switch(switch: Button, is_on: bool) -> void:
	switch.set_pressed_no_signal(is_on)
	switch.text = ON if is_on else OFF


func _on_switched(is_on: bool, switch: Button) -> void:
	_show_switch(switch, is_on)
	_take_over()


## The next one in the list, and after the last the first.
func _on_language_pressed() -> void:
	var all := PlayerSettings.LANGUAGES.keys()
	_settings.language = all[(all.find(_settings.language) + 1) % all.size()]
	_language.text = PlayerSettings.LANGUAGES[_settings.language]
	changed.emit(_settings)


func _on_slid(_value: float) -> void:
	_take_over()


func _take_over() -> void:
	_settings.is_sound_on = _sound.button_pressed
	_settings.is_full_screen = _full_screen.button_pressed
	_settings.has_less_motion = _less_motion.button_pressed
	_settings.music_volume = _music.value
	_settings.effects_volume = _effects.value
	_settings.voice_volume = _voices.value
	changed.emit(_settings)


func _let_hear(_has_changed: bool) -> void:
	Sound.play(Sound.Effect.SELECT)


func _let_hear_voice(_has_changed: bool) -> void:
	Sound.react(DialogueLine.PHOTOGRAPHER, &"hey")


func _on_leave_pressed() -> void:
	wants_title = true
	closed.emit()
