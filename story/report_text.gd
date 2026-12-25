class_name ReportText
extends RefCounted
## What is said while the report is filled in.

## "3:00" and so on, in the order of the form.
var hours: Array[String] = []
var left_empty_at_once: Array[DialogueLine] = []
var left_empty_after_an_hour: Array[DialogueLine] = []
var decision: StoryMenu
## Asked about every hour that does not fit.
var ruled_out: StoryMenu

## Hour to the lines that rule it out.
var _why_not: Dictionary[String, Array] = {}


static func from_dict(data: Dictionary) -> ReportText:
	var report := ReportText.new()
	for item: Dictionary in data["hours"]:
		var time: String = item["time"]
		report.hours.append(time)
		report._why_not[time] = DialogueLine.list_from(item["why_not"])
	report.left_empty_at_once = DialogueLine.list_from(data["left_empty_at_once"])
	report.left_empty_after_an_hour = DialogueLine.list_from(data["left_empty_after_an_hour"])
	report.decision = StoryMenu.from_dict(data["decision"])
	report.ruled_out = StoryMenu.from_dict(data["ruled_out"])
	return report


func why_not(hour: String) -> Array[DialogueLine]:
	return _why_not[hour]
