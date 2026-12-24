class_name StoryTest
extends RefCounted
## The story files are complete and fit together; the validator notices when they do not.


func run(check: Check) -> void:
	var story := StoryLibrary.load_all()
	check.are_equal(StoryValidator.find_problems(story), [] as Array[String], "story problems")
	_test_photos(check, story)
	_test_board_answers(check, story)
	_test_validator_notices(check, story)
	_test_validator_compares_with_rooms(check)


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
	var question := story.chapters[0].board[1]
	check.is_true(question.is_solved_by([&"kite", &"drawing"]), "the order does not matter")
	check.is_true(not question.is_solved_by([&"kite"]), "one of two is not enough")
	check.is_true(not question.is_solved_by([&"kite", &"bear"]), "one wrong photo is wrong")
	check.is_true(question.is_half_right([&"kite", &"bear"]), "one of two is half right")
	check.is_true(not question.is_half_right([&"marks", &"bear"]), "two wrong ones are not")


func _test_validator_notices(check: Check, story: StoryLibrary) -> void:
	story.chapters[0].spots[0].area.position.x = 900.0
	story.chapters[1].board[0].answer[0] = &"nonsense"
	story.chapters[2].intro[0].mood = &"nonsense"
	check.are_equal(StoryValidator.find_problems(story).size(), 3, "planted mistakes found")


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
