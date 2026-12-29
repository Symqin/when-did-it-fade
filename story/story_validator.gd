class_name StoryValidator
extends RefCounted
## Finds mistakes in the story files and in the spots of the room scenes: unknown ids,
## missing drawings, spots without text, texts without a spot, spots outside the room.

const FEWEST_PHOTOS := 6
const MOST_PHOTOS := 7
## The board has a letter for this many.
const MOST_WINDOWS := 6

var _problems: Array[String] = []
var _all_photo_ids: Array[StringName] = []


## One sentence for each mistake; empty when all is well.
static func find_problems(story: StoryLibrary) -> Array[String]:
	var validator := StoryValidator.new()
	validator._all_photo_ids = story.all_photo_ids()
	validator._check_photo_ids(story)
	for chapter in story.chapters:
		validator._check_chapter(chapter)
	validator._check_room_scenes(story)
	validator._check_windows(story)
	validator._check_corridors(story)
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
	_expect(photo_ids.size() >= FEWEST_PHOTOS and photo_ids.size() <= MOST_PHOTOS,
			"%s: %d photos are too few or too many" % [place, photo_ids.size()])
	_expect(chapter.clock_spot == &"" or chapter.find_spot(chapter.clock_spot) != null,
			"%s: the clock '%s' is not a spot" % [place, chapter.clock_spot])
	for spot in chapter.spots:
		_check_spot(place, spot)
		if spot.lines.is_empty():
			var is_alone := chapter.alone_until != &""
			_expect((is_alone or spot.photographer_line != "") and spot.archivist_line != "",
					"%s: a detective has nothing to say about '%s'" % [place, spot.id])
		else:
			_check_lines(place, spot.lines)
	_check_spot(place, chapter.shadow.as_spot())
	if chapter.game != null:
		_expect(chapter.game.tip != "", "%s: nobody says how to play" % place)
		for step in chapter.game.steps:
			_check_spot(place, step)
			if not step.lines.is_empty():
				_check_lines(place, step.lines)
	_expect((chapter.alone_until == &"") == chapter.return_lines.is_empty(),
			"%s: whoever comes back says something, and nobody else" % place)
	_check_lines(place, chapter.intro)
	_check_lines(place, chapter.shadow.lines)
	if not chapter.intro_again.is_empty():
		_check_lines(place, chapter.intro_again)
	for photo_count in chapter.meanwhile:
		_expect(not chapter.suspects.is_empty() and photo_count < photo_ids.size(),
				"%s: nobody can interrupt after %d photos" % [place, photo_count])
		_check_lines(place, chapter.meanwhile_after(photo_count), true)
	_expect(not chapter.note_ids().is_empty(), "%s: no question needs the Archivist" % place)
	if not chapter.photos_done.is_empty():
		_check_lines(place, chapter.photos_done)
	_expect(not chapter.board.is_empty(), "%s: the board has no question" % place)
	for question in chapter.board:
		_check_question(place, question, photo_ids)
		_expect(question.after_suspect == &"" or chapter.suspects.any(
				func(suspect: Suspect) -> bool: return suspect.id == question.after_suspect),
				"%s: a question waits for '%s', who is not there" % [place, question.after_suspect])
	for suspect in chapter.suspects:
		_check_suspect(place, suspect, photo_ids)


## Every spot in a room scene must have a text; _check_spot looks the other way round.
func _check_room_scenes(story: StoryLibrary) -> void:
	var told: Dictionary[StringName, Array] = {}
	for chapter in story.chapters:
		told.get_or_add(chapter.room, []).append_array(chapter.photo_ids())
		if chapter.game != null:
			for step in chapter.game.steps:
				told[chapter.room].append(step.id)
	var ending := story.close_ending
	told.get_or_add(story.last_photo.room, []).append(story.last_photo.take_photo.spot.id)
	told.get_or_add(story.file_ending.room, []).append(story.file_ending.camera.spot.id)
	told.get_or_add(ending.room, []).append_array(
			[ending.curtain.spot.id, ending.pencil.spot.id, ending.floor_drawing.spot.id,
			ending.wardrobe.spot.id])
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
	if suspect.statements != null:
		_check_question(place, suspect.statements, photo_ids)


func _check_question(place: String, question: Question, photo_ids: Array[StringName]) -> void:
	_expect(question.question != "" and question.nudge != "",
			"%s: a question has no text or no nudge" % place)
	# The photos beside a few sentences may come from any room.
	var known := _all_photo_ids if question is ChoiceQuestion else photo_ids
	for problem in question.find_problems(known):
		_expect(false, "%s: %s" % [place, problem])
	_expect(question.cutscene == &"" or CutscenePlace.has_scene(question.cutscene),
			"%s: no cutscene '%s'" % [place, question.cutscene])
	if not question.after.is_empty():
		_check_lines(place, question.after)


func _check_windows(story: StoryLibrary) -> void:
	for chapter in story.chapters:
		for question in chapter.board:
			var order := question as OrderQuestion
			if order != null and order.has_windows():
				_expect(story.find_windows(order.ids).size() == order.ids.size(),
						"%s: a window to put in order does not exist" % chapter.id)
				_expect(order.ids.size() <= MOST_WINDOWS,
						"%s: too many windows to put in order" % chapter.id)


func _check_corridors(story: StoryLibrary) -> void:
	var corridors := story.corridors.corridors
	_expect(RoomPlan.SCENES.has(story.corridors.room), "corridors: no such room")
	_expect(corridors.size() == story.chapters.size() - 1,
			"corridors: there must be one after each chapter but the last")
	for corridor in corridors:
		_check_lines("corridors", corridor.lines)
		if not corridor.lines_again.is_empty():
			_check_lines("corridors", corridor.lines_again)
		if not corridor.echo_of.is_empty():
			_check_lines("corridors", corridor.echo_to(CorridorText.ASK))
			_check_lines("corridors", corridor.echo_to(CorridorText.CHEER))
		if not corridor.echo_alone_of.is_empty():
			_expect(corridor.is_left_alone, "corridors: she is not alone")
			_check_lines("corridors", corridor.echo_alone_to(CorridorText.ASK))
			_check_lines("corridors", corridor.echo_alone_to(CorridorText.CHEER))
		if corridor.has_echo_again():
			_check_lines("corridors", corridor.echo_again_to(CorridorText.ASK))
			_check_lines("corridors", corridor.echo_again_to(CorridorText.CHEER))
		for option in corridor.options:
			_expect(option.value in CorridorText.ALL_VALUES,
					"corridors: nobody remembers the choice '%s'" % option.value)
			_check_lines("corridors", corridor.answer_to(option.value))


func _check_shared_scenes(story: StoryLibrary) -> void:
	var scenes: Dictionary[String, Array] = {
		"investigation": [story.investigation.archivist_leaves_shadow],
		"last_photo": [
			story.last_photo.before, story.last_photo.before_again, story.last_photo.developing,
			story.last_photo.after, story.last_photo.after_again,
			story.last_photo.after_asking, story.last_photo.after_cheering,
			story.last_photo.after_sorry, story.last_photo.after_silence, story.last_photo.ending],
		"report": [story.report.left_empty_at_once, story.report.left_empty_after_an_hour],
		"ending_freeze_time": [
			story.freeze_ending.decision, story.freeze_ending.first_room_again],
		"ending_file_an_hour": [
			story.file_ending.decision, story.file_ending.alone, story.file_ending.camera_found],
		"ending_close_the_case": [
			story.close_ending.decision, story.close_ending.found, story.close_ending.curtain_open],
	}
	for choice: StringName in [CorridorText.ASK, CorridorText.CHEER]:
		scenes["ending_close_the_case"].append(story.close_ending.lines_about_door(choice))
	for place in scenes:
		for lines: Array[DialogueLine] in scenes[place]:
			_check_lines(place, lines)
	_check_spot("last_photo", story.last_photo.take_photo.spot)
	_check_spot("ending_file_an_hour", story.file_ending.camera.spot)
	for prompted: PromptedSpot in [
			story.close_ending.curtain, story.close_ending.pencil,
			story.close_ending.floor_drawing, story.close_ending.wardrobe,
			story.close_ending.hiding_place]:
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
