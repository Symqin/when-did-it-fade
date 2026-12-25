class_name ChildViewTest
extends Control
## The child: how she is held in the school hall, and how she comes and goes.

var _stage: StageView
var _report: Check


func run(check: Check) -> void:
	_report = check
	_stage = (load("res://stage/stage_view.tscn") as PackedScene).instantiate()
	_stage.size = Vector2(1000, 625)
	add_child(_stage)
	await _test_holding()
	await _test_child_fades_as_a_whole()
	_stage.queue_free()


## In the school hall the child keeps smiling only as long as she is held.
func _test_holding() -> void:
	_stage.show_room(&"room_hall")
	var step := Chapter.from_dict(JSON.parse_string(FileAccess.get_file_as_string(
			"res://story/data/chapter_4_school_hall.json"))).game.steps[0]
	_stage.show_spots([step] as Array[Spot])
	var chosen: Array[StringName] = []
	_stage.spot_pressed.connect(chosen.append)
	var button: SpotButton
	for spot: SpotButton in _stage.find_children("*", "SpotButton", true, false):
		if spot.id == step.id:
			button = spot
	button.button_down.emit()
	await _seconds(button.hold_seconds / 2.0)
	button.button_up.emit()
	await _seconds(button.hold_seconds)
	_report.is_true(chosen.is_empty(), "letting go early does nothing")
	button.button_down.emit()
	await _seconds(button.hold_seconds + 0.2)
	_report.is_true(chosen == [step.id], "holding long enough does: %s" % [chosen])


## Her pictures change during the game; none of them may come back while she disappears.
func _test_child_fades_as_a_whole() -> void:
	var view: ChildView = _stage.find_children("*", "ChildView", true, false)[0]
	view.appear(3)
	await _seconds(1.2)
	var before: Array = view.find_children("*", "Sprite2D").map(_opacity)
	view.vanish()
	await _seconds(ChildView.VANISH_SECONDS / 2.0)
	_report.is_true(view.visible and view.modulate.a < 0.9, "she is on her way out")
	_report.is_true(view.find_children("*", "Sprite2D").map(_opacity) == before, "and nothing else changes")
	await _seconds(ChildView.VANISH_SECONDS)
	_report.is_true(not view.visible, "then she is gone")
	view.appear(0)
	_report.is_true(view.visible and view.modulate.a == 1.0, "and can be called again")


func _opacity(drawing: Sprite2D) -> float:
	return drawing.modulate.a * drawing.self_modulate.a * float(drawing.visible)


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
