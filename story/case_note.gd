class_name CaseNote
extends RefCounted
## What the Archivist wrote about one thing, for the case file.

const WORDS := "%s: %s"

var label: String
var text: String
## Name of the room for the player.
var room_title: String


static func of_spot(chapter: Chapter, spot: Spot) -> CaseNote:
	var note := CaseNote.new()
	note.label = spot.label
	note.text = spot.archivist_line
	note.room_title = chapter.short_title()
	return note


## In the language of this moment.
func words() -> String:
	return WORDS % [tr(label), tr(text)]
