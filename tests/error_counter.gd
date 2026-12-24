class_name ErrorCounter
extends Logger
## Remembers every error and warning Godot reports while tests run.

var messages: Array[String] = []

var _mutex := Mutex.new()


func _log_error(
		_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, _error_type: int, _backtraces: Array[ScriptBacktrace]) -> void:
	_mutex.lock()
	messages.append("%s:%d %s %s" % [file, line, code, rationale])
	_mutex.unlock()
