class_name CorridorText
extends RefCounted
## What is said in the corridor between two rooms, and the two things the player can do there.

## Values of the choices. The last photo remembers them.
const ASK := &"ask"
const CHEER := &"cheer"
## In the corridor of the quarrel.
const SORRY := &"sorry"
const SILENCE := &"silence"
const ALL_VALUES: Array[StringName] = [ASK, CHEER, SORRY, SILENCE]

var lines: Array[DialogueLine] = []
var options: Array[MenuOption] = []

## Value of a choice to what is said then.
var _answers: Dictionary[StringName, Array] = {}


static func from_dict(data: Dictionary) -> CorridorText:
	var corridor := CorridorText.new()
	corridor.lines = DialogueLine.list_from(data["lines"])
	corridor.options = StoryMenu.options_from(data["choices"])
	for item: Dictionary in data["choices"]:
		corridor._answers[StringName(item["value"])] = DialogueLine.list_from(item["lines"])
	return corridor


func answer_to(choice: StringName) -> Array[DialogueLine]:
	return _answers[choice]
