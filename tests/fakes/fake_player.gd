class_name FakePlayer
extends RefCounted
## Investigates a room with the fake picture and the fake interface.

var _stage: FakeStage
var _ui: FakeUi


func _init(stage: FakeStage, ui: FakeUi) -> void:
	_stage = stage
	_ui = ui


## Looks at everything with both detectives, and leaves the child for the end.
func explore(chapter: Chapter) -> void:
	await _ui.next_frame()
	_ui.detective_selected.emit(Actor.ARCHIVIST)
	_ui.hint_requested.emit()
	for spot in chapter.spots:
		await _press(spot)
	if chapter.alone_until == &"":
		await _explore_with_photographer(chapter)
	_ui.hint_requested.emit()
	_ui.freeze_toggled.emit(true)
	await _play_child_game(chapter)
	await _press(chapter.shadow.as_spot())
	_ui.investigation_finished.emit()


## The Archivist finds the child first, but she has no camera.
func _explore_with_photographer(chapter: Chapter) -> void:
	_ui.freeze_toggled.emit(true)
	await _play_child_game(chapter)
	await _press(chapter.shadow.as_spot())
	_ui.freeze_toggled.emit(false)
	_ui.detective_selected.emit(Actor.PHOTOGRAPHER)
	_stage.floor_pressed.emit(500.0)
	Robot.press_action(&"ui_left")
	for spot in chapter.spots:
		await _press(spot)


## Not twice: somebody who has played it already goes straight to the child.
func _play_child_game(chapter: Chapter) -> void:
	if chapter.game == null or _stage.shown_spots[0].id == chapter.shadow.id:
		return
	# In some rooms every place can be pressed, and the wrong ones have answers.
	for wrong in chapter.game.wrong:
		await _press(chapter.game.steps.back())
	for step in chapter.game.steps:
		await _press(step)


func _press(spot: Spot) -> void:
	if not _stage.shown_spots.any(func(shown: Spot) -> bool: return shown.id == spot.id):
		_ui.problems.append("'%s' cannot be pressed" % spot.id)
	_stage.spot_pressed.emit(spot.id)
	await _ui.investigation_shown
	await _ui.next_frame()
