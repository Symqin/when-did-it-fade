class_name ContentScale
extends Node
## Keeps text and buttons at a readable size on every screen.
##
## The project stretches its base size (1920 x 1080) over the window. On a phone that would
## shrink a 30 pixel letter to 6. This node corrects it with the window's
## content_scale_factor, by one rule: the interface is never drawn smaller than
## SMALLEST_SCALE times the device's own density, but on a big window it may grow.
## A phone of 375 x 812 therefore offers 600 x 1300 units, and ScreenLayout picks the
## arrangement.

const SMALLEST_SCALE := 0.625
## However dense the screen is, there are at least this many units across.
const SMALLEST_WIDTH := 544.0
## Android counts its sizes in points of a screen this dense.
const ANDROID_BASE_DPI := 160.0


func _ready() -> void:
	get_window().size_changed.connect(_update)
	_update()


func _update() -> void:
	var window := get_window()
	var pixels := Vector2(window.size)
	if pixels.x < 1.0 or pixels.y < 1.0:
		return # minimised
	var stretched := pixels / Vector2(window.content_scale_size)
	var stretch_scale := minf(stretched.x, stretched.y)
	var device_scale := (
			SMALLEST_SCALE * _density(window.current_screen))
	var wanted_scale := maxf(stretch_scale, minf(device_scale, pixels.x / SMALLEST_WIDTH))
	var factor := wanted_scale / stretch_scale
	if not is_equal_approx(factor, window.content_scale_factor):
		window.content_scale_factor = factor


## Pixels per point. On Android Godot's own scale only follows the height of the window,
## which made everything on a phone half as large as a finger needs.
func _density(screen: int) -> float:
	if OS.has_feature("android"):
		return DisplayServer.screen_get_dpi(screen) / ANDROID_BASE_DPI
	return DisplayServer.screen_get_scale(screen)
