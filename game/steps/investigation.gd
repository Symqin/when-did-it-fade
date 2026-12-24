class_name Investigation
extends StoryStep
## The player walks around, photographs and examines until all photos of the room are taken.

signal _all_photos_taken

## Distance between a detective and the edge of the thing they look at, in room units.
@export_range(0.0, 200.0, 1.0) var looking_distance := 46.0
## How far one press of an arrow key walks, in room units.
@export_range(0.0, 300.0, 1.0) var arrow_key_distance := 90.0
## The Archivist looks this long before speaking.
@export_range(0.0, 5.0, 0.01, "suffix:s") var look_seconds := 0.26

## Which chapter to play. Set it before the step runs.
var chapter_index := 0

var _chapter: Chapter
var _detective := Actor.PHOTOGRAPHER
var _is_frozen := false
## True while a detective walks up to something, takes a photo or talks.
var _is_busy := false

## Where the shadow of the last room falls: the detectives stand in it while time is frozen.
@onready var _places_in_last_shadow: StandingPlaces = %PlacesInLastShadow


func perform() -> StringName:
	_chapter = story.chapters[chapter_index]
	stage.spot_pressed.connect(_on_spot_pressed)
	stage.floor_pressed.connect(_on_floor_pressed)
	ui.freeze_toggled.connect(_on_freeze_toggled)
	ui.detective_selected.connect(_on_detective_selected)
	ui.hint_requested.connect(_on_hint_requested)
	_show_things_to_press()
	var is_first_room := chapter_index == 0
	_show_status(story.investigation.tip_first_room if is_first_room
			else story.investigation.tip_photographer)
	await _all_photos_taken
	stage.clear_spots()
	return DONE


## The arrow keys walk, whichever button has the focus.
func _input(event: InputEvent) -> void:
	var direction := 0
	if event.is_action_pressed(&"ui_left", true):
		direction = -1
	elif event.is_action_pressed(&"ui_right", true):
		direction = 1
	if direction == 0 or not _can_walk() or case_file.is_open:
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
	if spot_id == _chapter.shadow.id:
		await _visit_shadow()
	else:
		await _visit(_chapter.find_spot(spot_id))
	GameState.save_progress()
	if _count_photos() == _chapter.photo_ids().size():
		_all_photos_taken.emit()
		return
	_show_things_to_press()
	_show_status(story.investigation.tip_shadow_missing if _is_only_shadow_missing()
			else story.investigation.tip_after_a_look)
	_is_busy = false


func _on_freeze_toggled(is_frozen: bool) -> void:
	if _is_busy:
		ui.set_freeze_pressed(_is_frozen)
		return
	_set_frozen(is_frozen)
	_show_status(story.investigation.tip_frozen if is_frozen else "")


func _on_detective_selected(id: StringName) -> void:
	if _is_busy:
		return
	_detective = id
	_show_status(story.investigation.tip_archivist if id == Actor.ARCHIVIST
			else story.investigation.tip_photographer)


func _on_hint_requested() -> void:
	if _is_busy:
		return
	if _is_only_shadow_missing() and not _is_frozen:
		_show_status(story.investigation.tip_shadow_missing)
		return
	stage.hint_spots()
	if _detective == Actor.ARCHIVIST:
		_show_status(story.investigation.tip_needs_photographer)


## Walks up to a thing and photographs or examines it.
func _visit(spot: Spot) -> void:
	var middle := spot.area.get_center().x
	var side := -1 if middle > Photo.ROOM_SIZE.x / 2.0 else 1
	await detectives.lead(_detective, middle + side * (spot.area.size.x / 2.0 + looking_distance))
	detectives.face(_detective, -side)
	if _detective == Actor.PHOTOGRAPHER:
		await detectives.take_photo()
		GameState.add_photo(spot.id)
		await _say(_photographer_mood(spot.photographer_line), spot.photographer_line)
	else:
		stage.actor(Actor.ARCHIVIST).pose = Actor.Pose.THINK
		await wait(look_seconds)
		await _say(&"think", spot.archivist_line)


func _visit_shadow() -> void:
	if _detective == Actor.ARCHIVIST:
		await ui.say(story.investigation.archivist_leaves_shadow)
		return
	var is_first_time := not GameState.has_photo(_chapter.shadow.id)
	await detectives.take_photo(true)
	GameState.add_photo(_chapter.shadow.id)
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
		stage.show_spots(_chapter.spots, GameState.photos)


func _show_status(tip: String) -> void:
	detectives.rest()
	var status := GameUi.InvestigationStatus.new()
	status.detective = _detective
	status.photos_taken = _count_photos()
	status.photos_needed = _chapter.photo_ids().size()
	status.tip = tip
	ui.show_investigation(status)


func _say(mood: StringName, text: String) -> void:
	await ui.say([DialogueLine.new(_detective, mood, text)] as Array[DialogueLine])


## The excitement wears off where the words hesitate, and in the last room.
func _photographer_mood(text: String) -> StringName:
	return &"happy" if "..." in text or _chapter == story.last_chapter() else &"excited"


func _can_walk() -> bool:
	return not _is_busy and not _is_frozen


func _count_photos() -> int:
	return _chapter.photo_ids().filter(GameState.has_photo).size()


func _is_only_shadow_missing() -> bool:
	return (not GameState.has_photo(_chapter.shadow.id)
			and _count_photos() == _chapter.spots.size())
