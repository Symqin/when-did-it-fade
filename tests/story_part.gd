class_name StoryPart
extends RefCounted
## The chapters one run of the real playthrough goes through, and the folder for its pictures.

const FOLDER := "user://playthrough"
const FROM := "--from="
const UNTIL := "--until="

var first_chapter := 1
var last_chapter := 1
var folder := FOLDER


## The whole story, unless the command line asks for a part.
static func from_arguments(story: StoryLibrary) -> StoryPart:
	var part := StoryPart.new()
	part.last_chapter = story.chapters.size()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(FROM):
			part.first_chapter = int(argument.trim_prefix(FROM))
			part.folder = "%s_from_%d" % [FOLDER, part.first_chapter]
		elif argument.begins_with(UNTIL):
			part.last_chapter = int(argument.trim_prefix(UNTIL))
	return part


## Nothing to do for the first chapter: that is a new case.
func save_progress_before(story: StoryLibrary) -> void:
	if first_chapter == 1:
		return
	GameState.start_new_case()
	GameState.chapter_index = first_chapter - 1
	for index in first_chapter - 1:
		for photo_id in story.chapters[index].photo_ids():
			GameState.add_photo(photo_id)
	GameState.save_progress()
