class_name LensTest
extends Control
## The picture comes closer: what can be pressed comes along, the edge of the room is never
## passed, and a new room is seen whole.

var _stage: StageView


func run(check: Check) -> void:
	_stage = (load("res://stage/stage_view.tscn") as PackedScene).instantiate()
	_stage.size = Vector2(1000, 625)
	add_child(_stage)
	_stage.show_room(&"room_childhood")
	var spot := Spot.new()
	spot.id = &"clock1"
	spot.label = "Clock"
	_stage.show_spots([spot] as Array[Spot])
	await get_tree().process_frame
	var lens: PictureLens = _stage.get_node("%Frame")
	lens.in_seconds = 0.2
	lens.out_seconds = 0.2
	_stage.lean_in(Vector2(178, 152), 1.35)
	await _seconds(0.4)
	check.is_true(is_equal_approx(lens.picture.scale.x, 1.35 * lens.size.x / 632.0), "the picture is closer")
	var room := lens.picture.get_global_transform() * PictureLens.VISIBLE_PART
	check.is_true(room.grow(0.01).encloses(lens.get_global_rect()), "nothing beside the room is seen")
	var pressed: Array[StringName] = []
	_stage.spot_pressed.connect(func(id: StringName) -> void: pressed.append(id))
	var clock := lens.picture.get_transform() * Vector2(178, 152)
	await _click(lens.get_global_transform() * clock)
	check.are_equal(pressed, [&"clock1"] as Array[StringName], "a spot is pressed where it is seen")
	_stage.lean_out()
	await _seconds(0.4)
	check.is_true(is_equal_approx(lens.picture.scale.x, lens.size.x / 632.0), "and the whole room again")
	Cutscene.is_calm = true
	_stage.lean_in(Vector2(178, 152), 1.35)
	await _seconds(0.4)
	var calm_scale := lens.picture.scale.x * 632.0 / lens.size.x
	Cutscene.is_calm = false
	check.is_true(calm_scale > 1.0 and calm_scale < 1.15, "less closely with less motion")
	_stage.show_room(&"room_kitchen")
	check.is_true(is_equal_approx(lens.picture.scale.x, lens.size.x / 632.0), "a new room is seen whole")
	_stage.queue_free()


func _click(place: Vector2) -> void:
	for is_pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = is_pressed
		event.position = get_viewport().get_final_transform() * place
		event.global_position = event.position
		get_viewport().push_input(event)
		await get_tree().process_frame


func _seconds(time: float) -> void:
	await get_tree().create_timer(time).timeout
