class_name ReportForm
extends OverlayScreen
## The report with one empty box: the hour. Hours that were ruled out are crossed out.

## One of the hours, BLANK or FREEZE.
signal answered(answer: StringName)

const BLANK := &"blank"
const FREEZE := &"freeze"
const FIELD := &"ReportField"
## For a name that stands above its value and not beside it.
const FIELD_ABOVE := &"ReportFieldAbove"

@export var stamp_scene: PackedScene
@export var crossed_hour_scene: PackedScene

@onready var _scroll: ScrollContainer = %Scroll
@onready var _fields: GridContainer = %Fields
@onready var _time_row: BoxContainer = %TimeRow
@onready var _time_field: Label = %TimeField
@onready var _hours: HFlowContainer = %Hours
@onready var _leave_empty: Button = %LeaveEmpty
@onready var _instruction: Label = %Instruction
@onready var _freeze: Button = %Freeze


func _ready() -> void:
	_leave_empty.pressed.connect(answered.emit.bind(BLANK))
	_freeze.pressed.connect(answered.emit.bind(FREEZE))


func apply_layout(layout: ScreenLayout) -> void:
	# A name and its value, or two pairs where few lines fit below each other.
	_fields.columns = 4 if layout.is_low else 2
	_time_row.vertical = layout.is_stacked
	_time_field.theme_type_variation = FIELD_ABOVE if layout.is_stacked else FIELD


func fill(hours: Array[String], ruled_out: Array[String]) -> void:
	for child in _hours.get_children():
		if child != _leave_empty:
			_hours.remove_child(child)
			child.queue_free()
	for hour in hours:
		_hours.add_child(_create_crossed(hour) if hour in ruled_out else _create_stamp(hour))
	_hours.move_child(_leave_empty, -1)
	_instruction.visible = ruled_out.is_empty()
	# The first focus is on an hour; where the paper is too long, it still begins at its title.
	_scroll.set_deferred(&"scroll_vertical", 0)


func first_focus() -> Control:
	for child in _hours.get_children():
		if child is Button:
			return child
	return null


func _create_stamp(hour: String) -> Button:
	var stamp := stamp_scene.instantiate()
	stamp.theme_type_variation = &"StampButton"
	stamp.text = hour
	stamp.pressed.connect(answered.emit.bind(StringName(hour)))
	return stamp


func _create_crossed(hour: String) -> Label:
	var label: Label = crossed_hour_scene.instantiate()
	label.text = hour
	return label
