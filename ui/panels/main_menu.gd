class_name MainMenu
extends VBoxContainer
## The main menu: one line of ruled paper for each thing the player can do.

signal option_chosen(value: StringName)

## The first line, when it is the one most players want.
const PRIMARY := &"MenuEntryPrimary"

@export var entry_scene: PackedScene

@onready var _prompt: Label = %Prompt
@onready var _entries: VBoxContainer = %Entries
@onready var _note: Label = %Note


## The narrow column of a phone held sideways has room for the entries only.
func apply_layout(layout: ScreenLayout) -> void:
	_prompt.visible = not layout.is_sideways


## note: where the case was left; empty when there is none.
func show_menu(prompt: String, note: String, options: Array[MenuOption]) -> void:
	_prompt.text = prompt
	_note.text = note
	_note.visible = not note.is_empty()
	for old in _entries.get_children():
		if old != _note:
			_entries.remove_child(old)
			old.queue_free()
	for option in options:
		var entry: Button = entry_scene.instantiate()
		entry.text = option.text
		if option.is_primary:
			entry.theme_type_variation = PRIMARY
		entry.pressed.connect(option_chosen.emit.bind(option.value))
		_entries.add_child(entry)
	# Below the first entry, which is to go on with that case.
	_entries.move_child(_note, 1)
	KeyboardFocus.give(_entries.get_child(0))
