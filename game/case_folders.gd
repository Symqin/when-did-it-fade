class_name CaseFolders
extends RefCounted
## The folders on the shelf: one for each case that can be saved. Finds room for a new one.

## Answer to the question whether a saved case may be replaced.
const KEEP_CASE := &"keep"

var _ui: GameUi
var _story: StoryLibrary


func _init(ui: GameUi, story: StoryLibrary) -> void:
	_ui = ui
	_story = story


## One for every place, also for the empty ones.
func all() -> Array[CaseFolder]:
	var folders: Array[CaseFolder] = []
	for slot in range(1, GameState.SLOT_COUNT + 1):
		var folder := CaseFolder.new()
		folder.slot = slot
		folders.append(folder)
	for saved in GameState.saved_cases(_story.chapters.size()):
		var folder := folders[saved.slot - 1]
		folder.chapter_title = _story.chapters[saved.chapter_index].title
		folder.saved_on = saved.saved_on()
		folder.photos = _story.find_photos(saved.photo_ids)
	return folders


## The first free folder, or one that the player gives up.
func find_place_for_new_case() -> bool:
	var saved := GameState.saved_cases(_story.chapters.size())
	for slot in range(1, GameState.SLOT_COUNT + 1):
		if not saved.any(func(one: SavedCase) -> bool: return one.slot == slot):
			GameState.slot = slot
			GameState.set_aside_unreadable_file()
			return true
	var given_up := await _ui.ask_saved_case(_story.title.replace_question, all(), true)
	if given_up == 0:
		return false
	var start_over := _story.title.start_over
	if await _ui.choose(start_over.text % given_up, start_over.options) == KEEP_CASE:
		return false
	GameState.slot = given_up
	return true
