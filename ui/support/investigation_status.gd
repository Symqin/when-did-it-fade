class_name InvestigationStatus
extends RefCounted
## The detective working at the moment, the number of photos and notes, and a tip.

var detective: StringName
var photos_taken: int
var photos_needed: int
var notes_taken: int
var notes_needed: int
var tip: String


func is_complete() -> bool:
	return photos_taken == photos_needed and notes_taken == notes_needed
