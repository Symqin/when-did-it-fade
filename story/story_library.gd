class_name StoryLibrary
extends RefCounted
## The whole story, read from the files in story/data.

const FOLDER := "res://story/data/"
## The chapters in the order in which they are played.
const CHAPTER_FILES: Array[String] = [
	"chapter_1_childhood_room.json",
	"chapter_2_kitchen.json",
	"chapter_3_classroom.json",
	"chapter_4_school_hall.json",
	"chapter_5_waiting_room.json",
	"chapter_6_office.json",
	"chapter_7_present_room.json",
]

var chapters: Array[Chapter] = []
var title: TitleText
var investigation: InvestigationText
var corridors: CorridorsText
var last_photo: LastPhotoText
var report: ReportText
var freeze_ending: FreezeEndingText
var file_ending: FileEndingText
var close_ending: CloseEndingText
var animation_viewer: AnimationViewerText


static func load_all() -> StoryLibrary:
	var story := StoryLibrary.new()
	for file_name in CHAPTER_FILES:
		story.chapters.append(Chapter.from_dict(_read(file_name)))
	story._write_notes_into_questions()
	story.title = TitleText.from_dict(_read("title.json"))
	story.investigation = InvestigationText.from_dict(_read("investigation.json"))
	story.corridors = CorridorsText.from_dict(_read("corridors.json"))
	story.last_photo = LastPhotoText.from_dict(_read("last_photo.json"))
	story.report = ReportText.from_dict(_read("report.json"))
	story.freeze_ending = FreezeEndingText.from_dict(_read("ending_freeze_time.json"))
	story.file_ending = FileEndingText.from_dict(_read("ending_file_an_hour.json"))
	story.close_ending = CloseEndingText.from_dict(_read("ending_close_the_case.json"))
	story.animation_viewer = AnimationViewerText.from_dict(_read("animation_viewer.json"))
	if OS.has_feature("editor"):
		RoomPlan.refresh_file()
		for problem in StoryValidator.find_problems(story):
			push_error("Story: " + problem)
	return story


## The photo with this id, or null when no chapter asks for it.
func find_photo(photo_id: StringName) -> Photo:
	if photo_id == last_photo.take_photo.spot.id:
		return Photo.of_the_last(last_photo)
	for chapter in chapters:
		if chapter.shadow.id == photo_id:
			return Photo.of_shadow(chapter)
		var spot := chapter.find_spot(photo_id)
		if spot != null:
			return Photo.of_spot(chapter, spot)
	return null


func find_photos(photo_ids: Array[StringName]) -> Array[Photo]:
	var photos: Array[Photo] = []
	for photo_id in photo_ids:
		var photo := find_photo(photo_id)
		if photo != null:
			photos.append(photo)
	return photos


## What the Archivist wrote about these spots.
func find_notes(spot_ids: Array[StringName]) -> Array[CaseNote]:
	var notes: Array[CaseNote] = []
	for spot_id in spot_ids:
		for chapter in chapters:
			var spot := chapter.find_spot(spot_id)
			if spot != null and spot.archivist_line != "":
				notes.append(CaseNote.of_spot(chapter, spot))
	return notes


## What was seen through the windows with these ids, in whichever rooms they are.
func find_windows(spot_ids: Array[StringName]) -> Array[Photo]:
	var windows: Array[Photo] = []
	for spot_id in spot_ids:
		for chapter in chapters:
			var spot := chapter.find_spot(spot_id)
			if spot != null:
				windows.append(Photo.of_spot(chapter, spot))
	return windows


## Every photo there is, the last one included.
func all_photo_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for chapter in chapters:
		ids.append_array(chapter.photo_ids())
	ids.append(last_photo.take_photo.spot.id)
	return ids


## The hours on the clocks that have been photographed.
func hours_on(photo_ids: Array[StringName]) -> Array[String]:
	var hours: Array[String] = []
	for chapter in chapters:
		if chapter.clock_time != "" and chapter.clock_spot in photo_ids:
			hours.append(chapter.clock_time)
	return hours


func last_chapter() -> Chapter:
	return chapters.back()


## A question may ask for what was noted in its own room or in one before it.
func _write_notes_into_questions() -> void:
	var spots: Array[Spot] = []
	for chapter in chapters:
		spots.append_array(chapter.spots)
		for asked in chapter.choice_questions():
			asked.fill_in_notes(spots)


static func _read(file_name: String) -> Dictionary:
	var parser := JSON.new()
	var error := parser.parse(FileAccess.get_file_as_string(FOLDER + file_name))
	if error != OK or parser.data is not Dictionary:
		push_error("Story: %s, line %d: %s" % [
				file_name, parser.get_error_line(), parser.get_error_message()])
		return {}
	return parser.data
