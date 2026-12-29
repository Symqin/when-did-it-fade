class_name ChildViewTest
extends Control
## The child: how she is held, what a wrong press does, what is heard, and how she comes and goes.

var _stage: StageView
var _report: Check
var _was_heard := false
var _chosen: Array[StringName] = []


func run(check: Check) -> void:
	_report = check
	_stage = (load("res://stage/stage_view.tscn") as PackedScene).instantiate()
	_stage.size = Vector2(1000, 625)
	add_child(_stage)
	_stage.spot_pressed.connect(func(id: StringName) -> void: _chosen.append(id))
	await _test_holding()
	await _test_hold_without_a_mouse()
	_test_hold_lengths()
	await _test_misses()
	await _test_sounds_are_not_repeated()
	_stage.show_room(&"room_hall")
	await _test_child_fades_as_a_whole()
	await _test_hops_end_as_on_the_photo()
	_stage.queue_free()


## In the school hall the child keeps smiling only as long as she is held.
func _test_holding() -> void:
	_stage.show_room(&"room_hall")
	var step := Chapter.from_dict(JSON.parse_string(FileAccess.get_file_as_string(
			"res://story/data/chapter_4_school_hall.json"))).game.steps[0]
	_stage.show_spots([step] as Array[Spot])
	var button := _find_spot(step.id)
	var forest: Sprite2D = _view().get_node("Forest")
	button.button_down.emit()
	await _seconds(button.hold_seconds / 2.0)
	_report.is_true(forest.self_modulate.r < 0.98, "the forest gets darker while she is held")
	button.button_up.emit()
	await _seconds(button.hold_seconds + 0.5)
	_report.is_true(_chosen.is_empty(), "letting go early does nothing")
	_report.is_true(forest.self_modulate.is_equal_approx(Color.WHITE), "and everything springs back")
	var broken := [0]
	button.hold_broken.connect(func() -> void: broken[0] += 1)
	button.button_down.emit()
	await _seconds(button.hold_seconds + 0.2)
	_report.is_true(_chosen == [step.id], "holding long enough does: %s" % [_chosen])
	button.button_up.emit()
	_report.are_equal(broken[0], 0, "letting go afterwards is not too early")


## The same with the Enter key and with the lowest button of a gamepad.
func _test_hold_without_a_mouse() -> void:
	var button := _find_spot(&"smile_one")
	button.grab_focus()
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	for event: InputEvent in [key, pad]:
		_chosen.clear()
		await _hold(event, button.hold_seconds / 2.0)
		await _seconds(button.hold_seconds)
		_report.is_true(_chosen.is_empty(), "%s let go early" % event.get_class())
		await _hold(event, button.hold_seconds + 0.2)
		_report.is_true(_chosen == [button.id], "%s held: %s" % [event.get_class(), _chosen])


func _hold(event: InputEvent, seconds: float) -> void:
	for is_pressed: bool in [true, false]:
		var change: InputEvent = event.duplicate()
		change.set(&"pressed", is_pressed)
		get_viewport().push_input(change)
		if is_pressed:
			await _seconds(seconds)


## The picture of a hold must be complete exactly when the hold is.
func _test_hold_lengths() -> void:
	var count := 0
	for room in RoomPlan.SCENES:
		_stage.show_room(room)
		for spot: SpotButton in _stage.find_children("*", "SpotButton", true, false):
			if spot.hold_seconds == 0.0:
				continue
			count += 1
			var player := _view().hold_player
			var hold := player.get_animation("hold_%s" % spot.id)
			_report.is_true(is_equal_approx(hold.length, spot.hold_seconds), "%s: length" % spot.id)
			_report.is_true(player.has_animation("let_go_%s" % spot.id), "%s: too early" % spot.id)
	_report.are_equal(count, 4, "spots that have to be held")


## After a wrong press everything is again as it was.
func _test_misses() -> void:
	for room: StringName in [&"room_childhood", &"room_kitchen", &"room_classroom"]:
		_stage.show_room(room)
		var view := _view()
		var player: AnimationPlayer = view.get_node("%GamePlayer")
		for number: int in [1, 2]:
			view.vanish()
			view.appear(number - 1)
			var miss := player.get_animation("miss_%d" % number)
			for track in miss.get_track_count():
				if miss.track_get_type(track) != Animation.TYPE_VALUE:
					continue
				var path := miss.track_get_path(track)
				var last := miss.track_get_key_count(track) - 1
				var now: Variant = view.get_node(NodePath(path.get_concatenated_names())).get_indexed(
						NodePath(path.get_concatenated_subnames()))
				for key: int in [0, last]:
					_report.is_true(is_equal_approx(_distance(miss.track_get_key_value(track, key), now), 0.0),
							"%s miss %d: %s starts and ends at rest" % [room, number, path])
	await _view().play_step(&"miss_9")
	_report.is_true(true, "a game without this miss goes on at once")


func _distance(a: Variant, b: Variant) -> float:
	return (a as Vector2).distance_to(b) if a is Vector2 else absf(a - b)


## Whoever continues a saved game sees what she did, but does not hear it again.
func _test_sounds_are_not_repeated() -> void:
	for room: StringName in [&"room_childhood", &"room_kitchen", &"room_classroom",
			&"room_hall", &"room_station", &"room_office"]:
		_stage.show_room(room)
		var view := _view()
		for steps_done: int in [1, 2, 3]:
			view.vanish()
			view.appear(steps_done)
			for frame in 4:
				await get_tree().process_frame
			_report.is_true(_sounds_playing(view) == 0, "%s is silent after step %d" % [room, steps_done])
		_was_heard = false
		view.play_step(&"step_1")
		await _seconds(1.4)
		_report.is_true(_was_heard, "%s: her first step is heard" % room)


func _process(_delta: float) -> void:
	_was_heard = _was_heard or (_stage != null and _sounds_playing(_stage) > 0)


func _sounds_playing(parent: Node) -> int:
	return parent.find_children("*", "AudioStreamPlayer", true, false).filter(
			func(player: AudioStreamPlayer) -> bool: return player.playing).size()


func _find_spot(id: StringName) -> SpotButton:
	for spot: SpotButton in _stage.find_children("*", "SpotButton", true, false):
		if spot.id == id:
			return spot
	return null


func _view() -> ChildView:
	return _stage.find_children("*", "ChildView", true, false)[0]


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


## In the office she hops from square to square; each hop begins where the last one ended.
func _test_hops_end_as_on_the_photo() -> void:
	_stage.show_room(&"room_office")
	await get_tree().process_frame
	var view: ChildView = _stage.find_children("*", "ChildView", true, false)[0]
	var child: Node2D = view.get_node("Child")
	var on_photo := child.transform
	var player: AnimationPlayer = view.get_node("%GamePlayer")
	view.appear(3)
	for step in range(4, 7):
		var before := child.position
		player.play(&"step_%d" % step)
		player.seek(0.0, true)
		_report.is_true(child.position.is_equal_approx(before), "hop %d starts where she is" % step)
		player.seek(player.current_animation_length, true)
		_report.is_true(child.position.x > before.x, "and goes on to the next square")
	_report.is_true(child.transform.is_equal_approx(on_photo), "she ends as on her photo")
	_report.is_true((child.get_node("Hop") as Sprite2D).visible, "in the pose of the photo")
	_report.is_true(not (child.get_node("Land") as Sprite2D).visible, "and is there only once")


func _opacity(drawing: Sprite2D) -> float:
	return drawing.modulate.a * drawing.self_modulate.a * float(drawing.visible)


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
