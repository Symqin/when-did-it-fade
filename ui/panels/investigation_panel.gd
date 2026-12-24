class_name InvestigationPanel
extends BoxContainer
## While the room is explored: who works, a tip, how many photos there are, and a hint.
##
## A row has propagate_maximum_size off: each part would otherwise get the width of the whole row.

signal detective_selected(id: StringName)
signal hint_requested

const COUNT_TEXT := "Photos: %d of %d"

@onready var _detectives: BoxContainer = %Detectives
@onready var _tip: Label = %Tip
@onready var _count: Label = %Count
@onready var _hint: Button = %Hint


func _ready() -> void:
	_hint.pressed.connect(hint_requested.emit)
	for button: DetectiveButton in _detectives.get_children():
		button.pressed.connect(detective_selected.emit.bind(button.detective))


## Wide: everything in one row. Otherwise the tip fills the paper above the buttons.
func apply_layout(layout: ScreenLayout) -> void:
	vertical = layout.is_stacked or layout.is_sideways
	move_child(_tip, 0 if vertical else 1)
	_tip.size_flags_vertical = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_SHRINK_CENTER
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_FILL
	_detectives.vertical = layout.is_sideways
	for button: DetectiveButton in _detectives.get_children():
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if vertical else Control.SIZE_FILL


func show_status(status: GameUi.InvestigationStatus) -> void:
	for button: DetectiveButton in _detectives.get_children():
		button.set_working(button.detective == status.detective)
	_count.text = COUNT_TEXT % [status.photos_taken, status.photos_needed]
	_tip.text = status.tip


func take_focus() -> void:
	for button: DetectiveButton in _detectives.get_children():
		if button.button_pressed:
			KeyboardFocus.give(button)
