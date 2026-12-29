class_name StoryTest
extends RefCounted
## The story files are complete and fit together; the validator notices when they do not.


func run(check: Check) -> void:
	var story := StoryLibrary.load_all()
	check.are_equal(StoryValidator.find_problems(story), [] as Array[String], "story problems")
	_test_photos(check, story)
	_test_board_answers(check, story)
	_test_other_questions(check, story)
	_test_windows(check, story)
	_test_validator_notices(check, story)
	_test_validator_notices_replies(check)
	_test_validator_compares_with_rooms(check)
	_test_translations(check)


func _test_photos(check: Check, story: StoryLibrary) -> void:
	for id in story.all_photo_ids():
		var photo := story.find_photo(id)
		check.is_true(photo != null, "photo '%s' can be found" % id)
		if photo != null:
			check.is_true(photo.region.has_area(), "photo '%s' shows something" % id)
	check.is_true(story.find_photo(&"nonsense") == null, "an unknown photo is null")
	check.are_equal(story.hours_on([&"clock2"] as Array[StringName]),
			["10:07"] as Array[String], "hours on one clock")


func _test_board_answers(check: Check, story: StoryLibrary) -> void:
	var question: PhotoQuestion = story.chapters[0].board[2]
	check.is_true(question.is_solved_by([&"shadow_childhood_room", &"drawing"]), "the order does not matter")
	check.is_true(not question.is_solved_by([&"shadow_childhood_room"]), "one of two is not enough")
	check.is_true(not question.is_solved_by([&"shadow_childhood_room", &"bear"]), "one wrong photo is wrong")
	check.is_true(question.is_half_right([&"shadow_childhood_room", &"bear"]), "one of two is half right")
	check.is_true(not question.is_half_right([&"marks", &"bear"]), "two wrong ones are not")


func _test_other_questions(check: Check, story: StoryLibrary) -> void:
	var careful := story.chapters[1].suspects[0]
	check.is_true(careful.statements.right_option().text in careful.question.question,
			"the untrue sentence is quoted when the photo is asked for")
	var note := (careful.question as ChoiceQuestion).right_option()
	check.are_equal(note.text, story.find_notes([&"wet_window"])[0].words(), "an answer is a note")
	check.are_equal(story.chapters[1].note_ids().size(), 3, "notes the kitchen asks for")
	var comparer := story.chapters[2].suspects[0]
	check.is_true(comparer.statements.right_option().text in comparer.question.question,
			"the Comparer's untrue sentence is quoted when the note is asked for")
	check.are_equal((comparer.question as ChoiceQuestion).right_option().note_id, &"rank",
			"the ranking shows who wrote it")
	var applause: PhotoQuestion = story.chapters[3].suspects[0].question
	check.is_true(applause.is_solved_by([&"shadow_school_hall"]) and applause.is_solved_by([&"snapshot"]),
			"two photos fit equally well")
	check.are_equal(applause.reply_to([&"photo_row"]).speaker, &"archivist", "a wrong photo is answered")
	check.is_true(applause.reply_to([&"programme"]) == null, "or not")
	var order: OrderQuestion = story.chapters[4].board[0]
	check.are_equal(order.words_of(order.answer[4]), "later", "the last message")
	check.is_true(not order.has_windows(), "messages are words")
	var office := story.chapters[5]
	check.are_equal(office.questions_after(&"").size(), 0, "the office begins with a suspect")
	check.are_equal(office.questions_after(&"clockman").size(), 1, "the board comes after the clock")
	var success := office.suspects[1]
	check.is_true(success.statements.right_option().text in success.question.question,
			"the note is asked for with the sentence that was found out")
	var last_board: Array[StringName] = []
	for question in story.chapters[6].board:
		last_board.append(question.id)
	check.are_equal(last_board.find(&"question_it"), 2, "who was it comes after the windows")
	check.are_equal(last_board.find(&"question_waiting"), 3, "and before what M. waited for")


## The puzzle needs its own drawing of every window.
func _test_windows(check: Check, story: StoryLibrary) -> void:
	var order: OrderQuestion = story.chapters[6].board[1]
	var windows := order.photos_from(story, [])
	check.are_equal(windows.size(), 4, "windows to put in order")
	for photo in windows:
		check.is_true(photo.closeup != null, "'%s' shows who is outside" % photo.id)


func _test_validator_notices(check: Check, story: StoryLibrary) -> void:
	story.chapters[0].spots[0].area.position.x = 900.0
	(story.chapters[1].board[0] as PhotoQuestion).answer[0] = &"nonsense"
	story.chapters[2].intro[0].mood = &"nonsense"
	(story.chapters[4].board[0] as OrderQuestion).answer.pop_back()
	story.chapters[5].board[0].after_suspect = &"nobody"
	story.corridors.corridors.pop_back()
	check.are_equal(StoryValidator.find_problems(story).size(), 6, "planted mistakes found")


## A reply to a right photo, or to one that is not on the board, would never be heard.
func _test_validator_notices_replies(check: Check) -> void:
	for id: StringName in [&"snapshot", &"shadow_school_hall", &"bear"]:
		var story := StoryLibrary.load_all()
		var question: PhotoQuestion = story.chapters[3].suspects[0].question
		question.replies[id] = question.replies[&"photo_row"]
		_expect_one_problem(check, story, "the reply to '%s' is never said" % id)


func _test_validator_compares_with_rooms(check: Check) -> void:
	var story := StoryLibrary.load_all()
	var plan := RoomPlan.of(story.chapters[0].room)
	check.are_equal(story.chapters[0].spots[0].area, plan.area_of(&"bear"), "area from the room")

	plan.spot_areas[&"nobody"] = Rect2(10, 10, 20, 20)
	_expect_one_problem(check, story, "no text for the spot 'nobody'")
	plan.spot_areas.erase(&"nobody")

	plan.repeated_ids.append(&"bear")
	_expect_one_problem(check, story, "two spots are called 'bear'")
	plan.repeated_ids.clear()

	story.chapters[0].spots[0].area = plan.area_of(&"nobody")
	_expect_one_problem(check, story, "the room scene has no spot 'bear'")


func _expect_one_problem(check: Check, story: StoryLibrary, words: String) -> void:
	var problems := StoryValidator.find_problems(story)
	check.is_true(problems.size() == 1 and words in problems[0],
			"the validator says \"%s\": %s" % [words, problems])


## Everything that is said exists in every language, and nothing that is said no longer.
func _test_translations(check: Check) -> void:
	var read := SpokenTexts.find_all()
	var sources := _read_sources("res://story/") + _read_sources("res://ui/")
	sources += _read_sources("res://stage/cutscenes/")
	for locale: String in PlayerSettings.LANGUAGES:
		if locale == "en":
			continue
		var translated := TranslationServer.get_translation_object(locale).get_message_list()
		for text in read:
			check.is_true(text in translated, "%s: missing: %s" % [locale, text])
		for text in translated:
			var written := "\"%s\"" % text.c_escape().replace("\\'", "'")
			check.is_true(written in sources, "%s: stands nowhere: %s" % [locale, text])


## Everything that is written in the story files, scenes and scripts of a folder.
func _read_sources(folder: String) -> String:
	var sources := ""
	for file_name in DirAccess.get_files_at(folder):
		if file_name.get_extension() in ["json", "tscn", "gd"]:
			sources += FileAccess.get_file_as_string(folder + file_name)
	for name in DirAccess.get_directories_at(folder):
		sources += _read_sources(folder + name + "/")
	return sources
