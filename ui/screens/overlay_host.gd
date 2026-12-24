class_name OverlayHost
extends Control
## Shows one OverlayScreen at a time over the page and takes care of the keyboard focus.

const APPEAR_SECONDS := 0.28

## Cannot be reached with the keyboard while a screen lies over it.
@export var page: Control

var _open_screen: OverlayScreen
var _focus_before: Control

@onready var _wall: WallPaper = $Wall


func _ready() -> void:
	hide()


func set_wall_color(color: Color) -> void:
	_wall.color = color


## Fill the screen before opening it, so that it knows what to focus.
func open(screen: OverlayScreen) -> void:
	_focus_before = get_viewport().gui_get_focus_owner()
	page.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	_open_screen = screen
	screen.show()
	Motion.fade_in(self, APPEAR_SECONDS)
	KeyboardFocus.give(screen.first_focus())


func close() -> void:
	_open_screen.hide()
	hide()
	page.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if is_instance_valid(_focus_before):
		KeyboardFocus.give(_focus_before)
