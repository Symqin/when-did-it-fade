class_name LastPhotoText
extends RefCounted
## Words of the scene in which the Photographer takes a photo of the Archivist.

## Name of the room in which it happens; see RoomPlan.
var room: StringName
var before: Array[DialogueLine] = []
var take_photo: PromptedSpot
var developing: Array[DialogueLine] = []
## What is written below the photo in the case file.
var photo_label: String
var photo_title: String
var photo_button: String
var after: Array[DialogueLine] = []
## Said when the player mostly asked things in the corridors, or mostly cheered her up.
## Both are said when the case is investigated again after "Freeze time".
var before_again: Array[DialogueLine] = []
var after_again: Array[DialogueLine] = []
var after_asking: Array[DialogueLine] = []
var after_cheering: Array[DialogueLine] = []
## Said about the quarrel in the fifth corridor.
var after_sorry: Array[DialogueLine] = []
var after_silence: Array[DialogueLine] = []
var ending: Array[DialogueLine] = []


static func from_dict(data: Dictionary) -> LastPhotoText:
	var last_photo := LastPhotoText.new()
	last_photo.room = StringName(data["room"])
	last_photo.before = DialogueLine.list_from(data["before"])
	last_photo.take_photo = PromptedSpot.from_dict(
			data["take_photo"], RoomPlan.of(last_photo.room))
	last_photo.developing = DialogueLine.list_from(data["developing"])
	last_photo.photo_label = data["photo_label"]
	last_photo.photo_title = data["photo_title"]
	last_photo.photo_button = data["photo_button"]
	last_photo.after = DialogueLine.list_from(data["after"])
	last_photo.before_again = DialogueLine.list_from(data["before_again"])
	last_photo.after_again = DialogueLine.list_from(data["after_again"])
	last_photo.after_asking = DialogueLine.list_from(data["after_asking"])
	last_photo.after_cheering = DialogueLine.list_from(data["after_cheering"])
	last_photo.after_sorry = DialogueLine.list_from(data["after_sorry"])
	last_photo.after_silence = DialogueLine.list_from(data["after_silence"])
	last_photo.ending = DialogueLine.list_from(data["ending"])
	return last_photo
