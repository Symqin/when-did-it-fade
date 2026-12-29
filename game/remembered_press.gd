class_name RememberedPress
extends RefCounted
## The last thing in the room that was pressed while the detectives were still busy. They go
## there next. A press that only wanted the talk to go on is not kept.

## So soon after a talk, a press still belongs to the paper that has just gone.
const STILL_THE_TALK_MSEC := 300

## True while somebody has something to say.
var is_talking := false

var _looking_at: StringName
var _spot_id: StringName
var _talk_ended_at := -STILL_THE_TALK_MSEC


func _init(ui: GameUi) -> void:
	ui.line_started.connect(_on_line_started)
	ui.dialogue_finished.connect(_on_dialogue_finished)


## What the detectives are busy with now. Pressing it again asks for nothing new.
func begin(spot_id: StringName) -> void:
	_looking_at = spot_id
	_spot_id = &""


func keep(spot_id: StringName) -> void:
	if is_talking or Time.get_ticks_msec() - _talk_ended_at < STILL_THE_TALK_MSEC:
		return
	_spot_id = &"" if spot_id == _looking_at else spot_id


func forget() -> void:
	_spot_id = &""


## Empty when there is nothing. It is given only once.
func take() -> StringName:
	var spot_id := _spot_id
	_spot_id = &""
	return spot_id


func _on_line_started(_line: DialogueLine) -> void:
	is_talking = true


func _on_dialogue_finished() -> void:
	is_talking = false
	_talk_ended_at = Time.get_ticks_msec()
