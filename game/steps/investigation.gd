class_name Investigation
extends StoryStep
## The player walks around: the Photographer takes photos, the Archivist writes notes. Once
## the room has given both, the player decides when it is enough.

## Distance between a detective and the edge of the thing they look at, in room units.
@export_range(0.0, 200.0, 1.0) var looking_distance := 46.0
## How far one press of an arrow key walks, in room units.
@export_range(0.0, 300.0, 1.0) var arrow_key_distance := 90.0
## The Archivist looks this long before speaking.
@export_range(0.0, 5.0, 0.01, "suffix:s") var look_seconds := 0.26

## Which chapter to play. Set it before the step runs.
var chapter_index := 0

var _chapter: Chapter
var _progress: RoomProgress
var _child_game: ChildGameRound
var _tips: InvestigationTips
var _remembered: RememberedPress
var _detective := Actor.PHOTOGRAPHER
## Chosen while the other one was still busy; takes over afterwards.
var _next_detective := Actor.PHOTOGRAPHER
var _is_frozen := false
## True while a detective walks up to something, takes a photo or talks.
var _is_busy := false


func perform() -> StringName:
	_chapter = story.chapters[chapter_index]
	_progress = RoomProgress.new(_chapter)
	_progress.is_alone = stage.actor(Actor.PHOTOGRAPHER) == null
	_child_game = ChildGameRound.new(_chapter, stage, ui)
	_tips = InvestigationTips.new(story.investigation, chapter_index, _progress, _child_game)
	_remembered = RememberedPress.new(ui)
	_detective = _chapter.first_detective
	_next_detective = _detective
	stage.spot_pressed.connect(_on_spot_pressed)
	stage.floor_pressed.connect(_on_floor_pressed)
	ui.freeze_toggled.connect(_on_freeze_toggled)
	ui.detective_selected.connect(_on_detective_selected)
	ui.hint_requested.connect(_on_hint_requested)
	ui.set_freeze_visible(true)
	_show_things_to_press()
	_show_status(_tips.first(_detective))
	stage.glimpse_spots()
	await _wait_until_finished()
	_set_frozen(false)
	stage.clear_spots()
	ui.set_freeze_visible(false)
	return DONE


## Not in the middle of a look: whoever talks may finish.
func _wait_until_finished() -> void:
	await ui.investigation_finished
	while _is_busy or not _progress.is_complete():
		_remembered.forget()
		await ui.investigation_finished
	_is_busy = true


## The arrow keys and the stick walk, whichever button has the focus.
func _input(event: InputEvent) -> void:
	var direction := 0
	if event.is_action_pressed(&"ui_left", true):
		direction = -1
	elif event.is_action_pressed(&"ui_right", true):
		direction = 1
	if direction == 0 or ui.is_screen_open():
		return
	if event is InputEventJoypadButton:
		_move_focus(direction)
		return
	if not _can_walk():
		return
	get_viewport().set_input_as_handled()
	detectives.lead_by(_detective, direction * arrow_key_distance)


## The cross of a gamepad goes from one thing to the next, in a circle. Going to the nearest one
## in that direction would leave some out, and a gamepad has no Tab.
func _move_focus(direction: int) -> void:
	if not _remembered.is_talking and KeyboardFocus.move(get_viewport(), direction):
		get_viewport().set_input_as_handled()


func _on_floor_pressed(x: float) -> void:
	if _can_walk():
		detectives.lead(_detective, x)


func _on_spot_pressed(spot_id: StringName) -> void:
	if _is_busy:
		_remembered.keep(spot_id)
		return
	_is_busy = true
	_remembered.begin(spot_id)
	_next_detective = _detective
	var photos_before := _progress.photo_count()
	var was_complete := _progress.is_complete()
	var spot := _chapter.find_spot(spot_id)
	if spot_id == _chapter.shadow.id:
		await _visit_shadow()
	elif _is_frozen:
		await _child_game.press(spot_id)
	else:
		await _visit(spot)
	await _be_interrupted(photos_before)
	_show_things_to_press()
	_show_status(_tips.after_a_look(_detective, _is_frozen, spot))
	_is_busy = false
	_go_on(_progress.is_complete() and not was_complete)


## To whatever was chosen meanwhile, unless this look was the last one that was needed.
func _go_on(has_just_completed: bool) -> void:
	var next_spot := _remembered.take()
	if _next_detective != _detective:
		_on_detective_selected(_next_detective)
	if next_spot != &"" and not has_just_completed:
		_on_spot_pressed(next_spot)


func _on_freeze_toggled(is_frozen: bool) -> void:
	_remembered.forget()
	if _is_busy:
		ui.set_freeze_pressed(_is_frozen)
		return
	_set_frozen(is_frozen)
	_show_status(_tips.hint(_detective, _is_frozen))
	# A finger cannot search for the places the way a mouse does.
	if is_frozen:
		stage.glimpse_spots()


func _on_detective_selected(id: StringName) -> void:
	_remembered.forget()
	if _is_busy:
		_next_detective = id
		return
	_detective = id
	_show_things_to_press()
	_show_status(_tips.for_a_change(_detective, _is_frozen))
	stage.glimpse_spots()


func _on_hint_requested() -> void:
	if _is_busy:
		return
	_show_status(_tips.hint(_detective, _is_frozen), true)
	if _is_frozen and _tips.is_for_the_other(_detective):
		return
	stage.hint_spots([_child_game.next_spot().id] as Array[StringName] if _is_frozen
			else _progress.missing_spots(_detective))


## Walks up to a thing and photographs or examines it.
func _visit(spot: Spot) -> void:
	var middle := spot.area.get_center().x
	detectives.keep_clear = _progress.unseen_areas(spot.id)
	var x := detectives.place_before(spot.area, looking_distance)
	await detectives.lead(_detective, x)
	detectives.face(_detective, 1 if middle > x else -1)
	if _detective == Actor.PHOTOGRAPHER or _progress.is_alone:
		_show_print_of(spot.id)
		await detectives.take_photo(false, _detective)
		GameState.take_photo(spot.id)
	if _detective == Actor.ARCHIVIST:
		stage.actor(Actor.ARCHIVIST).pose = Actor.Pose.THINK
		await wait(look_seconds)
		GameState.add_note(spot.id)
	await _talk_about(spot)


## With the flash. Only photos that count: one that was taken before does not go to the counter.
func _show_print_of(id: StringName) -> void:
	if not GameState.has_photo(id):
		detectives.flashed.connect(ui.show_print.bind(story.find_photo(id)), CONNECT_ONE_SHOT)


func _talk_about(spot: Spot) -> void:
	if not spot.lines.is_empty():
		await ui.say(spot.lines)
	elif _detective == Actor.PHOTOGRAPHER:
		await _say(_chapter.mood_of(spot.photographer_line), spot.photographer_line)
	else:
		await _say(&"think", spot.archivist_line)


func _visit_shadow() -> void:
	if _detective == Actor.ARCHIVIST and not _progress.is_alone:
		await ui.say(story.investigation.archivist_leaves_shadow)
		return
	var is_first_time := not GameState.has_photo(_chapter.shadow.id)
	_show_print_of(_chapter.shadow.id)
	await detectives.take_photo(true)
	GameState.take_photo(_chapter.shadow.id)
	if is_first_time:
		await ui.say(_chapter.shadow.lines)
	_set_frozen(false)


## Whoever cannot wait comments on the photos that have been taken so far.
func _be_interrupted(photos_before: int) -> void:
	var count := _progress.photo_count()
	if count == photos_before or GameState.is_faded:
		return
	var lines := _chapter.meanwhile_after(count)
	if not lines.is_empty():
		await ui.say(lines, _chapter.suspects[0])


func _set_frozen(is_frozen: bool) -> void:
	_remembered.forget()
	_is_frozen = is_frozen
	stage.set_frozen(is_frozen)
	ui.set_freeze_pressed(is_frozen)
	Sound.set_frozen(is_frozen)
	_show_things_to_press()


func _show_things_to_press() -> void:
	if _is_frozen:
		_child_game.show_child()
		stage.show_spots(_child_game.spots(), GameState.photos)
	else:
		stage.show_shadow(null)
		stage.show_spots(_chapter.spots, _progress.done_spots(_detective))


func _show_status(tip: String, is_hint := false) -> void:
	detectives.rest()
	var status := _progress.status_for(_detective, tip)
	status.hints_freeze = _tips.is_about_freeze(tip)
	if is_hint and not _is_frozen:
		_progress.point_at_buttons(status)
	elif is_hint and _tips.is_for_the_other(_detective):
		status.hinted_detective = Actor.PHOTOGRAPHER
	ui.show_investigation(status)


func _say(mood: StringName, text: String) -> void:
	await ui.say([DialogueLine.new(_detective, mood, text)] as Array[DialogueLine])


func _can_walk() -> bool:
	return not _is_busy and not _is_frozen
