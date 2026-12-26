class_name OverlayHost
extends Control
## Shows an OverlayScreen over the page and takes care of the keyboard focus.
## There is one at a time; only the settings may lie over another one.

signal settings_requested
signal case_file_requested
signal _screen_closed

const APPEAR_SECONDS := 0.28

## Cannot be reached with the keyboard while a screen lies over it.
@export var page: Control

## The last one is on top, and the only one that is seen.
var _screens: Array[OverlayScreen] = []
## What had the focus before each of them.
var _focus_before: Array[Control] = []

@onready var _wall: WallPaper = $Wall
@onready var _shield: Control = $Shield
@onready var _photo_board: PhotoBoard = %PhotoBoard
@onready var _choice_board: ChoiceBoard = %ChoiceBoard
@onready var _order_board: OrderBoard = %OrderBoard
@onready var _settings: SettingsScreen = %SettingsScreen
@onready var _credits: CreditsScreen = %CreditsScreen


func _ready() -> void:
	hide()
	for screen: OverlayScreen in find_children("*", "OverlayScreen", true, false):
		screen.settings_requested.connect(settings_requested.emit)
		screen.case_file_requested.connect(case_file_requested.emit)
	_settings.credits_requested.connect(show_until.bind(_credits, _credits.closed))


func set_wall_color(color: Color) -> void:
	_wall.color = color


func board_for(question: Question) -> QuestionBoard:
	if question is ChoiceQuestion:
		return _choice_board
	if question is OrderQuestion:
		return _order_board
	return _photo_board


## Fill the screen before opening it, so that it knows what to focus.
## A case file that is still open is put away: the story needs the place now.
func open(screen: OverlayScreen) -> void:
	if not screen.lies_over_others:
		_put_everything_away()
	_focus_before.append(get_viewport().gui_get_focus_owner())
	page.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	if screen.has_opening_sound:
		Sound.play(screen.opening_sound)
	if is_open():
		_screens.back().hide()
	else:
		Motion.fade_in(self, APPEAR_SECONDS)
		_shield.show()
		get_tree().create_timer(APPEAR_SECONDS).timeout.connect(_shield.hide)
	_screens.append(screen)
	_wall.visible = not screen.shows_the_room
	screen.show()
	KeyboardFocus.give(screen.first_focus())


## await: opens the screen, waits for that signal of it, closes it, and returns what the
## signal brought along. While the settings are open, the story waits for its turn.
func show_until(screen: OverlayScreen, answer: Signal) -> Variant:
	while not screen.lies_over_others and _screens.any(_is_waited_for):
		await _screen_closed
		# By then the player may have left the case, and this screen is gone.
		await get_tree().process_frame
	open(screen)
	var brought: Variant = await answer
	close(screen)
	return brought


func _is_waited_for(screen: OverlayScreen) -> bool:
	return screen.lies_over_others and not screen.gives_way


func is_open() -> bool:
	return not _screens.is_empty()


## A screen below the settings can end by itself, like the phone after the message was sent.
func close(screen: OverlayScreen) -> void:
	var was_on_top: bool = screen == _screens.back()
	var place := _screens.find(screen)
	var focus_before: Control = _focus_before.pop_at(place)
	_screens.erase(screen)
	screen.hide()
	_screen_closed.emit()
	if not was_on_top:
		# What had the focus above it was on this screen, which is gone now.
		_focus_before[place] = focus_before
		return
	if is_open():
		_screens.back().show()
		_wall.visible = not _screens.back().shows_the_room
	else:
		hide()
		page.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	KeyboardFocus.give_back(focus_before)


func _put_everything_away() -> void:
	var from_the_top := _screens.duplicate()
	from_the_top.reverse()
	for screen: OverlayScreen in from_the_top:
		screen.closed.emit()
