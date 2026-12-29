class_name InvestigationText
extends RefCounted
## Tips and lines that are the same in every room.

## Index of the chapter from which on the tips say less.
const LATER := 3
## Index of the room where a small light is all that is left of her.
const LIT_ROOM := 6

var tip_first_room: String
var tip_photographer: String
var tip_archivist: String
## The Archivist takes the photos as well.
var tip_alone: String
var tip_after_a_look: String
## Early in the first room.
var tip_first_freeze: String
var tip_shadow_missing: String
var tip_shadow_missing_later: String
var tip_frozen: String
## In LIT_ROOM.
var tip_frozen_lit: String
## The Archivist cannot photograph the child.
var tip_frozen_needs_photographer: String
var tip_needs_photographer: String
## The photos are complete, the notes are not.
var tip_notes_missing: String
var tip_worth_noting: String
var tip_noted: String
## She wrote about something that no question needs, or about nothing at all.
var tip_noted_as_well: String
var tip_nothing_noted: String
var tip_complete: String
## Said when the Archivist is sent to the small shadow.
var archivist_leaves_shadow: Array[DialogueLine] = []


static func from_dict(data: Dictionary) -> InvestigationText:
	var investigation := InvestigationText.new()
	var tips: Dictionary = data["tips"]
	investigation.tip_first_room = tips["first_room"]
	investigation.tip_photographer = tips["photographer"]
	investigation.tip_archivist = tips["archivist"]
	investigation.tip_alone = tips["alone"]
	investigation.tip_after_a_look = tips["after_a_look"]
	investigation.tip_first_freeze = tips["first_freeze"]
	investigation.tip_shadow_missing = tips["shadow_missing"]
	investigation.tip_shadow_missing_later = tips["shadow_missing_later"]
	investigation.tip_frozen = tips["frozen"]
	investigation.tip_frozen_lit = tips["frozen_lit"]
	investigation.tip_frozen_needs_photographer = tips["frozen_needs_photographer"]
	investigation.tip_needs_photographer = tips["needs_photographer"]
	investigation.tip_notes_missing = tips["notes_missing"]
	investigation.tip_worth_noting = tips["worth_noting"]
	investigation.tip_noted = tips["noted"]
	investigation.tip_noted_as_well = tips["noted_as_well"]
	investigation.tip_nothing_noted = tips["nothing_noted"]
	investigation.tip_complete = tips["complete"]
	investigation.archivist_leaves_shadow = DialogueLine.list_from(data["archivist_leaves_shadow"])
	return investigation


func tip_while_frozen(chapter_index: int) -> String:
	return tip_frozen_lit if chapter_index == LIT_ROOM else tip_frozen


func tip_without_shadow(chapter_index: int) -> String:
	return tip_shadow_missing if chapter_index < LATER else tip_shadow_missing_later
