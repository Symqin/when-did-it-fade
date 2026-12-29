class_name StageView
extends Control
## The picture: a room, the people in it, and the things that can be pressed.
##
## Positions are in room units (640 x 400), whatever size the picture has on screen.
## CONTRACT: other folders use only what is declared here.

signal spot_pressed(spot_id: StringName)
## The player pressed an empty part of the room.
signal floor_pressed(x: float)
## A foot touched the ground; for the sound of steps.
signal footstep(actor_id: StringName)
signal room_shown(room: StringName) ## empty for the title

## Characters stay between these.
const MIN_X := WalkCourse.MIN_X
const MAX_X := WalkCourse.MAX_X
const PRESENT_ROOM := &"room_present"

const _SUSPECT := "res://stage/suspects/%s.tscn" ## With the id of who is questioned.
const _CLOSE_ENOUGH := 0.004 ## Easing never quite arrives; this close, it does.

## How fast time slows down and picks up again; higher is faster.
@export_range(1.0, 20.0, 0.5) var time_easing := 7.0

## 1 is normal speed. Used by the animation viewer.
var time_scale := 1.0

var _time_rate := 1.0 ## What time_scale has eased to; 0 while time is frozen.
var _is_frozen := false
var _suspect: SuspectFigure
## Null while the title is shown.
var _room: Room
## Loaded, but not shown yet. Without this it would be forgotten at once.
var _next_room: PackedScene

@onready var _frame: PictureLens = %Frame
@onready var _picture: Control = %Picture
@onready var _title: TextureRect = %Title
@onready var _room_place: Control = %RoomPlace
@onready var _people: Node2D = %People
@onready var _suspect_place: Node2D = %SuspectPlace
@onready var _cast: Cast = %Cast
@onready var _spots: SpotLayer = %SpotPlace
@onready var _cutscenes: CutscenePlace = %CutscenePlace
@onready var _look: StageLook = %LookPlayer
@onready var _flash_player: AnimationPlayer = %FlashPlayer


func _ready() -> void:
	_cast.stepped.connect(footstep.emit)
	_spots.pressed.connect(spot_pressed.emit)


func _process(delta: float) -> void:
	var wanted := 0.0 if _is_frozen else time_scale
	var rate := lerpf(_time_rate, wanted, 1.0 - exp(-time_easing * delta))
	rate = wanted if absf(rate - wanted) < _CLOSE_ENOUGH else rate
	if rate != _time_rate:
		_time_rate = rate
		_pass_time_rate_on()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var place := get_global_transform() * click.position
	if _room and not _is_frozen and _frame.get_global_rect().has_point(place):
		accept_event()
		floor_pressed.emit((_picture.get_global_transform().affine_inverse() * place).x)


## The painting behind the title menu; no characters.
func show_title() -> void:
	_leave_room()
	cast({})
	_title.show()
	room_shown.emit(&"")


## Await it before showing a room, while the picture is hidden: everything else keeps moving.
func load_room(room: StringName) -> void:
	var path := RoomPlan.SCENES[room]
	ResourceLoader.load_threaded_request(path)
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	_next_room = ResourceLoader.load_threaded_get(path)


## Shows a room and resets everything in it, also frozen time. Characters stay.
func show_room(room: StringName) -> void:
	_leave_room()
	_title.hide()
	_room = (load(RoomPlan.SCENES[room]) as PackedScene).instantiate()
	_next_room = null
	_room_place.add_child(_room)
	_room.set_time_rate(_time_rate)
	_people.material = _room.light_on_people
	_room.receive_people(_cast)
	_suspect_place.position = _room.suspect_place.position
	_spots.receive(_room.hand_over_spots(_spots))
	room_shown.emit(room)


## The washed-out colours after the "Freeze time" ending.
func set_faded(is_faded: bool) -> void:
	_look.is_faded = is_faded


## Stops everything that moves. The room glows as it did for the child; people turn pale.
func set_frozen(is_frozen: bool) -> void:
	_is_frozen = is_frozen
	_look.is_frozen = is_frozen


## Slowly closer to a place in the room; see PictureLens. Kept for the two moments that count.
func lean_in(point: Vector2, closeness: float) -> void:
	_frame.lean_in(point, closeness)


func lean_out() -> void:
	_frame.lean_out()


## White flash of the camera.
func flash() -> void:
	_flash_player.stop()
	_flash_player.play(&"flash")


# --- characters ---

## Makes exactly these characters present, standing at the given places.
func cast(places: Dictionary[StringName, float]) -> void:
	_cast.gather(places)


## Null when that character is not present.
func actor(id: StringName) -> Actor:
	return _cast.find(id)


# --- things to press ---

## Those in done_ids look finished. The places come from the scene of the room.
func show_spots(spots: Array[Spot], done_ids: Array[StringName] = []) -> void:
	_spots.offer(spots, done_ids)


func clear_spots() -> void:
	_spots.withdraw()
	_look.end_hint()


## Marks these spots for a moment, unless they are done.
func hint_spots(ids: Array[StringName]) -> void:
	_spots.hint(ids)
	_look.let_through()


## Shows once, quietly, what can be pressed.
func glimpse_spots() -> void:
	_spots.glimpse()
	_look.let_through()


## What the child saw, and she herself, after so many steps of her game. Null hides it.
func show_shadow(shadow: ShadowSpot, steps_done := 0) -> void:
	if _room:
		_room.show_shadow(shadow != null, steps_done)


# --- suspects ---

## The suspect enters; await it. The ids are the names in stage/suspects.
func show_suspect(id: StringName) -> void:
	hide_suspect()
	_suspect = (load(_SUSPECT % id) as PackedScene).instantiate()
	_suspect.stepped.connect(footstep.emit.bind(id))
	_suspect_place.add_child(_suspect)
	_suspect.set_time_rate(_time_rate)
	_suspect.enter()
	await _suspect.entered


func hide_suspect() -> void:
	if _suspect:
		var leaving := _suspect
		_suspect = null
		leaving.leave()
		await leaving.tree_exited # Await hide_suspect to see all of it.


func set_suspect_talking(is_talking: bool) -> void:
	if _suspect:
		_suspect.is_talking = is_talking


## Await it: a short scene without words in front of everything. The ids are in CutscenePlace.
func play_cutscene(id: StringName) -> void:
	await _cutscenes.play(id)


## Takes the last picture of a cutscene away that stays at the end; a new room does so by itself.
func leave_cutscene() -> void:
	_cutscenes.clear()


# --- the corridor and the last room; other rooms ignore these ---

## number: 1 for the corridor after the first chapter.
func show_corridor_progress(number: int) -> void:
	_room.show_progress(number)


## The crossed-out drawing on the floor; with it appears what the detectives left behind.
func show_floor_drawing(is_shown := true) -> void:
	_room.show_floor_drawing(is_shown)


## Await it: something that only this room can do, such as "open_curtain"; see Room.act.
func act(id: StringName) -> void:
	await _room.act(id)


## Pins the drawing to the board. Strokes are in its own units (300 x 210).
func pin_drawing(strokes: Array[PackedVector2Array]) -> void:
	_room.pin_drawing(strokes)


func _leave_room() -> void:
	_frame.reset()
	_cutscenes.clear()
	hide_suspect()
	set_frozen(false)
	_spots.clear()
	for old in _room_place.get_children() + _suspect_place.get_children():
		old.get_parent().remove_child(old)
		old.queue_free()
	_room = null


func _pass_time_rate_on() -> void:
	if _room:
		_room.set_time_rate(_time_rate)
	if _suspect:
		_suspect.set_time_rate(_time_rate)
	_cast.set_time_rate(_time_rate)
