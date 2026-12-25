class_name CreditsScreen
extends OverlayScreen
## Who made the sounds, the fonts and the engine, with the licences that have to come along.

const FILES: Array[String] = [
	"res://assets/credits.txt",
	"res://assets/fonts/patrick_hand_OFL.txt",
	"res://assets/fonts/gaegu_OFL.txt",
]

@onready var _words: Label = %Words
@onready var _scroll: ScrollContainer = %Scroll
@onready var _done: Button = %Done


func _ready() -> void:
	_done.pressed.connect(closed.emit)
	visibility_changed.connect(_write)


func first_focus() -> Control:
	return _done


## Long, so it is only put together when somebody wants to read it.
func _write() -> void:
	if not is_visible_in_tree() or not _words.text.is_empty():
		return
	var parts := PackedStringArray()
	for file in FILES:
		parts.append(FileAccess.get_file_as_string(file).replace("\r", "").strip_edges())
	parts.append("GODOT ENGINE\n" + Engine.get_license_text().strip_edges())
	parts.append("PARTS OF THE ENGINE\n" + _engine_parts())
	_words.text = "\n\n".join(parts)
	_scroll.scroll_vertical = 0


func _engine_parts() -> String:
	var lines := PackedStringArray()
	for component: Dictionary in Engine.get_copyright_info():
		var owners := PackedStringArray()
		for part: Dictionary in component["parts"]:
			for owner_name: String in part["copyright"]:
				if owner_name not in owners:
					owners.append(owner_name)
		lines.append("%s: %s" % [component["name"], "; ".join(owners)])
	return "\n".join(lines)
