extends Control
## Plays everything the stage can do. Run the scene, resize the window, press things.
##
## Keys 1 to 4 choose a room, 5 the title, 6 to 8 a suspect. F freezes time, C fades the
## colours, H gives a hint, L plays the last scene. A click on the floor makes them walk.

const ROOM_FILES: Array[String] = [
	"chapter_1_childhood_room", "chapter_2_classroom", "chapter_3_office",
	"chapter_4_present_room"]
const PHOTO_VIEW: PackedScene = preload("res://stage/photo_view.tscn")
const SUSPECTS: Array[StringName] = [&"mirror", &"clockman", &"trophy"]

var chapter: Chapter
var is_frozen := false
var is_faded := false

@onready var stage: StageView = $StageView
@onready var photos: HBoxContainer = $Photos


func _ready() -> void:
	stage.floor_pressed.connect(_walk_to)
	stage.spot_pressed.connect(func(id: StringName) -> void: print("pressed ", id))
	enter_room(0)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key := (event as InputEventKey).keycode
	if key >= KEY_1 and key <= KEY_4:
		enter_room(key - KEY_1)
	elif key >= KEY_6 and key <= KEY_8:
		stage.show_suspect(SUSPECTS[key - KEY_6])
		stage.set_suspect_talking(true)
	match key:
		KEY_5:
			stage.show_title()
		KEY_F:
			toggle_frozen()
		KEY_C:
			is_faded = not is_faded
			stage.set_faded(is_faded)
		KEY_H:
			stage.hint_spots()
		KEY_L:
			play_last_scene()


func enter_room(index: int) -> void:
	var file := "res://story/data/%s.json" % ROOM_FILES[index]
	chapter = Chapter.from_dict(JSON.parse_string(FileAccess.get_file_as_string(file)))
	is_frozen = false
	stage.show_room(chapter.room)
	stage.cast({Actor.PHOTOGRAPHER: 340.0, Actor.ARCHIVIST: 246.0})
	stage.show_spots(chapter.spots, [chapter.spots[0].id])
	_show_photos()


func toggle_frozen() -> void:
	is_frozen = not is_frozen
	stage.set_frozen(is_frozen)
	stage.show_shadow(chapter.shadow if is_frozen else null)
	var shadow_spots: Array[Spot] = [chapter.shadow.as_spot()]
	stage.show_spots(shadow_spots if is_frozen else chapter.spots)


func play_last_scene() -> void:
	stage.show_room(StageView.PRESENT_ROOM)
	stage.show_floor_drawing()
	stage.cast({Actor.WOMAN: 120.0})
	var woman := stage.actor(Actor.WOMAN)
	await woman.walk_to(366.0)
	woman.pose = Actor.Pose.REACH
	await get_tree().create_timer(0.52).timeout
	await stage.open_curtain()
	woman.pose = Actor.Pose.NONE
	await stage.roll_pencil_in()
	await woman.walk_to(396.0)
	if not stage.actor(Actor.WOMAN):
		return # Another room was chosen meanwhile.
	stage.remove_pencil()
	var smile := PackedVector2Array([Vector2(140, 90), Vector2(150, 97), Vector2(162, 88)])
	stage.pin_drawing([smile])
	await woman.walk_to(356.0)
	woman.facing = -1


func _show_photos() -> void:
	for old in photos.get_children():
		old.queue_free()
	var taken: Array[Photo] = [Photo.of_shadow(chapter), Photo.of_the_last(chapter.room)]
	for spot in chapter.spots:
		taken.append(Photo.of_spot(chapter, spot))
	for photo in taken:
		var view: PhotoView = PHOTO_VIEW.instantiate()
		view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		view.photo = photo
		photos.add_child(view)


func _walk_to(x: float) -> void:
	var photographer := stage.actor(Actor.PHOTOGRAPHER)
	if photographer:
		photographer.walk_to(x)
