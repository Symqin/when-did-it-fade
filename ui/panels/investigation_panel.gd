class_name InvestigationPanel
extends BoxContainer
## While the room is explored: who works and how far each of them is, a tip, and a hint.
##
## A row has propagate_maximum_size off: each part would otherwise get the width of the whole row.

signal detective_selected(id: StringName)
signal hint_requested
## Photos and notes are complete, and the player has seen enough.
signal finish_requested

const PHOTOS := "%d of %d photos"
const NOTES := "%d of %d notes"

@onready var _detectives: BoxContainer = %Detectives
@onready var _photographer: DetectiveButton = %Photographer
@onready var _archivist: DetectiveButton = %Archivist
@onready var _tip: Label = %Tip
@onready var _hint: Button = %Hint
@onready var _finish: Button = %Finish


func _ready() -> void:
	_hint.pressed.connect(hint_requested.emit)
	_finish.pressed.connect(finish_requested.emit)
	for button: DetectiveButton in _detectives.get_children():
		button.pressed.connect(detective_selected.emit.bind(button.detective))


## Wide: everything in one row. Otherwise the tip fills the paper above the buttons.
func apply_layout(layout: ScreenLayout) -> void:
	vertical = layout.is_stacked or layout.is_sideways
	move_child(_tip, 0 if vertical else 1)
	_tip.size_flags_vertical = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_SHRINK_CENTER
	for button: Button in [_hint, _finish]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_FILL
	_detectives.vertical = layout.is_sideways
	for button: DetectiveButton in _detectives.get_children():
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_FILL


func show_status(status: InvestigationStatus) -> void:
	for button: DetectiveButton in _detectives.get_children():
		button.set_working(button.detective == status.detective)
		button.visible = button.detective == status.detective or not status.is_alone
		if button.detective == status.hinted_detective:
			Motion.beckon(button)
	_photographer.show_task(status.photos_taken, status.photos_needed,
			PHOTOS % [status.photos_taken, status.photos_needed])
	_archivist.count_like(_photographer if status.is_alone else _archivist)
	if status.is_alone:
		# She has the camera, and there are more photos to take than notes to write.
		_archivist.show_task(status.photos_taken, status.photos_needed,
				PHOTOS % [status.photos_taken, status.photos_needed])
	else:
		_archivist.show_task(status.notes_taken, status.notes_needed,
				NOTES % [status.notes_taken, status.notes_needed])
	_tip.text = status.tip
	_finish.visible = status.is_complete()
	_hint.visible = not status.is_complete()


## Where the photos are counted: at the Archivist while she is alone with the camera.
func photo_counter() -> Control:
	return _photographer if _photographer.visible else _archivist


func take_focus() -> void:
	for button: DetectiveButton in _detectives.get_children():
		if button.button_pressed:
			KeyboardFocus.give(button)
