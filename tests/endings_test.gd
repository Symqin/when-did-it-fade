class_name EndingsTest
extends Node
## The end of the story in the real interface and the real sound: the count, the last page, and
## the music that has to come back whenever somebody leaves in the middle of the silence.

const GAME_UI := preload("res://ui/game_ui.tscn")
const MAIN := "res://game/main.tscn"
const SPEED := 20.0
## For the way through the whole game.
const HIGH_SPEED := 60.0
const PATIENCE_MSEC := 6000
const NEXT := "Next"
const LEAVE_EMPTY := "Leave it empty"

var _story := StoryLibrary.load_all()
var _ui: GameUi
var _answers: Array[StringName] = []


func run(check: Check) -> void:
	_ui = GAME_UI.instantiate()
	add_child(_ui)
	await get_tree().process_frame
	Engine.time_scale = SPEED
	await _test_count(check)
	await _test_last_line(check, false)
	await _test_last_line(check, true)
	await _test_page_that_fills_itself(check)
	_test_language_of_the_page(check)
	_ui.free()
	Engine.time_scale = HIGH_SPEED
	await _test_leaving_in_silence(check)
	Engine.time_scale = 1.0


## Seven hangs, and the button never shows the number that is just written.
func _test_count(check: Check) -> void:
	var screen: CountScreen = _ui.get_node("%CountScreen")
	var next: PaperButton = screen.get_node("%Next")
	var player: AnimationPlayer = screen.get_node("%AnimationPlayer")
	var text := _story.close_ending.count
	var is_over: Array[bool] = [false]
	var count := func() -> void:
		await _ui.count_to_ten(text)
		is_over[0] = true
	count.call()
	check.are_equal(next.text, text.numbers[0], "the word is on the button from the start")
	check.is_true(next.disabled and next.modulate.a == 0.0, "but it cannot be seen or pressed")
	check.is_true(not next.plays_sound, "no click of the interface in the silence")
	await _until(func() -> bool: return player.current_animation_position > 7.0)
	check.is_true(next.disabled and next.modulate.a == 0.0, "seven hangs")
	for number: String in text.numbers:
		await _until(func() -> bool: return not next.disabled)
		check.are_equal(next.text, number, "the next number")
		check.are_equal(next.modulate.a, 1.0, "can be read: " + number)
		next.pressed.emit()
		check.is_true(next.disabled and next.modulate.a == 0.0, "hidden while writing " + number)
	await _until(func() -> bool: return not next.disabled)
	check.are_equal(next.text, text.ready, "then she comes")
	next.pressed.emit()
	check.is_true(is_over[0], "and the count is over")


func _test_last_line(check: Check, is_calm: bool) -> void:
	Motion.is_reduced = is_calm
	var page := _story.close_ending.page
	var screen: EndingScreen = _ui.get_node("%EndingScreen")
	var menu: MenuPanel = screen.get_node("%MenuPanel")
	var last_value: Label = screen.get_node("%Fields").get_child(-1)
	var stamp: Label = screen.get_node("%Stamp")
	_show(page, [SketchPad.MOUTH])
	check.are_equal((screen.get_node("%SketchPad") as SketchPad).strokes.size(), 1, "her drawing")
	check.are_equal(menu.modulate.a, 0.0, "nothing to press before the page has stopped")
	check.is_true(menu.first_choice().disabled, "not even by accident")
	await _until(func() -> bool: return menu.modulate.a == 1.0)
	check.are_equal(menu.first_choice().text, page.last_line.options[0].text, "one button")
	check.are_equal(last_value.text, "Me", "the last field")
	check.are_equal(last_value.modulate.a + stamp.modulate.a, 0.0, "is empty, and there is no stamp")
	menu.first_choice().pressed.emit()
	check.are_equal(_answers.size(), 0, "the page stays")
	await _until(func() -> bool: return last_value.modulate.a == 1.0)
	check.are_equal(stamp.modulate.a, 0.0, "the stamp waits")
	await _until(func() -> bool: return menu.modulate.a == 1.0)
	check.are_equal(stamp.modulate.a, 1.0, "then it is there")
	check.are_equal(menu.first_choice().text, page.menu.options[0].text, "the usual menu")
	menu.first_choice().pressed.emit()
	check.are_equal(_answers, [&"title"] as Array[StringName], "the way to the title")
	Motion.is_reduced = false


func _test_page_that_fills_itself(check: Check) -> void:
	var screen: EndingScreen = _ui.get_node("%EndingScreen")
	var menu: MenuPanel = screen.get_node("%MenuPanel")
	_show(_story.freeze_ending.page, [])
	check.are_equal(menu.modulate.a, 1.0, "its menu is there at once")
	await _until(func() -> bool: return (screen.get_node("%Stamp") as Label).modulate.a == 1.0)
	menu.option_chosen.emit(&"back")
	check.are_equal(_answers, [&"back"] as Array[StringName], "and can be used")


## The settings can be opened over the page.
func _test_language_of_the_page(check: Check) -> void:
	var old_language := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	var page := _story.file_ending.page.with_hour("5:30")
	var fields: GridContainer = _ui.get_node("%EndingScreen").get_node("%Fields")
	_show(page, [])
	var english := _texts_in(fields)
	TranslationServer.set_locale("id")
	_ui.propagate_notification(NOTIFICATION_TRANSLATION_CHANGED)
	var indonesian := _texts_in(fields)
	check.is_true("5:30" in "".join(english) and "5:30" in "".join(indonesian), "the hour stays")
	for i in page.fields.size():
		var value: String = page.fields.values()[i]
		check.are_equal(indonesian[2 * i + 1], tr(value).replace("%s", "5:30"), "translated: " + value)
	check.is_true(english != indonesian, "the page follows the language")
	TranslationServer.set_locale(old_language)
	(_ui.get_node("%EndingScreen") as EndingScreen).option_chosen.emit(&"")


## Leaves the real game for the title at every silent place, as the settings do it.
func _test_leaving_in_silence(check: Check) -> void:
	var close := _story.close_ending
	var report := _story.report
	await _leave_at(check, _story.last_photo.take_photo.prompt, [], false)
	var to_the_camera: Array[String] = [report.hours[1], report.ruled_out.options[1].text]
	await _leave_at(check, _story.file_ending.camera.prompt, to_the_camera)
	var to_the_wardrobe: Array[String] = [LEAVE_EMPTY, report.decision.options[1].text]
	await _leave_at(check, close.count.numbers[0], to_the_wardrobe)
	to_the_wardrobe.append_array(close.count.numbers)
	to_the_wardrobe.append(close.count.ready)
	await _leave_at(check, close.hiding_place.prompt, to_the_wardrobe)


## Presses its way from the title to where this text is seen in silence, and leaves there.
func _leave_at(
		check: Check, place: String, buttons: Array[String], has_last_photo := true) -> void:
	_save_case_at_the_end(has_last_photo)
	var melody: AudioStreamPlayer = Sound.get_node("Music/Melody")
	var main := (load(MAIN) as PackedScene).instantiate()
	add_child(main)
	# Without a graphics card a shader does not know its own first values.
	var veil: CanvasItem = main.find_child("Veil", true, false)
	(veil.material as ShaderMaterial).set_shader_parameter(&"for_a_hint", 0.0)
	var robot := Robot.new(main)
	var is_there := func() -> bool:
		if melody.stream_paused and robot.is_text_visible(place):
			return true
		for text: String in [_story.title.continue_case, NEXT] + buttons:
			var button := robot.find_button(text)
			if button != null:
				robot.press(button)
				return false
		var wardrobe := robot.find_spot(_story.close_ending.wardrobe.spot.id)
		if wardrobe != null and robot.is_text_visible(_story.close_ending.wardrobe.prompt):
			robot.press(wardrobe)
		return false
	check.is_true(await _until(is_there), "silent at: " + place)
	main.call(&"_start_again")
	await get_tree().process_frame
	var is_heard := func() -> bool:
		return melody.playing and not melody.stream_paused and melody.volume_db > -15.0
	check.is_true(await _until(is_heard), "music at the title after: " + place)
	get_child(-1).queue_free()
	await get_tree().process_frame
	get_tree().auto_accept_quit = true
	get_tree().quit_on_go_back = true
	GameState.delete_progress()


func _save_case_at_the_end(has_last_photo: bool) -> void:
	GameState.start_new_case()
	GameState.chapter_index = _story.chapters.size() - 1
	GameState.photos = _story.all_photo_ids()
	var last := _story.last_chapter()
	GameState.finish(StringName("%s/investigation" % last.id))
	for question in last.questions_after(&""):
		GameState.finish(StringName("%s/%s" % [last.id, question.id]))
	if has_last_photo:
		GameState.finish(LastPhoto.FINISHED)
	GameState.save_progress()


func _show(page: EndingPage, strokes: Array[PackedVector2Array]) -> void:
	_answers.clear()
	_answers.append(await _ui.show_ending(page, strokes))


func _texts_in(fields: GridContainer) -> Array[String]:
	var texts: Array[String] = []
	for label: Label in fields.get_children():
		texts.append(label.text)
	return texts


## False when it never came true.
func _until(is_true: Callable) -> bool:
	var deadline := Time.get_ticks_msec() + PATIENCE_MSEC
	while not is_true.call():
		if Time.get_ticks_msec() > deadline:
			return false
		await get_tree().process_frame
	return true
