class_name SafeArea
extends Control
## Keeps what lies in it away from the camera and the home bar of a phone.


func _ready() -> void:
	if OS.has_feature("mobile"):
		get_window().size_changed.connect(_update)
		_update()


## A phone does not tell when it was turned upside down, so both sides keep the same distance.
func _update() -> void:
	var safe := DisplayServer.get_display_safe_area()
	var insets := insets_in(Vector2(get_window().size), Rect2(safe), get_screen_transform().get_scale().x)
	var side := maxf(insets.position.x, -insets.end.x)
	offset_left = side
	offset_top = insets.position.y
	offset_right = -side
	offset_bottom = insets.end.y


## The offsets of a control that fills the screen, in units. pixels_per_unit: see ContentScale.
static func insets_in(screen_size: Vector2, safe: Rect2, pixels_per_unit: float) -> Rect2:
	var top_left := safe.position / pixels_per_unit
	var bottom_right := (safe.end - screen_size).min(Vector2.ZERO) / pixels_per_unit
	return Rect2(top_left, bottom_right - top_left)
