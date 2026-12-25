extends Node
## Runs every tests/*_test.gd and quits with exit code 0 (fine) or 1 (something failed).
##
## All:   godot --headless --path . res://tests/run_tests.tscn
## Some:  godot --headless --path . res://tests/run_tests.tscn -- save story
##
## A test file holds one class with a function run(check). It is found by its name.

const FOLDER := "res://tests/"
const ENDING := "_test.gd"
## For each file, so that a busy computer does not fail the last ones.
const TIMEOUT_SECONDS := 50.0

var _check := Check.new()
var _errors := ErrorCounter.new()
var _deadline: SceneTreeTimer


func _ready() -> void:
	OS.add_logger(_errors)
	GameState.folder = _make_empty_folder()
	for file_name in _wanted_tests():
		if _deadline:
			_deadline.timeout.disconnect(_on_timeout)
		_deadline = get_tree().create_timer(TIMEOUT_SECONDS, true, false, true)
		_deadline.timeout.connect(_on_timeout)
		await _run_test(file_name)
	_finish()


func _wanted_tests() -> Array[String]:
	var wanted := OS.get_cmdline_user_args()
	var file_names: Array[String] = []
	for file_name in DirAccess.get_files_at(FOLDER):
		if file_name.ends_with(ENDING):
			if wanted.is_empty() or file_name.trim_suffix(ENDING) in wanted:
				file_names.append(file_name)
	_check.is_true(not file_names.is_empty(), "there is something to test")
	return file_names


## A test that is a node lives in the tree while it runs.
func _run_test(file_name: String) -> void:
	var started := Time.get_ticks_msec()
	var checks_before := _check.count
	var test: Object = (load(FOLDER + file_name) as GDScript).new()
	var node := test as Node
	if node != null:
		add_child(node)
	@warning_ignore("unsafe_method_access")
	await test.run(_check)
	if node != null:
		node.queue_free()
	# A test that kept Godot busy must not count as waiting time in what comes next.
	await get_tree().process_frame
	print("%-16s %4d checks  %5.1f s" % [
			file_name.trim_suffix(ENDING), _check.count - checks_before,
			(Time.get_ticks_msec() - started) / 1000.0])


## The tests must never touch the player's own files.
func _make_empty_folder() -> String:
	# Two runs at the same time must not share their saved games.
	var folder := "user://tests/%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(folder)
	return folder


func _remove_folder() -> void:
	for file_name in DirAccess.get_files_at(GameState.folder):
		DirAccess.remove_absolute(GameState.folder.path_join(file_name))
	DirAccess.remove_absolute(GameState.folder)


func _on_timeout() -> void:
	_check.is_true(false, "a test did not end within %d seconds" % TIMEOUT_SECONDS)
	_finish()


func _finish() -> void:
	_remove_folder()
	OS.remove_logger(_errors)
	for message in _errors.messages:
		_check.is_true(false, "Godot reported: " + message)
	for failure in _check.failures:
		print("FAILED  ", failure)
	print("%d checks, %d failed" % [_check.count, _check.failures.size()])
	await Sound.shut_down()
	get_tree().quit(0 if _check.failures.is_empty() else 1)
