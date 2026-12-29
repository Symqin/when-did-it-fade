class_name FakeUi
extends GameUi
## An interface that answers by itself and remembers what it was asked.
## It is never part of the scene tree.

signal investigation_shown(status: InvestigationStatus)
signal prompt_shown
## The game asked for more choices than the test has prepared. It waits forever from here on.
signal choices_used_up
signal never_answered

## Answers for the menus and for the report form, in the order in which they are needed.
var choices: Array[StringName] = []
var report_answers: Array[StringName] = []

## Slots, for the saved cases.
var shelf_answers: Array[int] = []

var shown_folders: Array[CaseFolder] = []
var settings_count := 0
var said: Array[String] = []
## The photos that slid to the counter.
var printed: Array[StringName] = []
var cards: Array[String] = []
## On the last pages.
var stamps: Array[String] = []
var last_status: InvestigationStatus
var shown_photo_count := 0
var shown_hours: Array[String] = []
var shown_notes: Array[CaseNote] = []
var shown_heading: String
## Things a player could not have answered.
var problems: Array[String] = []


func is_screen_open() -> bool:
	return false


func mount_stage(_stage: Control) -> void:
	pass


func set_heading(text: String) -> void:
	shown_heading = text


func set_wall_color(_color: Color) -> void:
	pass


func set_freeze_visible(_is_visible: bool) -> void:
	pass


func set_freeze_pressed(_is_pressed: bool) -> void:
	pass


func set_case_file_visible(_is_visible: bool) -> void:
	pass


func set_bar_visible(_is_visible: bool) -> void:
	pass


func say(lines: Array[DialogueLine], suspect: Suspect = null) -> void:
	for line in lines:
		if line.speaker == DialogueLine.SUSPECT and suspect == null:
			problems.append("nobody there to say: " + line.text)
		said.append(line.text)
		line_started.emit(line)
		await next_frame()
	dialogue_finished.emit()


func show_investigation(status: InvestigationStatus) -> void:
	last_status = status
	investigation_shown.emit(status)


func show_print(photo: Photo) -> void:
	printed.append(photo.id)


func show_prompt(text: String) -> void:
	said.append(text)
	prompt_shown.emit()


func choose(_text: String, options: Array[MenuOption]) -> StringName:
	await next_frame()
	if choices.is_empty():
		choices_used_up.emit()
		await never_answered
	var choice: StringName = choices.pop_front()
	if not options.any(func(option: MenuOption) -> bool: return option.value == choice):
		problems.append("no button for '%s'" % choice)
	return choice


func choose_in_main_menu(
		_prompt: String, _note: String, options: Array[MenuOption]) -> StringName:
	return await choose("", options)


func ask_saved_case(
		_question: String, folders: Array[CaseFolder], _is_for_new_case: bool) -> int:
	await next_frame()
	shown_folders = folders
	return shelf_answers.pop_front()


func show_settings(_settings_to_change: PlayerSettings, _can_leave: bool) -> bool:
	settings_count += 1
	await next_frame()
	return false


func hide_panel() -> void:
	pass


func title_card(
		title: String, _subtitle: String, seconds: float,
		while_covered := Callable()) -> void:
	cards.append(title)
	if while_covered.is_valid():
		while_covered.call()
	await (Engine.get_main_loop() as SceneTree).create_timer(seconds).timeout


func ask_board(question: Question, photos: Array[Photo]) -> void:
	for id in _photos_needed_for(question):
		if not photos.any(func(photo: Photo) -> bool: return photo.id == id):
			problems.append("photo '%s' is missing on the board" % id)
	if question is ChoiceQuestion:
		for option in (question as ChoiceQuestion).options:
			if not option.is_right:
				said.append(option.reply.text)
	elif question is PhotoQuestion:
		for photo in photos:
			var reply := (question as PhotoQuestion).reply_to([photo.id])
			if reply != null:
				said.append(reply.text)
	await next_frame()


func write_message(text: PhoneText) -> void:
	said.append(text.message)
	said.append(text.reply)
	await next_frame()


func show_case_file(
		photos: Array[Photo], hours: Array[String], notes: Array[CaseNote]) -> void:
	shown_notes = notes
	shown_photo_count = photos.size()
	shown_hours = hours
	await next_frame()


func show_photo(_title: String, photo: Photo, _button_text: String) -> void:
	if photo == null or photo.kind != Photo.Kind.LAST:
		problems.append("the last photo is not the last photo")
	await next_frame()


func show_ending(page: EndingPage, strokes: Array[PackedVector2Array]) -> StringName:
	if strokes.is_empty() == (page.stamp == "Case closed"):
		problems.append("the wrong drawing on the page '%s'" % page.stamp)
	stamps.append(page.stamp)
	return await choose(page.menu.text, page.menu.options)


func ask_report(hours: Array[String], ruled_out: Array[String]) -> StringName:
	await next_frame()
	var answer: StringName = report_answers.pop_front()
	if String(answer) in ruled_out or (":" in answer and String(answer) not in hours):
		problems.append("the hour '%s' cannot be chosen" % answer)
	return answer


func count_to_ten(text: CountText) -> void:
	await next_frame()
	said.append(text.ready)


func draw_face() -> Array[PackedVector2Array]:
	await next_frame()
	return [PackedVector2Array([Vector2(140, 90), Vector2(170, 90)])]


func _photos_needed_for(question: Question) -> Array[StringName]:
	if question is PhotoQuestion:
		return (question as PhotoQuestion).answer
	if question is ChoiceQuestion:
		return (question as ChoiceQuestion).photo_ids
	var order := question as OrderQuestion
	var none: Array[StringName] = []
	return order.answer if order.has_windows() else none


func next_frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame
