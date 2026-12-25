class_name CaseFile
extends OverlayScreen
## All photos and notes so far, and the hours that were found.

const SUMMARY := "Missing: not stated. Possible hours: %s."
const NOTES := "The Archivist's notes\n%s"
const NO_HOURS := "none yet"

@onready var _summary: Label = %Summary
@onready var _no_photos: Label = %NoPhotos
@onready var _scroll: ScrollContainer = %Scroll
@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _notes: Label = %Notes
@onready var _close: Button = %Close


func _ready() -> void:
	_close.pressed.connect(closed.emit)


func fill(photos: Array[Photo], hours: Array[String], notes: Array[String]) -> void:
	_summary.text = tr(SUMMARY) % (", ".join(hours) if not hours.is_empty() else tr(NO_HOURS))
	_no_photos.visible = photos.is_empty()
	_grid.show_photos(photos, false)
	_notes.visible = not notes.is_empty()
	_notes.text = tr(NOTES) % "\n".join(notes)
	_scroll.scroll_vertical = 0


func first_focus() -> Control:
	return _close
