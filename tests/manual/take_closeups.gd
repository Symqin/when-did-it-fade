extends Node
## Takes the photos of what is only seen for a while: the child, and the friends outside.
##
## Run it whenever one of them looks different, or the photo will no longer match the room:
##   godot --path . --position 4000,4000 res://tests/manual/take_closeups.tscn -- --shots=C:/folder
## Then save each PNG as WebP over the drawing of the same name in assets/art/props.

const SIZE := Vector2i(700, 609)
const SHOTS_ARGUMENT := "--shots="
const SETTLE_SECONDS := 2.0
## The light of her time would bleach the paper of a photo; this much of it stays.
const GLOW_IN_PHOTO := 0.4
## Frames that differ from the one in the room: closer for those who are small behind the
## window or as small as the numbers on the wall, and wider for the balloon over the girl on the
## bench. In room units.
const FRAMES: Dictionary[StringName, Rect2] = {
	&"far_friend": Rect2(459, 136, 110, 95.65),
	&"window2": Rect2(460, 135, 110, 95.65),
	&"win": Rect2(460, 137, 110, 95.65),
	&"shadow_waiting_room": Rect2(42, 172, 218.4, 190),
	&"marks4": Rect2(566, 199, 72, 62.64),
}
## Drawn large by hand, because the room shows them only as tiny pictures.
const DRAWN_BY_HAND: Array[StringName] = [&"photo_row", &"snapshot", &"shadow_present_room"]

## Seconds after which the friends outside can be seen well.
@export var friends_wait := 1.0

var _steps_done := 0

@onready var _viewport: SubViewport = $Viewport


func _ready() -> void:
	var folder := "user://closeups"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(SHOTS_ARGUMENT):
			folder = argument.trim_prefix(SHOTS_ARGUMENT)
	DirAccess.make_dir_recursive_absolute(folder)
	_viewport.size = SIZE
	for index in StoryLibrary.CHAPTER_FILES.size():
		var file := StoryLibrary.FOLDER + StoryLibrary.CHAPTER_FILES[index]
		var chapter := Chapter.from_dict(JSON.parse_string(FileAccess.get_file_as_string(file)))
		# The child has finished her game.
		_steps_done = chapter.game.steps.size() if chapter.game else 0
		await _take(Photo.of_shadow(chapter), true, folder)
		for spot in chapter.spots:
			if not spot.closeup_path.is_empty():
				await _take(Photo.of_spot(chapter, spot), false, folder)
	get_tree().quit()


func _take(photo: Photo, is_frozen: bool, folder: String) -> void:
	if photo.id in DRAWN_BY_HAND:
		return
	var region: Rect2 = FRAMES.get(photo.id, photo.region)
	var room: Room = (load(RoomPlan.SCENES[photo.room]) as PackedScene).instantiate()
	_viewport.add_child(room)
	(room.get_node("%Spots") as Control).hide()
	# In a still picture the floating dust looks like stains.
	(room.get_node("Dust") as CanvasItem).hide()
	room.scale = Vector2.ONE * SIZE.x / region.size.x
	room.position = -region.position * room.scale
	if is_frozen:
		room.set_time_rate(0.0)
		room.show_shadow(true, _steps_done)
		(room.child_view.get_node("Glow") as CanvasItem).self_modulate.a = GLOW_IN_PHOTO
	await get_tree().create_timer(SETTLE_SECONDS if is_frozen else friends_wait).timeout
	await RenderingServer.frame_post_draw
	var picture := _viewport.get_texture().get_image()
	picture.save_png(folder.path_join(photo.closeup_path.get_file().get_basename() + ".png"))
	room.queue_free()
	await room.tree_exited
