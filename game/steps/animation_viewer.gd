class_name AnimationViewer
extends StoryStep
## Shows what the characters can do, one action after another, also in slow motion.

const BACK := &"back"
const CHANGE_SPEED := &"change_speed"

@export var demo_scene: PackedScene
## The speed of slow motion; 1 is normal.
@export_range(0.05, 1.0, 0.05) var slow_motion_speed := 0.25

var _is_slow := false
var _demo: AnimationDemo

@onready var _door: StandingPlaces = %Door
@onready var _middle: StandingPlaces = %Middle


func perform() -> StringName:
	var text := story.animation_viewer
	var chapter := story.chapters[0]
	set_surroundings(text.heading, chapter.wall_color)
	stage.show_room(chapter.room)
	detectives.cast(_door.by_actor())
	detectives.walk_all(_middle.by_actor())
	while true:
		var choice := await ui.choose("", _options(text))
		if choice == BACK:
			break
		if choice == CHANGE_SPEED:
			_is_slow = not _is_slow
			stage.set_time_scale(slow_motion_speed if _is_slow else 1.0)
		else:
			_show(choice)
	stage.set_time_scale(1.0)
	return DONE


## The demo that is still running ends, because its node is freed.
func _show(action: StringName) -> void:
	if _demo != null:
		_demo.free()
	_demo = demo_scene.instantiate()
	add_child(_demo)
	_demo.begin(stage, detectives, _is_slow)
	_demo.play(action)


func _options(text: AnimationViewerText) -> Array[MenuOption]:
	var options := text.actions.duplicate()
	var speed_text := text.normal_speed if _is_slow else text.slow_motion
	options.append(MenuOption.new(speed_text, CHANGE_SPEED))
	var back := MenuOption.new(text.back, BACK, true)
	back.is_way_back = true
	options.append(back)
	return options
