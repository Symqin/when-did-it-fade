class_name Motion
extends RefCounted
## Every animation of the interface asks here how long it may take.

## The one switch for players who do not want things to move. Starts as the system says.
static var is_reduced := DisplayServer.accessibility_should_reduce_animation() == 1


const LIFT_SECONDS := 0.42


## The time an animation takes: none at all when motion is reduced.
static func seconds(duration: float) -> float:
	return 0.0 if is_reduced else duration


## Shows the control.
static func fade_in(control: Control, duration: float, delay := 0.0) -> void:
	control.modulate.a = 0.0
	control.show()
	_fade(control, 1.0, duration, delay)


## Hides the control when it can no longer be seen.
static func fade_out(control: Control, duration: float) -> void:
	_fade(control, 0.0, duration, 0.0)


## Points at a button: its colour swells a few times. Without motion it stays lit for a while.
static func beckon(control: Control) -> void:
	const LIT := Color(1.0, 0.78, 0.45)
	var tween := control.create_tween()
	if is_reduced:
		tween.tween_property(control, "self_modulate", LIT, 0.0)
		tween.tween_property(control, "self_modulate", Color.WHITE, 0.0).set_delay(2.4)
		return
	tween.set_trans(Tween.TRANS_SINE).set_loops(3)
	tween.tween_property(control, "self_modulate", LIT, 0.4)
	tween.tween_property(control, "self_modulate", Color.WHITE, 0.4)


## A paper is picked up a little and laid back; it lies again after LIFT_SECONDS.
## Without motion it is lit meanwhile.
static func lift(control: Control, delay := 0.0) -> void:
	const HEIGHT := 9.0
	const GROWTH := 14.0 # units, so that a wide row does not grow more than a photo
	const WARM := Color(1.0, 0.9, 0.7)
	var tween := control.create_tween()
	if is_reduced:
		tween.tween_property(control, "self_modulate", WARM, 0.0)
		tween.tween_property(control, "self_modulate", Color.WHITE, 0.0).set_delay(2.0 * LIFT_SECONDS)
		return
	var larger := Vector2.ONE * (1.0 + GROWTH / maxf(control.size.x, GROWTH))
	tween.set_trans(Tween.TRANS_SINE).tween_interval(delay)
	# A button that gives way under the finger switches this off when it is let go.
	tween.tween_callback(control.set_offset_transform_enabled.bind(true))
	tween.tween_property(
			control, "offset_transform_position:y", -HEIGHT, 0.45 * LIFT_SECONDS).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(control, "offset_transform_scale", larger, 0.45 * LIFT_SECONDS)
	tween.tween_property(
			control, "offset_transform_position:y", 0.0, 0.55 * LIFT_SECONDS).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(
			control, "offset_transform_scale", Vector2.ONE, 0.55 * LIFT_SECONDS).set_ease(Tween.EASE_IN)


## A new fade takes the place of one that is still running on the same control.
static func _fade(control: Control, opacity: float, duration: float, delay: float) -> void:
	const RUNNING_FADE := &"running_fade"
	if control.has_meta(RUNNING_FADE):
		(control.get_meta(RUNNING_FADE) as Tween).kill()
		control.remove_meta(RUNNING_FADE)
	if is_reduced:
		control.modulate.a = opacity
		control.visible = opacity > 0.0
		return
	var tween := control.create_tween()
	tween.tween_property(control, "modulate:a", opacity, duration).set_delay(delay)
	if opacity == 0.0:
		tween.tween_callback(control.hide)
	control.set_meta(RUNNING_FADE, tween)
