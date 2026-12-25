class_name StageTest
extends Control
## Checks the promises of the stage that a picture cannot show.
## A Control, like the interface that holds the stage: the keyboard moves within Controls.

## The most a planted foot may slide in one frame, in room units.
const ALLOWED_SLIDE := 0.02

var _report: Check
var _stage: StageView
var _pressed: Array = []


func run(check: Check) -> void:
	_report = check
	_stage = (load("res://stage/stage_view.tscn") as PackedScene).instantiate()
	_stage.size = Vector2(1000, 625)
	add_child(_stage)
	_stage.show_room(&"room_childhood")

	await _test_new_order_ends_the_earlier_wait()
	_test_leaving_ends_the_wait()
	await _test_walk_stays_in_the_room()
	await _test_suspect_wait_ends_when_hidden()
	await _test_planted_feet_do_not_slide()
	await _test_postures_and_time()
	await _test_mouth_moves_while_speaking()
	await _test_new_feeling_has_a_peak()
	await _test_presses()

	_stage.queue_free()


func _test_new_order_ends_the_earlier_wait() -> void:
	_stage.cast({Actor.PHOTOGRAPHER: 100.0})
	var photographer := _stage.actor(Actor.PHOTOGRAPHER)
	var ended: Array[String] = []
	var walk := func(x: float, order: String) -> void:
		await photographer.walk_to(x)
		ended.append(order)
	walk.call(500.0, "first")
	await _seconds(0.3)
	_check(ended.is_empty(), "the first walk is still under way")
	walk.call(150.0, "second")
	_check(ended == ["first"], "a new order ends the earlier wait at once")
	await _seconds(2.5)
	_check(ended == ["first", "second"], "the second walk arrives")
	_check(absf(photographer.position.x - 150.0) < 3.0, "at the place of the second order")
	await photographer.walk_to(photographer.position.x)
	_check(true, "walking to where one stands returns")


func _test_leaving_ends_the_wait() -> void:
	_stage.cast({Actor.ARCHIVIST: 100.0})
	var archivist := _stage.actor(Actor.ARCHIVIST)
	var ended := [false]
	var walk := func() -> void:
		await archivist.walk_to(500.0)
		ended[0] = true
	walk.call()
	_stage.cast({Actor.PHOTOGRAPHER: 100.0})
	archivist.walk_to(300.0)
	_check(is_equal_approx(archivist.position.x, 300.0), "an order to somebody absent does no harm")
	_check(ended[0], "a character that leaves ends the wait")
	_check(_stage.actor(Actor.ARCHIVIST) == null, "and is not present any more")


func _test_walk_stays_in_the_room() -> void:
	_stage.cast({Actor.PHOTOGRAPHER: 560.0})
	var photographer := _stage.actor(Actor.PHOTOGRAPHER)
	await photographer.walk_to(2000.0)
	_check(photographer.position.x <= StageView.MAX_X + 3.0, "nobody walks out of the room")


func _test_suspect_wait_ends_when_hidden() -> void:
	var ended := [false]
	var enter := func() -> void:
		await _stage.show_suspect(&"mirror")
		ended[0] = true
	enter.call()
	_stage.hide_suspect()
	_check(ended[0], "hiding a suspect ends the wait for the entrance")
	await _stage.show_suspect(&"trophy")
	_check(true, "a suspect enters")
	_stage.hide_suspect()


## The feet are measured where the shoes are drawn, in the middle of a real walk.
func _test_planted_feet_do_not_slide() -> void:
	for id: StringName in [Actor.PHOTOGRAPHER, Actor.ARCHIVIST, Actor.WOMAN]:
		_stage.cast({id: 60.0})
		var actor := _stage.actor(id)
		var steps := [0]
		var count := func() -> void: steps[0] += 1
		actor.stepped.connect(count)
		actor.walk_to(560.0)
		await _seconds(1.2)
		var worst := 0.0
		var measured := 0
		var before := _planted_places(actor)
		for frame in 60:
			await get_tree().process_frame
			var after := _planted_places(actor)
			for foot: Node2D in before:
				if after.has(foot):
					worst = maxf(worst, absf(after[foot] - before[foot]))
					measured += 1
			before = after
		actor.stepped.disconnect(count)
		_check(measured > 20 and worst < ALLOWED_SLIDE,
				"planted feet of %s hold (%.4f, %d)" % [id, worst, measured])
		_check(steps[0] >= 3, "the steps of %s are heard: %d" % [id, steps[0]])


## The place on the floor of each foot that is down, in room units.
func _planted_places(actor: Actor) -> Dictionary:
	var floor_plane: Node2D = actor.get_parent()
	var places := {}
	for foot_name: String in ["%FootLeft", "%FootRight"]:
		var foot: Node2D = actor.get_node(foot_name)
		if is_zero_approx(foot.rotation):
			places[foot] = floor_plane.to_local(foot.global_position).x
	return places


func _test_postures_and_time() -> void:
	_stage.cast({Actor.PHOTOGRAPHER: 200.0})
	var photographer := _stage.actor(Actor.PHOTOGRAPHER)
	photographer.pose = Actor.Pose.AIM
	await _seconds(0.5)
	var aiming: Node2D = photographer.get_node("Figure/Drawing/ArmsAiming")
	_check(aiming.visible, "the camera is in front of the face while a photo is taken")
	photographer.pose = Actor.Pose.NONE
	await _seconds(0.7)
	_check(not aiming.visible, "and is lowered again")
	_stage.set_frozen(true)
	await _seconds(1.0)
	photographer.walk_to(400.0)
	await _seconds(0.2)
	_check(is_equal_approx(photographer.position.x, 200.0), "nobody walks while time stands still")
	_stage.set_frozen(false)
	await photographer.walk_to(260.0)
	_check(absf(photographer.position.x - 260.0) < 3.0, "and the walk goes on afterwards")


func _test_mouth_moves_while_speaking() -> void:
	_stage.cast({Actor.WOMAN: 300.0})
	var woman := _stage.actor(Actor.WOMAN)
	var mouth: Sprite2D = woman.get_node("Figure/Drawing/Mouth/Picture")
	var closed := mouth.texture
	woman.speak(0.4)
	await _seconds(0.05)
	_check(mouth.texture != closed, "the mouth moves while somebody speaks")
	var brows: Sprite2D = woman.get_node("Figure/Drawing/Mouth/Brows")
	var brows_before := brows.transform
	(woman.get_node("%Face") as Face).mouth_opening = 0.6
	_check(brows.transform == brows_before, "the brows stay while the mouth closes halfway")
	await _seconds(0.6)
	_check(mouth.texture == closed, "and rests when the line is said")


func _test_new_feeling_has_a_peak() -> void:
	_stage.cast({Actor.PHOTOGRAPHER: 300.0})
	var photographer := _stage.actor(Actor.PHOTOGRAPHER)
	var face: Face = photographer.get_node("Face")
	face.peak_seconds = 0.4
	photographer.set_mood(&"excited")
	await _seconds(0.2)
	var peak := face.expressions.peak_eyes[&"excited"]
	_check(face.eyes.texture == peak, "a new feeling is strongest at first")
	await _seconds(0.6)
	_check(face.eyes.texture == face.expressions.eyes[&"excited"], "then the eyes open again")
	photographer.set_mood(&"excited")
	await _seconds(0.2)
	_check(face.eyes.texture != peak, "the same feeling has no second peak")


func _test_presses() -> void:
	_stage.spot_pressed.connect(func(id: StringName) -> void: _pressed.append(id))
	_stage.floor_pressed.connect(func(x: float) -> void: _pressed.append(roundi(x)))
	var spot := Spot.new()
	spot.id = &"clock1"
	spot.label = "Clock"
	_stage.show_spots([spot] as Array[Spot])
	await get_tree().process_frame
	await _click(Vector2(178, 152))
	_check(_pressed == [&"clock1"], "a spot can be pressed")
	await _click(Vector2(320, 350))
	_check(_pressed == [&"clock1", 320], "the floor can be pressed: %s" % [_pressed])
	_test_keyboard_reaches_spots()
	_stage.set_frozen(true)
	await _click(Vector2(320, 350))
	_check(_pressed.size() == 2, "nobody walks while time is frozen")


func _test_keyboard_reaches_spots() -> void:
	var button := Button.new()
	add_child(button)
	move_child(button, 0)
	button.grab_focus()
	var next := button.find_next_valid_focus()
	_check(next is SpotButton, "the keyboard goes on to the spots: %s" % [next])
	button.queue_free()


## Presses a place given in room units.
func _click(place: Vector2) -> void:
	var picture_scale := _stage.size.x / 632.0
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = is_pressed
		event.position = get_viewport().get_final_transform() * ((place - Vector2(4, 4)) * picture_scale)
		event.global_position = event.position
		get_viewport().push_input(event)
		await get_tree().process_frame


func _seconds(time: float) -> void:
	await get_tree().create_timer(time).timeout


func _check(is_right: bool, what: String) -> void:
	_report.is_true(is_right, "stage: " + what)
