class_name TitleCard
extends ColorRect
## A dark card with a title. The scene behind it can change unseen.

const FADE_SECONDS := 0.42

@onready var _title: Label = %Title
@onready var _subtitle: Label = %Subtitle


## await: fades in, runs while_covered, stays for the given time, and fades out.
func present(
		title: String, subtitle: String, stay_seconds: float, while_covered: Callable) -> void:
	_title.text = title
	_subtitle.text = subtitle
	_subtitle.visible = not subtitle.is_empty()
	Motion.fade_in(self, FADE_SECONDS)
	await _pause(FADE_SECONDS)
	if while_covered.is_valid():
		@warning_ignore("redundant_await") # It may be a function that takes its time.
		await while_covered.call()
	await _pause(stay_seconds)
	Motion.fade_out(self, FADE_SECONDS)
	await _pause(FADE_SECONDS)


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
