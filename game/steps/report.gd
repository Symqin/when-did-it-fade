class_name Report
extends StoryStep
## The form asks for an hour, and no hour fits. The outcome decides the ending:
## FREEZE_TIME, CLOSE_CASE, or the hour that is filed although it does not fit.

const FREEZE_TIME := &"freeze"
const CLOSE_CASE := &"close"
## In the menu about an hour that does not fit: it stands in the form all the same.
const FILE_ANYWAY := &"file"
## Answer of the form when the hour is left empty.
const BLANK := &"blank"


func perform() -> StringName:
	var text := story.report
	var ruled_out: Array[String] = []
	while true:
		var answer := await ui.ask_report(text.hours, ruled_out)
		if answer == FREEZE_TIME:
			return FREEZE_TIME
		if answer == BLANK:
			break
		ruled_out.append(String(answer))
		await ui.say(text.why_not(String(answer)))
		if await ui.choose(text.ruled_out.text, text.ruled_out.options) == FILE_ANYWAY:
			return answer
	await ui.say(text.left_empty_at_once if ruled_out.is_empty()
			else text.left_empty_after_an_hour)
	return await ui.choose(text.decision.text, text.decision.options)
