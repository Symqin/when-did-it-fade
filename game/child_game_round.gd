class_name ChildGameRound
extends RefCounted
## One round of the child's game: which step comes next, and how it is played.

var _chapter: Chapter
var _stage: StageView
var _ui: GameUi
var _steps_done := 0


func _init(chapter: Chapter, stage: StageView, ui: GameUi) -> void:
	_chapter = chapter
	_stage = stage
	_ui = ui
	# Whoever has the photo has played already.
	if GameState.has_photo(chapter.shadow.id):
		_steps_done = _step_count()


func is_over() -> bool:
	return _steps_done >= _step_count()


## Shows the room as she sees it, at the point the game has reached.
func show_child() -> void:
	_stage.show_shadow(_chapter.shadow, _steps_done)


## The next step, or the child herself once the game is over.
func next_spot() -> Spot:
	return _chapter.shadow.as_spot() if is_over() else _chapter.game.steps[_steps_done]


func tip(tip_when_over: String) -> String:
	return tip_when_over if is_over() else _chapter.game.tip


## Await it.
func play_next() -> void:
	var step := _chapter.game.steps[_steps_done]
	_steps_done += 1
	_stage.clear_spots()
	await _stage.act(StringName("step_%d" % _steps_done))
	if not step.lines.is_empty():
		await _ui.say(step.lines)


func _step_count() -> int:
	return _chapter.game.steps.size() if _chapter.game != null else 0
