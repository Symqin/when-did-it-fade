extends Control
## Plays everything the stage can do. Run the scene, resize the window, press things.
##
## Keys 1 to 7 choose a room, 0 the title, 8 the next suspect, 9 the next corridor. F freezes
## time, C fades the colours, H gives a hint, L plays the last scene. A click on the floor makes them walk.

const PHOTO_VIEW: PackedScene = preload("res://stage/photo_view.tscn")
const SUSPECTS: Array[StringName] = [
	&"careful", &"mirror", &"applause", &"later", &"clockman", &"trophy"]

var chapter: Chapter
var is_frozen := false
var suspect_index := -1
var corridor_number := 0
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
	if key >= KEY_1 and key <= KEY_7:
		enter_room(key - KEY_1)
	match key:
		KEY_0:
			stage.show_title()
		KEY_8:
			suspect_index = (suspect_index + 1) % SUSPECTS.size()
			stage.show_suspect(SUSPECTS[suspect_index])
			stage.set_suspect_talking(true)
		KEY_9:
			corridor_number = corridor_number % 6 + 1
			stage.show_room(&"room_corridor")
			stage.show_corridor_progress(corridor_number)
		KEY_F:
			toggle_frozen()
		KEY_C:
			is_faded = not is_faded
			stage.set_faded(is_faded)
		KEY_H:
			stage.glimpse_spots()
		KEY_L:
			play_last_scene()


func enter_room(index: int) -> void:
	var file := StoryLibrary.FOLDER + StoryLibrary.CHAPTER_FILES[index]
	chapter = Chapter.from_dict(JSON.parse_string(FileAccess.get_file_as_string(file)))
	is_frozen = false
	stage.show_room(chapter.room)
	stage.cast({Actor.PHOTOGRAPHER: 340.0, Actor.ARCHIVIST: 246.0})
	stage.show_spots(chapter.spots, [chapter.spots[0].id])
	_show_photos()


func toggle_frozen() -> void:
	is_frozen = not is_frozen
	stage.set_frozen(is_frozen)
	stage.show_shadow(chapter.shadow if is_frozen else null, 9)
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
	await stage.act(&"open_curtain")
	woman.pose = Actor.Pose.NONE
	await stage.act(&"roll_pencil_in")
	await woman.walk_to(396.0)
	if not stage.actor(Actor.WOMAN):
		return # Another room was chosen meanwhile.
	stage.act(&"take_pencil")
	var smile := PackedVector2Array([Vector2(140, 90), Vector2(150, 97), Vector2(162, 88)])
	stage.pin_drawing([smile])
	await woman.walk_to(356.0)
	woman.facing = -1


func _show_photos() -> void:
	for old in photos.get_children():
		old.queue_free()
	var taken: Array[Photo] = [Photo.of_shadow(chapter), StoryLibrary.load_all().find_photo(&"us")]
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
