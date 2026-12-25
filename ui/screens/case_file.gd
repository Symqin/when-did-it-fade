class_name CaseFile
extends OverlayScreen
## All photos and notes so far, and the hours that were found. The photos lie on one page and
## the notes on another; a photo that is pressed is seen large.

const SUMMARY := "Missing: not stated. Possible hours: %s."
const NO_HOURS := "none yet"
const TO_NOTES := "Notes"
const TO_PHOTOS := "Photos"
const CLOSE := "Close"
const BACK := "Back"

var _photos: Array[Photo] = []
var _hours: Array[String] = []
var _notes: Array[CaseNote] = []

@onready var _summary: Label = %Summary
@onready var _no_photos: Label = %NoPhotos
@onready var _photo_page: ScrollContainer = %Scroll
@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _note_page: ScrollContainer = %NotePage
@onready var _note_text: Label = %Notes
@onready var _large: PhotoGrid = %LargePhoto
@onready var _turn: Button = %Turn
@onready var _close: Button = %Close


func _ready() -> void:
	_close.pressed.connect(_step_back)
	_turn.pressed.connect(_turn_the_page)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_write()


## Escape puts a large photo back first.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_step_back()


func fill(photos: Array[Photo], hours: Array[String], notes: Array[CaseNote]) -> void:
	_photos = photos
	_hours = hours
	_notes = notes
	_grid.show_photos(photos, true)
	for card in _grid.cards():
		card.pressed.connect(_enlarge.bind(card))
	_photo_page.scroll_vertical = 0
	_note_page.scroll_vertical = 0
	_write()
	_show_page(_photo_page)


func first_focus() -> Control:
	return _close


func _write() -> void:
	_summary.text = tr(SUMMARY) % (", ".join(_hours) if not _hours.is_empty() else tr(NO_HOURS))
	var lines := PackedStringArray()
	var room := ""
	for note in _notes:
		if note.room_title != room:
			room = note.room_title
			lines.append(("" if lines.is_empty() else "\n") + room.to_upper())
		lines.append(note.words())
	_note_text.text = "\n".join(lines)


func _show_page(page: Control) -> void:
	for other: Control in [_photo_page, _note_page, _large]:
		other.visible = other == page
	_no_photos.visible = page == _photo_page and _photos.is_empty()
	_turn.visible = page != _large and not _notes.is_empty()
	_turn.text = TO_PHOTOS if page == _note_page else TO_NOTES
	_close.text = BACK if page == _large else CLOSE


func _turn_the_page() -> void:
	_show_page(_note_page if _photo_page.visible else _photo_page)


func _enlarge(card: PhotoCard) -> void:
	card.set_chosen(false)
	_large.show_photos([card.photo], false)
	_show_page(_large)


func _step_back() -> void:
	if _large.visible:
		_show_page(_photo_page)
		KeyboardFocus.give(_close)
	else:
		closed.emit()
