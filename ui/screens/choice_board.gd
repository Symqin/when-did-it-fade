class_name ChoiceBoard
extends QuestionBoard
## The player answers a ChoiceQuestion by pressing one of a few sentences.

@export var option_scene: PackedScene
## Take the place of the empty box beside an answer.
@export var right_mark: Texture2D
@export var wrong_mark: Texture2D

@onready var _grid: PhotoGrid = %PhotoGrid
@onready var _options: GridContainer = %Options


func first_focus() -> Control:
	return _options.get_child(0)


func _lay_out(photos: Array[Photo]) -> void:
	_grid.visible = not photos.is_empty()
	_grid.show_photos(photos, false)
	# Beside photos the answers are short, and there is less room for them.
	_options.columns = 1 if photos.is_empty() else 2
	for old in _options.get_children():
		_options.remove_child(old)
		old.queue_free()
	for option in (_asked as ChoiceQuestion).options:
		var button: Button = option_scene.instantiate()
		button.text = option.text
		button.pressed.connect(_choose.bind(option, button))
		_options.add_child(button)


func _translate_again() -> void:
	for i in _options.get_child_count():
		(_options.get_child(i) as Button).text = (_asked as ChoiceQuestion).options[i].text


## What was wrong once stays wrong, so it cannot be chosen again.
func _choose(option: ChoiceQuestion.Option, button: Button) -> void:
	if _is_right:
		return
	button.icon = right_mark if option.is_right else wrong_mark
	if option.is_right:
		Motion.lift(button)
		_accept()
		return
	_reject(option.reply.text, option.reply.speaker)
	if option.reply.reaction != &"":
		Sound.react(option.reply.speaker, option.reply.reaction)
	button.disabled = true
	for other: Button in _options.get_children():
		if not other.disabled:
			KeyboardFocus.give(other)
			break
