class_name MainMenuTest
extends Node
## The main menu with a fake interface: settings, loading, and a new case when no folder is free.

const DIRECTOR := preload("res://game/director.tscn")

var _story := StoryLibrary.load_all()
var _stage: FakeStage
var _ui: FakeUi
var _director: Director


func run(check: Check) -> void:
	await _test_main_menu(check)


## Every folder is full: a new case asks for one of them. Loading opens the one that is picked.
func _test_main_menu(check: Check) -> void:
	for slot in range(1, GameState.SLOT_COUNT + 1):
		GameState.slot = slot
		GameState.start_new_case()
		GameState.chapter_index = slot
		GameState.save_progress()
	_set_up()
	Sound.set_clock_ticking(true)
	_ui.choices = [
		TitleMenu.SETTINGS, TitleMenu.NEW_CASE, TitleMenu.NEW_CASE, CaseFolders.KEEP_CASE,
		TitleMenu.LOAD_CASE, TitleMenu.LOAD_CASE,
	]
	_ui.shelf_answers = [CaseShelf.NONE, 1, CaseShelf.NONE, 3]
	_director.begin(_stage, _ui)
	await _case_opened()
	check.is_true(not _is_clock_ticking(), "the clock of a case that was left is silent")
	check.are_equal(_ui.settings_count, 1, "settings were shown")
	check.are_equal(_ui.shown_folders.size(), GameState.SLOT_COUNT, "a folder for every slot")
	check.are_equal(GameState.slot, 3, "the picked case is played")
	check.are_equal(_ui.shown_heading, _story.chapters[3].title, "in its room")
	check.are_equal(GameState.saved_cases(_story.chapters.size()).size(), 3, "nothing was lost")
	await _tear_down()
	_set_up()
	_ui.choices = [TitleMenu.NEW_CASE, &"start_over"]
	_ui.shelf_answers = [2]
	_director.begin(_stage, _ui)
	await _case_opened()
	check.are_equal(GameState.slot, 2, "the given up folder is used")
	check.are_equal(_ui.shown_heading, _story.chapters[0].title, "for a case from the start")
	await _tear_down()
	for slot in range(GameState.SLOT_COUNT, 0, -1):
		GameState.slot = slot
		GameState.delete_progress()


## The fake interface has no more answers: the menu is over, and the case began to speak.
func _case_opened() -> void:
	while _ui.cards.is_empty():
		await get_tree().process_frame


func _is_clock_ticking() -> bool:
	return (Sound.find_child("Ticking", true, false) as AudioStreamPlayer).playing


func _set_up() -> void:
	_stage = FakeStage.new()
	_ui = FakeUi.new()
	_director = DIRECTOR.instantiate()
	add_child(_director)


func _tear_down() -> void:
	await get_tree().process_frame
	_director.free()
	_ui.free()
	_stage.free()
