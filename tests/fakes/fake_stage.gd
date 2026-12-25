class_name FakeStage
extends StageView
## A picture that only remembers what it should show. It is never part of the scene tree.
##
## The names of the variables say "shown" to stay clear of those in StageView.

var shown_room: StringName
var shown_spots: Array[Spot] = []
var shown_shadow: ShadowSpot
var shown_frozen := false
var shown_faded := false
var shown_suspect: StringName
var events: Array[String] = []

var _fake_actors: Dictionary[StringName, Actor] = {}


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_free_actors()


func show_title() -> void:
	shown_room = &"title"
	events.append("title")


func show_room(p_room: StringName) -> void:
	shown_room = p_room
	shown_spots.clear()
	shown_shadow = null
	shown_suspect = &""
	shown_frozen = false
	events.append(String(p_room))


func set_faded(p_is_faded: bool) -> void:
	shown_faded = p_is_faded


func set_frozen(p_is_frozen: bool) -> void:
	shown_frozen = p_is_frozen


func flash() -> void:
	events.append("flash")


func cast(places: Dictionary[StringName, float]) -> void:
	_free_actors()
	for id in places:
		_fake_actors[id] = FakeActor.new(id, places[id])


func actor(id: StringName) -> Actor:
	return _fake_actors.get(id)


func show_spots(p_spots: Array[Spot], _done_ids: Array[StringName] = []) -> void:
	shown_spots = p_spots.duplicate()


func clear_spots() -> void:
	shown_spots.clear()


func hint_spots(_ids: Array[StringName]) -> void:
	pass


func glimpse_spots() -> void:
	events.append("hint")


func show_shadow(p_shadow: ShadowSpot) -> void:
	shown_shadow = p_shadow


func show_suspect(id: StringName) -> void:
	shown_suspect = id
	events.append(String(id))


func hide_suspect() -> void:
	shown_suspect = &""


func set_suspect_talking(_is_talking: bool) -> void:
	pass


func show_corridor_progress(number: int) -> void:
	events.append("corridor %d" % number)


func show_floor_drawing(is_shown := true) -> void:
	events.append("floor drawing" if is_shown else "drawing taken")


func show_camera_left() -> void:
	events.append("camera left")


func play_cutscene(id: StringName) -> void:
	events.append("cutscene %s" % id)


func open_curtain() -> void:
	events.append("curtain")


func roll_pencil_in() -> void:
	events.append("pencil")


func take(id: StringName) -> void:
	events.append("took %s" % id)


func pin_drawing(strokes: Array[PackedVector2Array]) -> void:
	events.append("pinned %d" % strokes.size())


func _free_actors() -> void:
	for id in _fake_actors:
		_fake_actors[id].free()
	_fake_actors.clear()
