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
## Said instead when the case is investigated again after "Freeze time". Mostly empty.
var lines_again: Array[DialogueLine] = []
## Id of the chapter whose corridor choice is remembered here. Empty: nothing is.
var echo_of: StringName
## After these lines the Photographer walks on, and the Archivist answers alone.
var is_left_alone := false
## Id of the chapter whose corridor choice comes back to her then. Empty: none does.
var echo_alone_of: StringName
var options: Array[MenuOption] = []

## Value of the earlier choice to what is said about it now.
var _echoes: Dictionary[StringName, Array] = {}
var _echoes_alone: Dictionary[StringName, Array] = {}
## Value of the choice in this corridor before "Freeze time" to what is said about it now.
var _echoes_again: Dictionary[StringName, Array] = {}
## Value of a choice to what is said then.
var _answers: Dictionary[StringName, Array] = {}


static func from_dict(data: Dictionary) -> CorridorText:
	var corridor := CorridorText.new()
	corridor.lines = DialogueLine.list_from(data["lines"])
	corridor.lines_again = DialogueLine.list_from(data.get("lines_again", []))
	var echo: Dictionary = data.get("echo", {})
	corridor.echo_of = StringName(echo.get("after", ""))
	corridor._echoes = _echoes_from(echo)
	corridor._echoes_again = _echoes_from(data.get("echo_again", {}))
	var echo_alone: Dictionary = data.get("echo_alone", {})
	corridor.echo_alone_of = StringName(echo_alone.get("after", ""))
	corridor._echoes_alone = _echoes_from(echo_alone)
	corridor.is_left_alone = data.get("is_left_alone", false)
	corridor.options = StoryMenu.options_from(data["choices"])
	for item: Dictionary in data["choices"]:
		corridor._answers[StringName(item["value"])] = DialogueLine.list_from(item["lines"])
	return corridor


static func _echoes_from(data: Dictionary) -> Dictionary[StringName, Array]:
	var echoes: Dictionary[StringName, Array] = {}
	for value: StringName in [ASK, CHEER]:
		if data.has(value):
			echoes[value] = DialogueLine.list_from(data[value])
	return echoes


## True when the player asked her more often than cheered her up. choices: one for each corridor.
static func has_mostly_asked(choices: Array[StringName]) -> bool:
	return choices.count(ASK) > choices.count(CHEER)


func answer_to(choice: StringName) -> Array[DialogueLine]:
	return _answers[choice]


func echo_to(earlier_choice: StringName) -> Array[DialogueLine]:
	return _find(_echoes, earlier_choice)


func echo_alone_to(earlier_choice: StringName) -> Array[DialogueLine]:
	return _find(_echoes_alone, earlier_choice)


func has_echo_again() -> bool:
	return not _echoes_again.is_empty()


func echo_again_to(previous_choice: StringName) -> Array[DialogueLine]:
	return _find(_echoes_again, previous_choice)


func _find(echoes: Dictionary[StringName, Array], choice: StringName) -> Array[DialogueLine]:
	var none: Array[DialogueLine] = []
	return echoes.get(choice, none)
