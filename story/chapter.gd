class_name Chapter
extends RefCounted
## Everything that happens in one room.

var id: StringName
## "Chapter 1: Childhood room"
var title: String
## Name of the room; see RoomPlan.
var room: StringName
## Colour behind the picture while this chapter plays.
var wall_color: Color
## Face of the Photographer when she talks about a photo.
var photographer_mood: StringName
## Who looks around first. The player can change that at any time.
var first_detective: StringName
var intro: Array[DialogueLine]
## The greeting when the case is investigated again after "Freeze time". The first room has none.
var intro_again: Array[DialogueLine]
var spots: Array[Spot] = []
var shadow: ShadowSpot
## Null in the room where nobody plays.
var game: ChildGame
## The Archivist works alone until this suspect is cleared. Empty when both are there.
var alone_until: StringName
## Said when the Photographer comes back.
var return_lines: Array[DialogueLine] = []
## Said by the first suspect while the detectives still look around: the number of photos so
## far, and the lines. Most rooms have none.
var meanwhile: Dictionary[int, Array] = {}
## Said when all photos of the room are taken. May be empty.
var photos_done: Array[DialogueLine]
var board: Array[Question] = []
var suspects: Array[Suspect] = []
## Id of the spot that shows a clock, and its time. Empty when the room has none.
var clock_spot: StringName
var clock_time: String


static func from_dict(data: Dictionary) -> Chapter:
	var chapter := Chapter.new()
	chapter.id = StringName(data["id"])
	chapter.title = data["title"]
	chapter.room = StringName(data["room"])
	chapter.wall_color = Color(data["wall_color"])
	chapter.photographer_mood = StringName(data.get("photographer_mood", "excited"))
	chapter.first_detective = StringName(
			data.get("first_detective", DialogueLine.PHOTOGRAPHER))
	chapter.intro = DialogueLine.list_from(data["intro"])
	chapter.intro_again = DialogueLine.list_from(data.get("intro_again", []))
	var plan := RoomPlan.of(chapter.room)
	for item: Dictionary in data["spots"]:
		chapter.spots.append(Spot.from_dict(item, plan))
	chapter.shadow = ShadowSpot.from_dict(data["shadow"], plan)
	if data.has("game"):
		chapter.game = ChildGame.from_dict(data["game"], plan)
	chapter.alone_until = StringName(data.get("alone_until", ""))
	chapter.return_lines = DialogueLine.list_from(data.get("return_lines", []))
	for item: Dictionary in data.get("meanwhile", []):
		chapter.meanwhile[int(item["after_photos"])] = DialogueLine.list_from(item["lines"])
	chapter.photos_done = DialogueLine.list_from(data["photos_done"])
	for item: Dictionary in data["board"]:
		chapter.board.append(Question.from_dict(item))
	for item: Dictionary in data["suspects"]:
		chapter.suspects.append(Suspect.from_dict(item))
	var clock: Dictionary = data.get("clock", {})
	chapter.clock_spot = StringName(clock.get("spot", ""))
	chapter.clock_time = clock.get("time", "")
	return chapter


## "Childhood room"
func short_title() -> String:
	return title.get_slice(": ", 1)


## "Chapter 1"
func number_title() -> String:
	return title.get_slice(": ", 0)


## The questions that are asked after this suspect; &"" for those before all suspects.
func questions_after(suspect_id: StringName) -> Array[Question]:
	return board.filter(
			func(question: Question) -> bool: return question.after_suspect == suspect_id)


## Empty when nobody interrupts at this number of photos.
func meanwhile_after(photo_count: int) -> Array[DialogueLine]:
	var lines: Array[DialogueLine] = []
	lines.assign(meanwhile.get(photo_count, []))
	return lines


## Ids of all photos this chapter asks for, the shadow included.
## is_again: only those that are asked for again after "Freeze time".
func photo_ids(is_again := false) -> Array[StringName]:
	var ids: Array[StringName] = []
	for spot in spots:
		if not is_again or spot.id == clock_spot:
			ids.append(spot.id)
	ids.append(shadow.id)
	return ids


## Ids of the spots whose notes the questions ask for. The Archivist has to look at these.
## A question may also show a note from an earlier room; she has that one already.
## is_again: only those that are asked again after "Freeze time".
func note_ids(is_again := false) -> Array[StringName]:
	var ids: Array[StringName] = []
	for asked in choice_questions():
		if is_again and not asked.is_asked_again():
			continue
		for id in asked.note_ids():
			if id not in ids and find_spot(id) != null:
				ids.append(id)
	return ids


## The face of the Photographer. Her excitement wears off where the words hesitate.
func mood_of(line: String) -> StringName:
	return (&"happy" if "..." in line and photographer_mood == &"excited"
			else photographer_mood)


func find_spot(spot_id: StringName) -> Spot:
	for spot in spots:
		if spot.id == spot_id:
			return spot
	return null


func choice_questions() -> Array[ChoiceQuestion]:
	var asked: Array[ChoiceQuestion] = []
	for question in board:
		if question is ChoiceQuestion:
			asked.append(question)
	for suspect in suspects:
		if suspect.question is ChoiceQuestion:
			asked.append(suspect.question)
	return asked
