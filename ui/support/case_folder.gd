class_name CaseFolder
extends RefCounted
## One place for a saved case, as the player sees it.

var slot: int
## Empty when no case is saved there.
var chapter_title: String
var saved_on: String
var photos: Array[Photo] = []


func is_empty() -> bool:
	return chapter_title.is_empty()
