class_name DialogueLine
extends RefCounted
## One spoken line: who says it, with which face, and the words.

## Ids of everybody who can speak.
const PHOTOGRAPHER := &"photographer"
const ARCHIVIST := &"archivist"
## The two detectives turn out to be one person; this is that person.
const DETECTIVE := &"detective"
## Whoever is being questioned at the moment.
const SUSPECT := &"suspect"

var speaker: StringName
## excited, happy, soft, think, tired, cry, shock, or empty for suspects.
var mood: StringName
var text: String


func _init(p_speaker: StringName, p_mood: StringName, p_text: String) -> void:
	speaker = p_speaker
	mood = p_mood
	text = p_text


static func from_dict(data: Dictionary) -> DialogueLine:
	return DialogueLine.new(
			StringName(data["who"]), StringName(data.get("mood", "")), data["text"])


static func list_from(items: Array) -> Array[DialogueLine]:
	var lines: Array[DialogueLine] = []
	for item: Dictionary in items:
		lines.append(from_dict(item))
	return lines
