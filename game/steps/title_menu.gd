class_name TitleMenu
extends StoryStep
## The painting with the main menu. The outcome is what the player wants to do; the case
## it is about is then the one in GameState.

const CONTINUE_CASE := &"continue_case"
const NEW_CASE := &"new_case"
const LOAD_CASE := &"load_case"
const SETTINGS := &"settings"
const WATCH_ANIMATIONS := &"watch_animations"
const QUIT := &"quit"

## The folders with saved cases.
var _shelf: CaseFolders


func perform() -> StringName:
	_shelf = CaseFolders.new(ui, story)
	set_surroundings(story.title.heading, story.title.wall_color)
	ui.set_freeze_visible(false)
	ui.set_case_file_visible(false)
	ui.set_bar_visible(false)
	detectives.cast({})
	stage.set_faded(false)
	stage.show_title()
	Sound.set_frozen(false)
	Sound.set_clock_ticking(false)
	Sound.set_chapter_mood(0)
	# The player may have left the case in the middle of a silence.
	Sound.resume_music()
	while true:
		var choice := await _ask()
		if await _is_settled(choice):
			return choice if choice != LOAD_CASE else CONTINUE_CASE
	return DONE


func _ask() -> StringName:
	var latest := _latest_case()
	var note := ""
	if latest != null:
		GameState.slot = latest.slot
		GameState.load_progress(story.chapters.size())
		note = story.chapters[latest.chapter_index].title
	return await ui.choose_in_main_menu(story.title.prompt, note, _options(latest != null))


## False when the player changed their mind and the menu has to be shown again.
func _is_settled(choice: StringName) -> bool:
	match choice:
		NEW_CASE:
			return await _shelf.find_place_for_new_case()
		LOAD_CASE:
			var slot := await ui.ask_saved_case(story.title.load_question, _shelf.all(), false)
			if slot == 0:
				return false
			GameState.slot = slot
			return GameState.load_progress(story.chapters.size())
		SETTINGS:
			await ui.show_settings(GameState.settings, false)
			GameState.save_settings()
			return false
	return true


## Null when there is none.
func _latest_case() -> SavedCase:
	var latest: SavedCase = null
	for saved in GameState.saved_cases(story.chapters.size()):
		if latest == null or saved.saved_at > latest.saved_at:
			latest = saved
	return latest


func _options(has_saved_case: bool) -> Array[MenuOption]:
	var text := story.title
	var options: Array[MenuOption] = []
	if has_saved_case:
		options.append(MenuOption.new(text.continue_case, CONTINUE_CASE, true))
	options.append(MenuOption.new(text.new_case, NEW_CASE, not has_saved_case))
	if has_saved_case:
		options.append(MenuOption.new(text.load_case, LOAD_CASE))
	options.append(MenuOption.new(text.settings, SETTINGS))
	options.append(MenuOption.new(text.watch_animations, WATCH_ANIMATIONS))
	if not OS.has_feature("web"):
		options.append(MenuOption.new(text.quit, QUIT))
	return options
