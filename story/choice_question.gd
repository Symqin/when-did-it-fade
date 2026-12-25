class_name ChoiceQuestion
extends Question
## A question with a few answers in words, of which one is right. It may show photos to look at.

## One of the answers.
class Option:
	var text: String:
		get:
			return text if note_label.is_empty() else CaseNote.WORDS % [tr(note_label), tr(text)]
	## Name of the thing when the answer is a note about it, or empty.
	var note_label := ""
	## Id of a spot when the answer is what the Archivist wrote about it, or empty.
	var note_id: StringName
	var is_right: bool
	## What a detective says to a wrong one.
	var reply: DialogueLine


var options: Array[Option] = []
## Ids of the photos that are shown above the answers.
var photo_ids: Array[StringName] = []


## statements as in the story file of a suspect; the true ones have a reply.
static func about_statements(statements: Array) -> ChoiceQuestion:
	var asked := ChoiceQuestion.new()
	asked.question = "One of these is not true. Which one?"
	for statement: Dictionary in statements:
		asked._add_option(statement, statement.get("is_untrue", false))
	return asked


## Each wrong answer is gone at once, so there is little left to try.
func patience() -> int:
	return 0


## Ids of the spots whose notes are among the answers.
func note_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for option in options:
		if option.note_id != &"":
			ids.append(option.note_id)
	return ids


## Notes are written down once, with the thing they are about; here they are only looked up.
func fill_in_notes(spots: Array[Spot]) -> void:
	for option in options:
		for spot in spots:
			if spot.id == option.note_id and spot.archivist_line != "":
				option.text = spot.archivist_line
				option.note_label = spot.label


func right_option() -> Option:
	for option in options:
		if option.is_right:
			return option
	return null


func photos_from(story: StoryLibrary, _taken: Array[Photo]) -> Array[Photo]:
	return story.find_photos(photo_ids)


func find_problems(known_photo_ids: Array[StringName]) -> Array[String]:
	var problems: Array[String] = []
	var right_count := options.filter(
			func(option: Option) -> bool: return option.is_right).size()
	if right_count != 1:
		problems.append("a question has %d right answers instead of one" % right_count)
	for option in options:
		if option.text == "" or (not option.is_right and option.reply == null):
			problems.append("the answer '%s' has no text or no reply" % option.text)
	for id in photo_ids:
		if id not in known_photo_ids:
			problems.append("there is no photo '%s'" % id)
	return problems


func _read(data: Dictionary) -> void:
	photo_ids = _ids_from(data.get("photos", []))
	for item: Dictionary in data["options"]:
		_add_option(item, item.get("is_right", false))


func _add_option(item: Dictionary, is_right: bool) -> void:
	var option := Option.new()
	option.text = item.get("text", "")
	option.note_id = StringName(item.get("note", ""))
	option.is_right = is_right
	if item.has("reply"):
		option.reply = DialogueLine.from_dict(item["reply"])
	options.append(option)
