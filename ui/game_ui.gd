class_name GameUi
extends Control
## Everything around the picture: bars, dialogue, menus, boards and cards.
##
## Functions marked "await" return once the player has answered.
## CONTRACT: other folders use only what is declared here.

signal freeze_toggled(is_frozen: bool)
signal case_file_requested
signal sound_toggled(is_on: bool)
## Actor.PHOTOGRAPHER or Actor.ARCHIVIST
signal detective_selected(id: StringName)
signal hint_requested
## A line of dialogue appears. The game lets the characters act it out.
signal line_started(line: DialogueLine)
signal dialogue_finished

## The detective working at the moment, the number of photos and a tip.
class InvestigationStatus:
	var detective: StringName
	var photos_taken: int
	var photos_needed: int
	var tip: String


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
@onready var _strip: PaperSheet = %Strip
@onready var _investigation: InvestigationPanel = %InvestigationPanel
@onready var _press_prompt: Label = %PressPrompt
@onready var _action_buttons: MenuPanel = %ActionButtons
@onready var _overlays: OverlayHost = %OverlayHost
@onready var _board: PhotoBoard = %PhotoBoard
@onready var _case_file: CaseFile = %CaseFile
@onready var _photo_screen: PhotoScreen = %PhotoScreen
@onready var _report: ReportForm = %ReportForm
@onready var _sketch: SketchScreen = %SketchScreen


func _ready() -> void:
	_bar.freeze_toggled.connect(freeze_toggled.emit)
	_bar.case_file_requested.connect(case_file_requested.emit)
	_bar.sound_toggled.connect(sound_toggled.emit)
	_investigation.detective_selected.connect(detective_selected.emit)
	_investigation.hint_requested.connect(hint_requested.emit)
	resized.connect(_apply_layout)
	_apply_layout()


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


func set_sound_on(is_on: bool) -> void:
	_bar.set_sound_on(is_on)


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


func hide_panel() -> void:
	_panel.put_away()
	_strip.put_away()


# --- over the picture and the whole screen ---

## await: fades to a dark card, runs while_covered behind it, waits, and fades back.
func title_card(
		title: String, subtitle: String, seconds: float,
		while_covered := Callable()) -> void:
	_page.set_strip_room(true)
	await _title_card.present(title, subtitle, seconds, while_covered)


## await: the player chooses photos until the answer is right.
func ask_board(question: BoardQuestion, photos: Array[Photo]) -> void:
	_board.fill(question, photos)
	Sound.play(Sound.Effect.PAPER_PLACE)
	_overlays.open(_board)
	await _board.solved
	_overlays.close()


## await: all photos so far and the hours found. Returns when closed.
func show_case_file(photos: Array[Photo], hours: Array[String]) -> void:
	_case_file.fill(photos, hours)
	Sound.play(Sound.Effect.PAPER_OPEN)
	_overlays.open(_case_file)
	await _case_file.closed
	_overlays.close()


## await: one large photo with a button to put it down.
func show_photo(title: String, photo: Photo, button_text: String) -> void:
	_photo_screen.fill(title, photo, button_text)
	Sound.play(Sound.Effect.PAPER_PLACE)
	_overlays.open(_photo_screen)
	await _photo_screen.closed
	_overlays.close()


## await: the report form. Returns one of the hours, &"blank" or &"freeze".
func ask_report(hours: Array[String], ruled_out: Array[String]) -> StringName:
	_report.fill(hours, ruled_out)
	Sound.play(Sound.Effect.PAPER_OPEN)
	_overlays.open(_report)
	var answer: StringName = await _report.answered
	_overlays.close()
	return answer


## await: the player draws a face. Returns the lines in the drawing's units (300 x 210).
func draw_face() -> Array[PackedVector2Array]:
	_sketch.start()
	Sound.play(Sound.Effect.PAPER_OPEN)
	_overlays.open(_sketch)
	await _sketch.pinned
	_overlays.close()
	return _sketch.strokes()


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
	(_panel if sheet == _strip else _strip).take_away()
	sheet.show_part(part)
