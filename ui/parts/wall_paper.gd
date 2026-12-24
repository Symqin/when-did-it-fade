class_name WallPaper
extends ColorRect
## The coloured, grainy wall behind everything.

const CHANGE_SECONDS := 1.2

var _tween: Tween


func change_color(new_color: Color) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "color", new_color, Motion.seconds(CHANGE_SECONDS))
