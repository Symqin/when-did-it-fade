class_name StoryValidator
extends RefCounted
## Finds mistakes in the story files and in the spots of the room scenes: unknown ids,
## missing drawings, spots without text, texts without a spot, spots outside the room.

const PHOTOS_PER_ROOM := 6

var _problems: Array[String] = []


## One sentence for each mistake; empty when all is well.
static func find_problems(story: StoryLibrary) -> Array[String]:
	var validator := StoryValidator.new()
	validator._check_photo_ids(story)
	for chapter in story.chapters:
		validator._check_chapter(chapter)
	validator._check_room_scenes(story)
	validator._check_shared_scenes(story)
	validator._check_report(story)
	return validator._problems


func _check_photo_ids(story: StoryLibrary) -> void:
	var seen: Array[StringName] = []
	for id in story.all_photo_ids():
		_expect(id != &"", "a photo has no id")
		_expect(id not in seen, "two photos are called '%s'" % id)
		seen.append(id)


func _check_chapter(chapter: Chapter) -> void:
	var place := String(chapter.id)
	var photo_ids := chapter.photo_ids()
	_expect(RoomPlan.SCENES.has(chapter.room), "%s: no room '%s'" % [place, chapter.room])
	_expect(": " in chapter.title, "%s: the title needs the form 'Chapter 1: Name'" % place)
	_expect(photo_ids.size() == PHOTOS_PER_ROOM,
			"%s: %d photos instead of %d" % [place, photo_ids.size(), PHOTOS_PER_ROOM])
	_expect(chapter.clock_spot == &"" or chapter.find_spot(chapter.clock_spot) != null,
			"%s: the clock '%s' is not a spot" % [place, chapter.clock_spot])
	for spot in chapter.spots:
		_check_spot(place, spot)
		_expect(spot.photographer_line != "" and spot.archivist_line != "",
				"%s: a detective has nothing to say about '%s'" % [place, spot.id])
	_check_spot(place, chapter.shadow.as_spot())
	_check_lines(place, chapter.intro)
	_check_lines(place, chapter.shadow.lines)
	_check_lines(place, chapter.photos_done)
	_expect(not chapter.board.is_empty(), "%s: the board has no question" % place)
	for question in chapter.board:
		_check_question(place, question, photo_ids)
	for suspect in chapter.suspects:
		_check_suspect(place, suspect, photo_ids)


## Every spot in a room scene must have a text; _check_spot looks the other way round.
func _check_room_scenes(story: StoryLibrary) -> void:
	var told: Dictionary[StringName, Array] = {}
	for chapter in story.chapters:
		told.get_or_add(chapter.room, []).append_array(chapter.photo_ids())
	var ending := story.close_ending
	told.get_or_add(story.last_photo.room, []).append(story.last_photo.take_photo.spot.id)
	told.get_or_add(ending.room, []).append_array(
			[ending.curtain.spot.id, ending.pencil.spot.id, ending.floor_drawing.spot.id])
	for room in told:
		var plan := RoomPlan.of(room)
		for id in plan.spot_areas:
			_expect(id in told[room], "%s: the story has no text for the spot '%s'" % [room, id])
		for id in plan.repeated_ids:
			_expect(false, "%s: two spots are called '%s'" % [room, id])


func _check_suspect(place: String, suspect: Suspect, photo_ids: Array[StringName]) -> void:
	for part: String in ["_body", "_head"]:
		_expect(ArtCatalog.has(StringName(suspect.id + part)),
				"%s: no drawing '%s%s'" % [place, suspect.id, part])
	_expect(suspect.name != "", "%s: '%s' has no name" % [place, suspect.id])
	_check_lines(place, suspect.testimony, true)
	_check_lines(place, suspect.cleared, true)
	_check_question(place, suspect.question, photo_ids)


func _check_question(
		place: String, question: BoardQuestion, photo_ids: Array[StringName]) -> void:
	_expect(question.question != "" and question.nudge != "",
			"%s: a question has no text or no nudge" % place)
	_expect(not question.answer.is_empty(), "%s: a question has no answer" % place)
	for id in question.answer:
		_expect(id in photo_ids, "%s: the answer '%s' is not a photo of the room" % [place, id])
	if not question.after.is_empty():
		_check_lines(place, question.after)


func _check_shared_scenes(story: StoryLibrary) -> void:
	var scenes: Dictionary[String, Array] = {
		"investigation": [story.investigation.archivist_leaves_shadow],
		"last_photo": [
			story.last_photo.before, story.last_photo.developing, story.last_photo.after],
		"report": [story.report.left_empty_at_once, story.report.left_empty_after_an_hour],
		"ending_freeze_time": [
			story.freeze_ending.decision, story.freeze_ending.first_room_again],
		"ending_close_the_case": [
			story.close_ending.decision, story.close_ending.curtain_open],
	}
	for place in scenes:
		for lines: Array[DialogueLine] in scenes[place]:
			_check_lines(place, lines)
	_check_spot("last_photo", story.last_photo.take_photo.spot)
	for prompted: PromptedSpot in [
			story.close_ending.curtain, story.close_ending.pencil,
			story.close_ending.floor_drawing]:
		_check_spot("ending_close_the_case", prompted.spot)


func _check_report(story: StoryLibrary) -> void:
	_expect(story.report.hours == story.hours_on(story.all_photo_ids()),
			"report: the hours are not those on the clocks")
	for hour in story.report.hours:
		_check_lines("report", story.report.why_not(hour))


func _check_spot(place: String, spot: Spot) -> void:
	_expect(spot.label != "", "%s: '%s' has no label" % [place, spot.id])
	if not spot.area.has_area():
		_expect(false, "%s: the room scene has no spot '%s'" % [place, spot.id])
		return
	_expect(Rect2(Vector2.ZERO, Photo.ROOM_SIZE).encloses(spot.area),
			"%s: '%s' is not inside the room" % [place, spot.id])


func _check_lines(
		place: String, lines: Array[DialogueLine], suspect_may_speak := false) -> void:
	_expect(not lines.is_empty(), "%s: a dialogue is empty" % place)
	for line in lines:
		_expect(line.text != "", "%s: %s says nothing" % [place, line.speaker])
		if line.speaker == DialogueLine.SUSPECT:
			_expect(suspect_may_speak, "%s: a suspect speaks who is not there" % place)
		else:
			var portrait := "portrait_%s_%s" % [line.speaker, line.mood]
			_expect(ArtCatalog.has(StringName(portrait)), "%s: no drawing '%s'" % [place, portrait])


func _expect(is_fine: bool, problem: String) -> void:
	if not is_fine:
		_problems.append(problem)
