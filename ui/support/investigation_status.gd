class_name InvestigationStatus
extends RefCounted
## The detective working at the moment, the number of photos and notes, and a tip.

var detective: StringName
## Nobody else is there to switch to.
var is_alone := false
var photos_taken: int
var photos_needed: int
var notes_taken: int
var notes_needed: int
## Buttons to point at, when the player asked for a hint and the room has nothing left.
var hints_freeze := false
var hinted_detective: StringName
var tip: String


func is_complete() -> bool:
	return photos_taken == photos_needed and notes_taken == notes_needed
