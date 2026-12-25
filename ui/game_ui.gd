class_name GameUi
extends Control
## Everything around the picture: bars, dialogue, menus, boards and cards.
##
## Functions marked "await" return once the player has answered. Other folders use only these.

signal freeze_toggled(is_frozen: bool)
signal case_file_requested
signal settings_requested
signal settings_changed(settings: PlayerSettings)
## Actor.PHOTOGRAPHER or Actor.ARCHIVIST
signal detective_selected(id: StringName)
signal hint_requested
signal investigation_finished
## A line of dialogue appears. The game lets the characters act it out.
signal line_started(line: DialogueLine)
signal dialogue_finished

var _layout: ScreenLayout
var _is_in_case := false

@onready var _wall: WallPaper = %Wall
## Carries the theme of the layout for everything in front of the wall.
@onready var _screen: Control = %Screen
@onready var _page: Page = %Page
@onready var _heading: Label = %Heading
@onready var _bar: BarButtons = %BarButtons
@onready var _picture: Control = %Picture
@onready var _title_card: TitleCard = %TitleCard
@onready var _panel: PaperSheet = %Panel
@onready var _dialogue: DialoguePanel = %DialoguePanel
@onready var _menu: MenuPanel = %MenuPanel
@onready var _menu_paper: PaperSheet = %MenuPaper
@onready var _main_menu: MainMenu = %MainMenu
@onready var _strip: PaperSheet = %Strip
@onready var _investigation: InvestigationPanel = %InvestigationPanel
@onready var _press_prompt: Label = %PressPrompt
@onready var _action_buttons: MenuPanel = %ActionButtons
@onready var _overlays: OverlayHost = %OverlayHost
@onready var _photo_board: PhotoBoard = %PhotoBoard
@onready var _choice_board: ChoiceBoard = %ChoiceBoard
@onready var _order_board: OrderBoard = %OrderBoard
@onready var _phone: PhoneScreen = %PhoneScreen
@onready var _case_file: CaseFile = %CaseFile
@onready var _photo_screen: PhotoScreen = %PhotoScreen
@onready var _case_shelf: CaseShelf = %CaseShelf
@onready var _settings: SettingsScreen = %SettingsScreen
@onready var _report: ReportForm = %ReportForm
@onready var _sketch: SketchScreen = %SketchScreen


func _ready() -> void:
	_bar.freeze_toggled.connect(freeze_toggled.emit)
	_bar.case_file_requested.connect(case_file_requested.emit)
	_bar.settings_requested.connect(settings_requested.emit)
	_overlays.settings_requested.connect(settings_requested.emit)
	_settings.changed.connect(settings_changed.emit)
	_investigation.detective_selected.connect(detective_selected.emit)
	_investigation.hint_requested.connect(hint_requested.emit)
	_investigation.finish_requested.connect(investigation_finished.emit)
	resized.connect(_apply_layout)
	_apply_layout()


## True while a screen covers the page, so that keys are meant for that screen.
func is_screen_open() -> bool:
	return _overlays.is_open()


## Puts the picture into its place in the layout. Called once.
func mount_stage(stage: Control) -> void:
	_picture.add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func set_heading(text: String) -> void:
	_heading.text = text


## The colour behind everything changes softly to this one.
func set_wall_color(color: Color) -> void:
	_wall.change_color(color)
	_overlays.set_wall_color(color)


func set_freeze_visible(should_show: bool) -> void:
	_bar.set_freeze_visible(should_show)


## Shows the button's state without sending freeze_toggled.
func set_freeze_pressed(is_pressed: bool) -> void:
	_bar.set_freeze_pressed(is_pressed)


func set_case_file_visible(should_show: bool) -> void:
	_is_in_case = should_show
	_bar.set_case_file_visible(should_show)


## Quiet moments have no buttons beside the picture.
func set_bar_visible(should_show: bool) -> void:
	_bar.visible = should_show


# --- the panel over the picture and the strip below it ---

## await: shows the lines one after another. suspect is needed when one of them speaks.
func say(lines: Array[DialogueLine], suspect: Suspect = null) -> void:
	_show(_panel, _dialogue)
	for line in lines:
		_dialogue.show_line(line, suspect)
		line_started.emit(line)
		await _dialogue.next_pressed
	dialogue_finished.emit()


func show_investigation(status: InvestigationStatus) -> void:
	var is_new := not _investigation.is_visible_in_tree()
	_show(_strip, _investigation)
	_investigation.show_status(status)
	if is_new:
		_investigation.take_focus()


## A sentence that asks to press something in the picture, so it does not lie over it.
func show_prompt(text: String) -> void:
	_show(_strip, _press_prompt)
	_press_prompt.text = text


## await: a sentence (may be empty) with buttons. Returns the value of the chosen one.
## Buttons without a sentence do something in the picture, so they do not lie over it.
func choose(text: String, options: Array[MenuOption]) -> StringName:
	if text.is_empty():
		_show(_strip, _action_buttons)
		_action_buttons.show_menu(text, options)
		return await _action_buttons.option_chosen
	_page.set_strip_room(_is_in_case)
	_show(_panel, _menu)
	_menu.show_menu(text, options)
	return await _menu.option_chosen


## await: the main menu beside the painted title. note: where the latest case was left.
func choose_in_main_menu(
		prompt: String, note: String, options: Array[MenuOption]) -> StringName:
	_page.set_strip_room(false)
	_show(_menu_paper, _main_menu)
	_main_menu.show_menu(prompt, note, options)
	return await _main_menu.option_chosen


func hide_panel() -> void:
	_panel.put_away()
	_menu_paper.put_away()
	_strip.put_away()


# --- over the picture and the whole screen ---

## await: fades to a dark card, runs while_covered behind it, waits, and fades back.
func title_card(
		title: String, subtitle: String, seconds: float,
		while_covered := Callable()) -> void:
	_page.set_strip_room(true)
	await _title_card.present(title, subtitle, seconds, while_covered)


## await: the player tries until the answer is right. photos: see Question.photos_from.
func ask_board(question: Question, photos: Array[Photo]) -> void:
	var board := _board_for(question)
	board.fill(question, photos)
	await _overlays.show_until(board, board.solved)


## await: all photos, hours and notes so far. Returns when closed.
func show_case_file(
		photos: Array[Photo], hours: Array[String], notes: Array[String]) -> void:
	_case_file.fill(photos, hours, notes)
	await _overlays.show_until(_case_file, _case_file.closed)


## await: the player picks one of the saved cases. Returns its slot, or 0 to go back.
func ask_saved_case(
		question: String, folders: Array[CaseFolder], is_for_new_case: bool) -> int:
	_case_shelf.fill(question, folders, is_for_new_case)
	return await _overlays.show_until(_case_shelf, _case_shelf.slot_chosen)


## await: settings are changed in place. Returns true when the player wants to leave the case.
func show_settings(settings: PlayerSettings, can_leave: bool) -> bool:
	_settings.fill(settings, can_leave)
	await _overlays.show_until(_settings, _settings.closed)
	return _settings.wants_title


## await: one large photo with a button to put it down.
func show_photo(title: String, photo: Photo, button_text: String) -> void:
	_photo_screen.fill(title, photo, button_text)
	await _overlays.show_until(_photo_screen, _photo_screen.closed)


## await: the report form. Returns one of the hours, &"blank" or &"freeze".
func ask_report(hours: Array[String], ruled_out: Array[String]) -> StringName:
	_report.fill(hours, ruled_out)
	return await _overlays.show_until(_report, _report.answered)


## await: a message is typed on the old phone, and the player sends it.
func write_message(text: PhoneText) -> void:
	_phone.fill(text)
	await _overlays.show_until(_phone, _phone.closed)


## await: the player draws a face. Returns the lines in the drawing's units (300 x 210).
func draw_face() -> Array[PackedVector2Array]:
	_sketch.start()
	await _overlays.show_until(_sketch, _sketch.pinned)
	return _sketch.strokes()


func _board_for(question: Question) -> QuestionBoard:
	if question is ChoiceQuestion:
		return _choice_board
	if question is OrderQuestion:
		return _order_board
	return _photo_board


func _apply_layout() -> void:
	var layout := ScreenLayout.for_size(size)
	if layout == _layout:
		return
	_layout = layout
	_screen.theme = layout.theme
	_page.change_shape(layout.page)
	for node in find_children("*", "", true, false):
		if node.has_method(&"apply_layout"):
			node.call(&"apply_layout", layout)


func _show(sheet: PaperSheet, part: Control) -> void:
	if sheet == _strip:
		_page.set_strip_room(true)
	for other: PaperSheet in [_panel, _strip, _menu_paper]:
		if other != sheet:
			other.take_away()
	sheet.show_part(part)
