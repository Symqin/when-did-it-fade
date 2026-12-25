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
var _detective := Actor.PHOTOGRAPHER
## Chosen while the other one was still busy; takes over afterwards.
var _next_detective := Actor.PHOTOGRAPHER
var _is_frozen := false
## True while a detective walks up to something, takes a photo or talks.
var _is_busy := false

## Where the shadow of the last room falls: the detectives stand in it while time is frozen.
@onready var _places_in_last_shadow: StandingPlaces = %PlacesInLastShadow


func perform() -> StringName:
	_chapter = story.chapters[chapter_index]
	_progress = RoomProgress.new(_chapter)
	_detective = _chapter.first_detective
	_next_detective = _detective
	stage.spot_pressed.connect(_on_spot_pressed)
	stage.floor_pressed.connect(_on_floor_pressed)
	ui.freeze_toggled.connect(_on_freeze_toggled)
	ui.detective_selected.connect(_on_detective_selected)
	ui.hint_requested.connect(_on_hint_requested)
	ui.set_freeze_visible(true)
	_show_things_to_press()
	_show_status(_first_tip())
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
		await ui.investigation_finished
	_is_busy = true


## The arrow keys walk, whichever button has the focus.
func _input(event: InputEvent) -> void:
	var direction := 0
	if event.is_action_pressed(&"ui_left", true):
		direction = -1
	elif event.is_action_pressed(&"ui_right", true):
		direction = 1
	if direction == 0 or not _can_walk() or ui.is_screen_open():
		return
	get_viewport().set_input_as_handled()
	detectives.lead_by(_detective, direction * arrow_key_distance)


func _on_floor_pressed(x: float) -> void:
	if _can_walk():
		detectives.lead(_detective, x)


func _on_spot_pressed(spot_id: StringName) -> void:
	if _is_busy:
		return
	_is_busy = true
	_next_detective = _detective
	var spot := _chapter.find_spot(spot_id)
	if spot_id == _chapter.shadow.id:
		await _visit_shadow()
	else:
		await _visit(spot)
	_show_things_to_press()
	_show_status(_tip_after_a_look(spot))
	_is_busy = false
	if _next_detective != _detective:
		_on_detective_selected(_next_detective)


func _on_freeze_toggled(is_frozen: bool) -> void:
	if _is_busy:
		ui.set_freeze_pressed(_is_frozen)
		return
	_set_frozen(is_frozen)
	_show_status(_hint_tip())


func _on_detective_selected(id: StringName) -> void:
	if _is_busy:
		_next_detective = id
		return
	_detective = id
	_show_things_to_press()
	_show_status(_tip_for_a_change())
	stage.glimpse_spots()


func _on_hint_requested() -> void:
	if _is_busy:
		return
	_show_status(_hint_tip(), true)
	stage.hint_spots([_chapter.shadow.id] as Array[StringName] if _is_frozen
			else _progress.missing_spots(_detective))


## Walks up to a thing and photographs or examines it.
func _visit(spot: Spot) -> void:
	var middle := spot.area.get_center().x
	var side := -1 if middle > Photo.ROOM_SIZE.x / 2.0 else 1
	await detectives.lead(_detective, middle + side * (spot.area.size.x / 2.0 + looking_distance))
	detectives.face(_detective, -side)
	if _detective == Actor.PHOTOGRAPHER:
		await detectives.take_photo()
		GameState.take_photo(spot.id)
	else:
		stage.actor(Actor.ARCHIVIST).pose = Actor.Pose.THINK
		await wait(look_seconds)
		GameState.add_note(spot.id)
	await _talk_about(spot)


func _talk_about(spot: Spot) -> void:
	if not spot.lines.is_empty():
		await ui.say(spot.lines)
	elif _detective == Actor.PHOTOGRAPHER:
		await _say(_photographer_mood(spot.photographer_line), spot.photographer_line)
	else:
		await _say(&"think", spot.archivist_line)


func _visit_shadow() -> void:
	if _detective == Actor.ARCHIVIST:
		await ui.say(story.investigation.archivist_leaves_shadow)
		return
	var is_first_time := not GameState.has_photo(_chapter.shadow.id)
	await detectives.take_photo(true)
	GameState.take_photo(_chapter.shadow.id)
	if is_first_time:
		await ui.say(_chapter.shadow.lines)
	_set_frozen(false)


func _set_frozen(is_frozen: bool) -> void:
	_is_frozen = is_frozen
	if is_frozen and _chapter == story.last_chapter():
		var places := _places_in_last_shadow.by_actor()
		for id in places:
			detectives.place(id, places[id])
	stage.set_frozen(is_frozen)
	ui.set_freeze_pressed(is_frozen)
	Sound.set_frozen(is_frozen)
	_show_things_to_press()


func _show_things_to_press() -> void:
	if _is_frozen:
		stage.show_shadow(_chapter.shadow)
		stage.show_spots([_chapter.shadow.as_spot()] as Array[Spot], GameState.photos)
	else:
		stage.show_shadow(null)
		stage.show_spots(_chapter.spots, _progress.done_spots(_detective))


func _show_status(tip: String, is_hint := false) -> void:
	detectives.rest()
	var status := _progress.status_for(_detective, tip)
	if is_hint and not _is_frozen:
		_progress.point_at_buttons(status)
	ui.show_investigation(status)


func _say(mood: StringName, text: String) -> void:
	await ui.say([DialogueLine.new(_detective, mood, text)] as Array[DialogueLine])


## The excitement wears off where the words hesitate.
func _photographer_mood(text: String) -> StringName:
	var mood := _chapter.photographer_mood
	return &"happy" if "..." in text and mood == &"excited" else mood


func _can_walk() -> bool:
	return not _is_busy and not _is_frozen


func _first_tip() -> String:
	if _progress.is_complete():
		return story.investigation.tip_complete
	return (story.investigation.tip_first_room if chapter_index == 0
			else _tip_for_a_change())


## spot: null after the small shadow.
func _tip_after_a_look(spot: Spot) -> String:
	if _progress.is_complete():
		return story.investigation.tip_complete
	if _detective == Actor.ARCHIVIST and spot != null and not spot.id in _chapter.note_ids():
		return (story.investigation.tip_nothing_noted if spot.archivist_line.is_empty()
				else story.investigation.tip_noted_as_well)
	if _progress.missing_photos().is_empty():
		return story.investigation.tip_notes_missing
	if _progress.is_only_shadow_missing() and _progress.missing_notes().is_empty():
		return story.investigation.tip_without_shadow(chapter_index)
	if _detective == Actor.PHOTOGRAPHER:
		return story.investigation.tip_after_a_look
	return (story.investigation.tip_needs_photographer if _progress.missing_notes().is_empty()
			else story.investigation.tip_noted)


func _tip_for_a_change() -> String:
	if _is_frozen or _progress.missing_spots(_detective).is_empty():
		return _hint_tip()
	return (story.investigation.tip_archivist if _detective == Actor.ARCHIVIST
			else story.investigation.tip_photographer)


## What the marked things are, or where to look when nothing is marked.
func _hint_tip() -> String:
	if _is_frozen:
		return story.investigation.tip_while_frozen(chapter_index)
	if _progress.is_complete():
		return story.investigation.tip_complete
	if _detective == Actor.ARCHIVIST and not _progress.missing_notes().is_empty():
		return story.investigation.tip_worth_noting
	if _progress.is_only_shadow_missing():
		return story.investigation.tip_without_shadow(chapter_index)
	if _progress.missing_photos().is_empty():
		return story.investigation.tip_notes_missing
	return (story.investigation.tip_photographer if _detective == Actor.PHOTOGRAPHER
			else story.investigation.tip_needs_photographer)
