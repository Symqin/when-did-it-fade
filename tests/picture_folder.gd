class_name PictureFolder
extends RefCounted
## A folder for numbered pictures of the window.

var count := 0

var _path: String


## Pictures of an earlier run would be taken for new ones.
func _init(path: String) -> void:
	_path = path
	DirAccess.make_dir_recursive_absolute(_path)
	for file_name in DirAccess.get_files_at(_path):
		DirAccess.remove_absolute(_path.path_join(file_name))


func add(picture_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	count += 1
	var picture := (Engine.get_main_loop() as SceneTree).root.get_texture().get_image()
	picture.save_jpg("%s/%02d_%s.jpg" % [_path, count, picture_name])
