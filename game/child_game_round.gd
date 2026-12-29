class_name ChildGameRound
extends RefCounted
## One round of the child's game: which step comes next, and how it is played.

var _chapter: Chapter
var _stage: StageView
var _ui: GameUi
var _steps_done := 0
var _wrong_presses := 0


func _init(chapter: Chapter, stage: StageView, ui: GameUi) -> void:
	_chapter = chapter
	_stage = stage
	_ui = ui
	# Whoever has the photo has played already; others go on where they stopped.
	if GameState.has_photo(chapter.shadow.id):
		_steps_done = _step_count()
	while not is_over() and GameState.is_finished(_name_of(_steps_done)):
		_steps_done += 1


func is_over() -> bool:
	return _steps_done >= _step_count()


## Shows the room as she sees it, at the point the game has reached.
func show_child() -> void:
	_stage.show_shadow(_chapter.shadow, _steps_done)


## The next step, or the child herself once the game is over.
func next_spot() -> Spot:
	return _chapter.shadow.as_spot() if is_over() else _chapter.game.steps[_steps_done]


## What can be pressed: the next step, and in some rooms the later ones as well, which are wrong
## for now. Where she has already been, nobody looks again.
func spots() -> Array[Spot]:
	if is_over() or _chapter.game.wrong.is_empty():
		return [next_spot()]
	return _chapter.game.steps.slice(_steps_done)


func tip(tip_when_over: String) -> String:
	return tip_when_over if is_over() else _chapter.game.tip_after(_steps_done)


## Await it.
func press(spot_id: StringName) -> void:
	if spot_id == next_spot().id:
		await _play_next()
		return
	var replies := _chapter.game.wrong
	_stage.clear_spots()
	await _stage.act(StringName("miss_%d" % (_steps_done + 1)))
	await _ui.say([replies[_wrong_presses % replies.size()]] as Array[DialogueLine])
	_wrong_presses += 1


func _play_next() -> void:
	var step := _chapter.game.steps[_steps_done]
	_steps_done += 1
	_stage.clear_spots()
	await _stage.act(StringName("step_%d" % _steps_done))
	if not step.lines.is_empty():
		await _ui.say(step.lines)
	GameState.finish(_name_of(_steps_done - 1))


## Of a step among the finished ones.
func _name_of(index: int) -> StringName:
	return StringName("%s/%s" % [_chapter.id, _chapter.game.steps[index].id])


func _step_count() -> int:
	return _chapter.game.steps.size() if _chapter.game != null else 0
