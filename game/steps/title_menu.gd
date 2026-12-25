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
## Answer to the question whether a saved case may be replaced.
const KEEP_CASE := &"keep"


func perform() -> StringName:
	set_surroundings(story.title.heading, story.title.wall_color)
	ui.set_freeze_visible(false)
	ui.set_case_file_visible(false)
	ui.set_bar_visible(false)
	detectives.cast({})
	stage.set_faded(false)
	stage.show_title()
	Sound.set_frozen(false)
	Sound.set_chapter_mood(0)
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
			return await _find_place_for_new_case()
		LOAD_CASE:
			var slot := await ui.ask_saved_case(story.title.load_question, _folders(), false)
			if slot == 0:
				return false
			GameState.slot = slot
			return GameState.load_progress(story.chapters.size())
		SETTINGS:
			await ui.show_settings(GameState.settings, false)
			GameState.save_settings()
			return false
	return true


## The first free folder, or one that the player gives up.
func _find_place_for_new_case() -> bool:
	var saved := GameState.saved_cases(story.chapters.size())
	for slot in range(1, GameState.SLOT_COUNT + 1):
		if not saved.any(func(one: SavedCase) -> bool: return one.slot == slot):
			GameState.slot = slot
			GameState.set_aside_unreadable_file()
			return true
	var given_up := await ui.ask_saved_case(story.title.replace_question, _folders(), true)
	if given_up == 0:
		return false
	var start_over := story.title.start_over
	if await ui.choose(start_over.text % given_up, start_over.options) == KEEP_CASE:
		return false
	GameState.slot = given_up
	return true


## Null when there is none.
func _latest_case() -> SavedCase:
	var latest: SavedCase = null
	for saved in GameState.saved_cases(story.chapters.size()):
		if latest == null or saved.saved_at > latest.saved_at:
			latest = saved
	return latest


## One for every place, also for the empty ones.
func _folders() -> Array[CaseFolder]:
	var folders: Array[CaseFolder] = []
	for slot in range(1, GameState.SLOT_COUNT + 1):
		var folder := CaseFolder.new()
		folder.slot = slot
		folders.append(folder)
	for saved in GameState.saved_cases(story.chapters.size()):
		var folder := folders[saved.slot - 1]
		folder.chapter_title = story.chapters[saved.chapter_index].title
		folder.saved_on = saved.saved_on()
		folder.photos = story.find_photos(saved.photo_ids)
	return folders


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
	if not (OS.has_feature("web") or OS.has_feature("mobile")):
		options.append(MenuOption.new(text.quit, QUIT))
	return options
