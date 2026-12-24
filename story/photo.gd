class_name Photo
extends RefCounted
## A taken photo, described well enough to be drawn at any size (see PhotoView).

enum Kind {
	SPOT, ## a crop of the room
	SHADOW, ## a grey crop of the room with the small shadow in it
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
## Only for Kind.SHADOW.
var shadow: ShadowSpot


static func of_spot(chapter: Chapter, spot: Spot) -> Photo:
	var photo := Photo.new()
	photo.id = spot.id
	photo.label = spot.label
	photo.kind = Kind.SPOT
	photo.room = chapter.room
	var width := maxf(spot.area.size.x * 1.25, spot.area.size.y * 1.25 * ASPECT)
	var size := Vector2(width, width / ASPECT)
	var corner := (spot.area.get_center() - size / 2.0).clamp(Vector2.ZERO, ROOM_SIZE - size)
	photo.region = Rect2(corner, size)
	return photo


static func of_shadow(chapter: Chapter) -> Photo:
	var photo := Photo.new()
	photo.id = chapter.shadow.id
	photo.label = chapter.shadow.label
	photo.kind = Kind.SHADOW
	photo.room = chapter.room
	photo.shadow = chapter.shadow
	var k := chapter.shadow.scale
	var width := 215.0 * k
	photo.region = Rect2(
			chapter.shadow.position - Vector2(36, 12) * k, Vector2(width, width / ASPECT))
	return photo


static func of_the_last(room_id: StringName) -> Photo:
	var photo := Photo.new()
	photo.id = &"us"
	photo.label = "Us"
	photo.kind = Kind.LAST
	photo.room = room_id
	photo.region = Rect2(250, 160, 150, 150 / ASPECT)
	return photo
