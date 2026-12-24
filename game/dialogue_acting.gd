class_name DialogueActing
extends Node
## Lets the characters act out the dialogue: faces, moving mouths and poses.

const EVERYBODY: Array[StringName] = [Actor.PHOTOGRAPHER, Actor.ARCHIVIST, Actor.WOMAN]

## How long a fright lasts.
@export_range(0.0, 5.0, 0.01, "suffix:s") var startle_seconds := 0.7

var _stage: StageView


## Call once. From then on it follows the dialogue by itself.
func begin(stage: StageView, ui: GameUi) -> void:
	_stage = stage
	ui.line_started.connect(_on_line_started)
	ui.dialogue_finished.connect(_on_dialogue_finished)


func _on_line_started(line: DialogueLine) -> void:
	_stage.set_suspect_talking(line.speaker == DialogueLine.SUSPECT)
	for id in EVERYBODY:
		var actor := _stage.actor(id)
		if actor == null:
			continue
		actor.is_talking = id == _actor_of(line.speaker)
		if actor.is_talking and line.mood != &"":
			actor.set_mood(line.mood)
			_change_pose(actor, id, line.mood)


func _on_dialogue_finished() -> void:
	_stage.set_suspect_talking(false)
	for id in EVERYBODY:
		var actor := _stage.actor(id)
		if actor != null:
			actor.is_talking = false


## The woman in the last scene speaks as "The Detective".
func _actor_of(speaker: StringName) -> StringName:
	return Actor.WOMAN if speaker == DialogueLine.DETECTIVE else speaker


func _change_pose(actor: Actor, id: StringName, mood: StringName) -> void:
	var pose := _pose_for(id, mood)
	if pose != Actor.Pose.NONE:
		actor.pose = pose
	elif actor.pose in [Actor.Pose.SAD, Actor.Pose.THINK]:
		actor.pose = Actor.Pose.NONE
	if pose == Actor.Pose.STARTLE:
		_calm_down(id)


## Each detective has a body language of their own.
func _pose_for(id: StringName, mood: StringName) -> Actor.Pose:
	if mood == &"shock":
		return Actor.Pose.STARTLE
	if mood == &"cry" or (mood == &"tired" and id == Actor.PHOTOGRAPHER):
		return Actor.Pose.SAD
	if mood == &"think" and id == Actor.ARCHIVIST:
		return Actor.Pose.THINK
	return Actor.Pose.NONE


func _calm_down(id: StringName) -> void:
	await get_tree().create_timer(startle_seconds).timeout
	var actor := _stage.actor(id)
	if actor != null and actor.pose == Actor.Pose.STARTLE:
		actor.pose = Actor.Pose.NONE
