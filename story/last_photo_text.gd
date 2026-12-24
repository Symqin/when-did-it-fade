class_name LastPhotoText
extends RefCounted
## Words of the scene in which the Photographer takes a photo of the Archivist.

## Name of the room in which it happens; see RoomPlan.
var room: StringName
var before: Array[DialogueLine] = []
var take_photo: PromptedSpot
var developing: Array[DialogueLine] = []
var photo_title: String
var photo_button: String
var after: Array[DialogueLine] = []


static func from_dict(data: Dictionary) -> LastPhotoText:
	var last_photo := LastPhotoText.new()
	last_photo.room = StringName(data["room"])
	last_photo.before = DialogueLine.list_from(data["before"])
	last_photo.take_photo = PromptedSpot.from_dict(
			data["take_photo"], RoomPlan.of(last_photo.room))
	last_photo.developing = DialogueLine.list_from(data["developing"])
	last_photo.photo_title = data["photo_title"]
	last_photo.photo_button = data["photo_button"]
	last_photo.after = DialogueLine.list_from(data["after"])
	return last_photo
