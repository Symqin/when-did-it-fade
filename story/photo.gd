class_name Photo
extends RefCounted
## A taken photo, described well enough to be drawn at any size (see PhotoView).

enum Kind {
	SPOT, ## a crop of the room
	SHADOW, ## what is seen only while time is frozen
	LAST, ## the photo of the Archivist, with only one person in it
}

const ASPECT := 1.15
const ROOM_SIZE := Vector2(640, 400)

var id: StringName
var label: String
var kind: Kind
var room: StringName
## Part of the room that is visible, in room units.
var region: Rect2
## Shown in place of that part of the room, when there is one.
var closeup: Texture2D:
	get:
		return load(closeup_path) if has_closeup() else null
var closeup_path: String
## Name of the room for the player.
var room_title: String


static func of_spot(chapter: Chapter, spot: Spot) -> Photo:
	var photo := Photo.new()
	photo.id = spot.id
	photo.label = spot.label
	photo.kind = Kind.SPOT
	photo.room = chapter.room
	photo.region = _region_around(spot.area)
	photo.closeup_path = spot.closeup_path
	photo.room_title = chapter.short_title()
	return photo


static func of_shadow(chapter: Chapter) -> Photo:
	var photo := Photo.new()
	photo.id = chapter.shadow.id
	photo.label = chapter.shadow.label
	photo.kind = Kind.SHADOW
	photo.room = chapter.room
	photo.room_title = chapter.short_title()
	photo.closeup_path = chapter.shadow.closeup_path
	photo.region = _region_around(chapter.shadow.area)
	return photo


static func of_the_last(text: LastPhotoText) -> Photo:
	var photo := Photo.new()
	photo.id = &"us"
	photo.label = text.photo_label
	photo.kind = Kind.LAST
	photo.room = text.room
	photo.region = Rect2(250, 160, 150, 150 / ASPECT)
	return photo


func has_closeup() -> bool:
	return not closeup_path.is_empty()


## A little more than the area itself, and all of it inside the room.
static func _region_around(area: Rect2) -> Rect2:
	var width := maxf(area.size.x * 1.25, area.size.y * 1.25 * ASPECT)
	var size := Vector2(width, width / ASPECT)
	return Rect2((area.get_center() - size / 2.0).clamp(Vector2.ZERO, ROOM_SIZE - size), size)
