class_name PaperNote
extends PanelContainer
## A slip of paper that lies over everything for a while, for what the player has to know at once.

const FADE_SECONDS := 0.3
const SEEN_SECONDS := 6.0

var _seen: Tween


func _ready() -> void:
	hide()


## Saves come often: while the note is seen, it only stays longer.
func show_note() -> void:
	if _seen and _seen.is_running():
		_seen.kill()
	else:
		Motion.fade_in(self, FADE_SECONDS)
	_seen = create_tween()
	_seen.tween_callback(Motion.fade_out.bind(self, FADE_SECONDS)).set_delay(SEEN_SECONDS)
