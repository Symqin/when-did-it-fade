class_name PlayerSettings
extends RefCounted
## What the player can change on the settings screen, and how it is written to a file.

## What can be spoken: the locale, and its name on the button. Every language but English has
## a file in story/translations. The rest of the game is always English.
const LANGUAGES: Dictionary[String, String] = { "en": "English", "id": "Bahasa Indonesia" }

var language := "en"
var is_sound_on := true
## From 0 to 1.
var music_volume := 1.0
var effects_volume := 1.0
var voice_volume := 1.0
var is_full_screen := false
## Starts as the system says.
var has_less_motion := Motion.is_reduced


## For the first time the game is opened: speaks the language of the device, if it can.
func follow_device() -> void:
	var device_language := OS.get_locale_language()
	if LANGUAGES.has(device_language):
		language = device_language


func write_to(file: ConfigFile) -> void:
	file.set_value("dialogue", "language", language)
	file.set_value("sound", "is_on", is_sound_on)
	file.set_value("sound", "music", music_volume)
	file.set_value("sound", "effects", effects_volume)
	file.set_value("sound", "voices", voice_volume)
	file.set_value("picture", "is_full_screen", is_full_screen)
	file.set_value("picture", "has_less_motion", has_less_motion)


## Whatever is missing or makes no sense in the file keeps its value.
func read_from(file: ConfigFile) -> void:
	var saved_language: Variant = file.get_value("dialogue", "language", language)
	if saved_language is String and LANGUAGES.has(saved_language):
		language = saved_language
	is_sound_on = _bool_in(file, "sound", "is_on", is_sound_on)
	music_volume = _volume_in(file, "music", music_volume)
	effects_volume = _volume_in(file, "effects", effects_volume)
	voice_volume = _volume_in(file, "voices", voice_volume)
	is_full_screen = _bool_in(file, "picture", "is_full_screen", is_full_screen)
	has_less_motion = _bool_in(file, "picture", "has_less_motion", has_less_motion)


func _bool_in(file: ConfigFile, section: String, key: String, otherwise: bool) -> bool:
	var value: Variant = file.get_value(section, key, otherwise)
	return value if value is bool else otherwise


func _volume_in(file: ConfigFile, key: String, otherwise: float) -> float:
	var value: Variant = file.get_value("sound", key, otherwise)
	return clampf(value, 0.0, 1.0) if value is float or value is int else otherwise
