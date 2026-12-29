class_name OldCaseTest
extends PlaythroughTest
## Cases saved by version 0.9.7 are not asked afterwards for what was added to the game.


func run(check: Check) -> void:
	Engine.time_scale = SPEED
	await _test_older_case_at_report(check)
	await _test_older_case_with_suspect(check)
	GameState.delete_progress()
	Engine.time_scale = 1.0


## A case of 0.9.7 has no answer to the question that came later, and is not asked it now.
func _test_older_case_at_report(check: Check) -> void:
	await _play_from_the_report(Report.BLANK, [], [&"present_room/question_it"])
	check.are_equal(_ui.said, _texts_of(_story.report.left_empty_at_once), "nothing new before it")
	await _tear_down()


## Nor the statements of a suspect whose question it has answered already.
func _test_older_case_with_suspect(check: Check) -> void:
	var chapter := _story.chapters[2]
	var suspect := chapter.suspects[0]
	GameState.start_new_case()
	GameState.chapter_index = 2
	GameState.photos = chapter.photo_ids()
	for part: String in ["investigation", "question_0", suspect.id + "_greeting",
			suspect.id + "_testimony", suspect.id + "_question"]:
		GameState.finish(StringName("%s/%s" % [chapter.id, part]))
	_set_up()
	_ui.choices = [TitleMenu.CONTINUE_CASE]
	_director.begin(_stage, _ui)
	await _ui.choices_used_up
	for option in suspect.statements.options:
		if not option.is_right:
			check.is_true(option.reply.text not in _ui.said, "the statements are not asked")
	await _tear_down()
