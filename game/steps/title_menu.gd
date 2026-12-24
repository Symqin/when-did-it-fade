class_name TitleMenu
extends StoryStep
## The painting with the menu. The outcome is what the player wants to do.

const CONTINUE_CASE := &"continue_case"
const NEW_CASE := &"new_case"
const WATCH_ANIMATIONS := &"watch_animations"


func perform() -> StringName:
	var has_saved_case := GameState.load_progress(story.chapters.size())
	set_surroundings(story.title.heading, story.title.wall_color)
	ui.set_freeze_visible(false)
	ui.set_case_file_visible(false)
	detectives.cast({})
	stage.set_faded(false)
	stage.show_title()
	Sound.set_frozen(false)
	Sound.set_chapter_mood(0)
	return await ui.choose(story.title.prompt, _options(has_saved_case))


func _options(has_saved_case: bool) -> Array[MenuOption]:
	var options: Array[MenuOption] = []
	if has_saved_case:
		var chapter := story.chapters[GameState.chapter_index]
		options.append(MenuOption.new(
				story.title.continue_case % chapter.title, CONTINUE_CASE, true))
		options.append(MenuOption.new(story.title.open_new_case, NEW_CASE))
	else:
		options.append(MenuOption.new(story.title.open_first_case, NEW_CASE, true))
	options.append(MenuOption.new(story.title.watch_animations, WATCH_ANIMATIONS))
	return options
