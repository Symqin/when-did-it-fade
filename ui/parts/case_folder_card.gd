class_name CaseFolderCard
extends Button
## One of the places for a saved case: the last photo in it, the room, and when it was saved.

const TITLE := "Case %d"
const EMPTY := "Empty"
const DETAILS := "%s, saved %s"
const ONE_PHOTO := "1 photo"
const PHOTOS := "%d photos"

@onready var _row: BoxContainer = %Row
@onready var _photo_paper: Control = %PhotoPaper
@onready var _photo_view: PhotoView = %PhotoView
@onready var _title: Label = %Title
@onready var _room: Label = %Room
@onready var _details: Label = %Details


## Upright, with the photo above the words, unless the folders lie below each other.
func apply_layout(layout: ScreenLayout) -> void:
	_row.vertical = not layout.is_stacked
	_photo_paper.custom_minimum_size = layout.case_photo_size


## An empty folder cannot be opened.
func show_folder(folder: CaseFolder) -> void:
	disabled = folder.is_empty()
	_title.text = TITLE % folder.slot
	_room.text = EMPTY if folder.is_empty() else folder.chapter_title
	var count := ONE_PHOTO if folder.photos.size() == 1 else PHOTOS % folder.photos.size()
	_details.text = "" if folder.is_empty() else DETAILS % [count, folder.saved_on]
	accessibility_name = "%s, %s" % [_title.text, _room.text]
	_photo_paper.visible = false
	_details.visible = not folder.is_empty()
	for photo in folder.photos:
		# The shadows look alike; the last photo of a thing tells the cases apart.
		if photo.kind == Photo.Kind.SPOT:
			_photo_paper.visible = true
			_photo_view.photo = photo
