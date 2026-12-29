class_name CutsceneTest
extends Node2D
## Checks the scenes without words: how they end when skipped, and what a picture cannot show.

const _FOLDER := "res://stage/cutscenes/"

var _report: Check


func run(check: Check) -> void:
	_report = check
	for file_name in ResourceLoader.list_directory(_FOLDER):
		if file_name.ends_with(".tscn") and file_name != "cutscene_place.tscn":
			await _test_skipping_ends_in_the_dark(file_name)
	_test_last_photo_is_the_same_on_its_screen()
	await _test_camera_is_no_wind()


## Whatever is shown next must not be seen beside a half-finished picture.
func _test_skipping_ends_in_the_dark(file_name: String) -> void:
	var scene := _add(file_name)
	var ends := [0]
	scene.finished.connect(func() -> void: ends[0] += 1)
	await get_tree().process_frame
	scene.skip()
	var is_over := is_zero_approx(scene.modulate.a)
	if scene.stays_at_the_end:
		is_over = is_equal_approx((scene.get_node("Dark") as CanvasItem).modulate.a, 1.0)
	_check(is_over, "%s is dark or gone after a skip" % file_name)
	_check(ends[0] == 1, "%s ends once when skipped" % file_name)
	scene.queue_free()


## The photo comes up in the cutscene, and the player holds the same one a moment later.
func _test_last_photo_is_the_same_on_its_screen() -> void:
	var scene := _add("developing.tscn")
	var view := (load("res://stage/photo_view.tscn") as PackedScene).instantiate() as Control
	add_child(view)
	for pair: Array in [["Detective", "%Detective"], ["Backdrop", "%Backdrop"]]:
		var here := scene.get_node("Photo/Window/Room/" + pair[0]) as Sprite2D
		var there := view.get_node(pair[1] as String) as Sprite2D
		_check(here.position.is_equal_approx(there.position)
				and here.scale.is_equal_approx(there.scale), "%s is in the same place" % pair[0])
	var window := scene.get_node("Photo/Window") as Polygon2D
	var room := scene.get_node("Photo/Window/Room") as Node2D
	var region := Photo.of_the_last(LastPhotoText.new()).region
	var middle := room.transform * region.get_center()
	_check(middle.distance_to((window.polygon[0] + window.polygon[2]) / 2.0) < 1.0,
			"the photo shows the same part of the room: %s" % middle)
	scene.queue_free()
	view.queue_free()


## A camera that comes closer moves the whole picture, but nobody in it.
func _test_camera_is_no_wind() -> void:
	var camera := Node2D.new()
	var ground := Node2D.new()
	ground.add_to_group(StillGround.GROUP)
	camera.add_child(ground)
	var girl := (load("res://stage/characters/girl.tscn") as PackedScene).instantiate() as Actor
	ground.add_child(girl)
	add_child(camera)
	var hair := girl.find_child("Ponytail1") as SwingingChain
	var step := girl.get_node("Figure/Targets/FootLeft/Step") as LiftedStep
	await get_tree().create_timer(0.8).timeout
	var before := hair.rotation
	var most_swing := 0.0
	var highest_step := 0.0
	for i in 20:
		camera.position.x -= 12.0
		camera.scale += Vector2(0.05, 0.05)
		await get_tree().process_frame
		most_swing = maxf(most_swing, absf(hair.rotation - before))
		highest_step = maxf(highest_step, -step.position.y)
	_check(most_swing < 0.05, "the hair hangs still under a camera: %.3f" % most_swing)
	_check(highest_step < 0.5, "the feet stay down under a camera: %.2f" % highest_step)
	camera.queue_free()


func _add(file_name: String) -> Cutscene:
	var scene := (load(_FOLDER + file_name) as PackedScene).instantiate() as Cutscene
	add_child(scene)
	return scene


func _check(is_right: bool, what: String) -> void:
	_report.is_true(is_right, "cutscene: " + what)
