class_name StageView
extends Control
## The picture: a room, the people in it, and the things that can be pressed.
##
## Positions are in room units (640 x 400), whatever size the picture has on screen.
## This class places the picture, runs its time and passes orders on to its parts.
## CONTRACT: other folders use only what is declared here.

signal spot_pressed(spot_id: StringName)
## The player pressed an empty part of the room.
signal floor_pressed(x: float)
## A foot touched the ground; for the sound of steps.
signal footstep(actor_id: StringName)
## Empty for the title.
signal room_shown(room: StringName)

## Characters stay between these.
const MIN_X := 34.0
const MAX_X := 606.0

const PRESENT_ROOM := &"room_present"

## The part of the room that is seen; the drawn edge around it stays hidden.
const _VISIBLE_PART := Rect2(4, 4, 632, 395)
## Easing never quite arrives; when the rate is this close, it does.
const _CLOSE_ENOUGH := 0.004

## Everybody who can be questioned, by id.
@export var suspect_scenes: Dictionary[StringName, PackedScene] = {}
## How fast time slows down and picks up again; higher is faster.
@export_range(1.0, 20.0, 0.5) var time_easing := 7.0

var _time_scale := 1.0
## What time_scale has eased to; 0 while time is frozen.
var _time_rate := 1.0
var _is_frozen := false
var _suspect: SuspectFigure
## Null while the title is shown.
var _room: Room

@onready var _frame: Control = %Frame
@onready var _picture: Control = %Picture
@onready var _title: TextureRect = %Title
@onready var _room_place: Control = %RoomPlace
@onready var _people: Node2D = %People
@onready var _suspect_place: Node2D = %SuspectPlace
@onready var _cast: Cast = %Cast
@onready var _spots: SpotLayer = %SpotPlace
@onready var _look: StageLook = %LookPlayer
@onready var _flash_player: AnimationPlayer = %FlashPlayer


func _ready() -> void:
	_frame.resized.connect(_fit_picture)
	_fit_picture()
	_cast.stepped.connect(footstep.emit)
	_spots.pressed.connect(spot_pressed.emit)


func _process(delta: float) -> void:
	var wanted := 0.0 if _is_frozen else _time_scale
	var rate := lerpf(_time_rate, wanted, 1.0 - exp(-time_easing * delta))
	if absf(rate - wanted) < _CLOSE_ENOUGH:
		rate = wanted
	if rate != _time_rate:
		_time_rate = rate
		_pass_time_rate_on()


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var place := get_global_transform() * click.position
	var is_in_frame := Rect2(Vector2.ZERO, _frame.size).has_point(
			_frame.get_global_transform().affine_inverse() * place)
	if _is_frozen or not _room or not is_in_frame:
		return
	accept_event()
	floor_pressed.emit((_picture.get_global_transform().affine_inverse() * place).x)


## The painting behind the title menu; no characters.
func show_title() -> void:
	_leave_room()
	cast({})
	_title.show()
	room_shown.emit(&"")


## Shows a room and resets everything in it: spots, shadow, suspect, props, frozen time.
## Characters stay.
func show_room(room: StringName) -> void:
	_leave_room()
	_title.hide()
	_room = RoomPlan.SCENES[room].instantiate()
	_room_place.add_child(_room)
	_room.set_time_rate(_time_rate)
	_people.material = _room.light_on_people
	_suspect_place.position = _room.suspect_place.position
	_spots.receive(_room.hand_over_spots(_spots))
	room_shown.emit(room)


## The washed-out colours after the "Freeze time" ending.
func set_faded(is_faded: bool) -> void:
	_look.is_faded = is_faded


## Stops everything that moves and drains the colour; people turn into pale shapes.
func set_frozen(is_frozen: bool) -> void:
	_is_frozen = is_frozen
	if _room:
		_room.set_frozen(is_frozen)
	_look.is_frozen = is_frozen


## 1 is normal speed. Used by the animation viewer.
func set_time_scale(time_scale: float) -> void:
	_time_scale = time_scale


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

## Photographed ones are listed in done_ids and look finished. The places come from the
## scene of the room; a spot that is not in it cannot be shown.
func show_spots(spots: Array[Spot], done_ids: Array[StringName] = []) -> void:
	_spots.offer(spots, done_ids)


func clear_spots() -> void:
	_spots.withdraw()


## Marks spots for a moment: these, or all that are not done. Quietly: once, without a pulse.
func hint_spots(ids: Array[StringName] = [], is_quiet := false) -> void:
	_spots.hint(ids, is_quiet)


## The small shadow, seen only while time is frozen. Null hides it.
func show_shadow(shadow: ShadowSpot) -> void:
	if _room:
		_room.show_shadow(shadow != null)


# --- suspects ---

## The suspect enters; await it. The ids are in suspect_scenes.
func show_suspect(id: StringName) -> void:
	hide_suspect()
	_suspect = suspect_scenes[id].instantiate()
	_suspect_place.add_child(_suspect)
	_suspect.set_time_rate(_time_rate)
	_suspect.enter()
	await _suspect.entered


func hide_suspect() -> void:
	if _suspect:
		var leaving := _suspect
		_suspect = null
		leaving.leave()


func set_suspect_talking(is_talking: bool) -> void:
	if _suspect:
		_suspect.is_talking = is_talking


# --- the corridor and the last room; other rooms ignore these ---

## number: 1 for the corridor after the first chapter.
func show_corridor_progress(number: int) -> void:
	if _room is CorridorRoom:
		(_room as CorridorRoom).show_progress(number)


## The drawing with the crossed-out face, lying on the floor until somebody takes it.
func show_floor_drawing(is_shown := true) -> void:
	if _room is PresentRoom:
		(_room as PresentRoom).show_floor_drawing(is_shown)


## Draws the curtain aside; daylight grows over the room and the kite appears. Await it.
func open_curtain() -> void:
	if _room is PresentRoom:
		await (_room as PresentRoom).open_curtain()


## The red pencil rolls out from behind the curtain. Await it.
func roll_pencil_in() -> void:
	if _room is PresentRoom:
		await (_room as PresentRoom).roll_pencil_in()


func remove_pencil() -> void:
	if _room is PresentRoom:
		(_room as PresentRoom).remove_pencil()


## Pins the drawing, with the player's lines, to the board.
## Strokes are in the drawing's own units (300 x 210).
func pin_drawing(strokes: Array[PackedVector2Array]) -> void:
	if _room is PresentRoom:
		(_room as PresentRoom).pin_drawing(strokes)


# --- inside ---

func _leave_room() -> void:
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


## The container keeps the shape of the frame; the picture fills it.
func _fit_picture() -> void:
	_picture.scale = _frame.size / _VISIBLE_PART.size
	_picture.position = -_VISIBLE_PART.position * _picture.scale
