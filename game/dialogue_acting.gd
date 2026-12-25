class_name DialogueActing
extends Node
## Lets the characters act out the dialogue: reactions, faces, moving mouths and poses.

const EVERYBODY: Array[StringName] = [Actor.PHOTOGRAPHER, Actor.ARCHIVIST, Actor.WOMAN]

## How long a fright lasts.
@export_range(0.0, 5.0, 0.01, "suffix:s") var startle_seconds := 0.7
## A line is read about this fast; so long the mouth of the speaker moves.
@export_range(0.0, 0.2, 0.005, "suffix:s") var seconds_per_letter := 0.045
@export_range(0.0, 20.0, 0.1, "suffix:s") var longest_speech := 5.0

var _stage: StageView


## Call once. From then on it follows the dialogue by itself.
func begin(stage: StageView, ui: GameUi) -> void:
	_stage = stage
	ui.line_started.connect(_on_line_started)
	ui.dialogue_finished.connect(_on_dialogue_finished)


## A game that is left while somebody laughs takes the laugh with it.
func _exit_tree() -> void:
	Sound.hush()


func _on_line_started(line: DialogueLine) -> void:
	Sound.hush()
	if line.reaction != &"":
		Sound.react(line.speaker, line.reaction)
	_stage.set_suspect_talking(line.speaker == DialogueLine.SUSPECT)
	for id in EVERYBODY:
		var actor := _stage.actor(id)
		if actor == null:
			continue
		actor.is_talking = id == _actor_of(line.speaker)
		actor.is_listening = not actor.is_talking
		if actor.is_talking:
			actor.speak(minf(tr(line.text).length() * seconds_per_letter, longest_speech))
		else:
			actor.be_quiet()
		if actor.is_talking and line.mood != &"":
			actor.set_mood(line.mood)
			_change_pose(actor, id, line.mood)
		elif actor.is_listening and actor.pose == Actor.Pose.THINK:
			actor.pose = Actor.Pose.NONE


func _on_dialogue_finished() -> void:
	Sound.hush()
	_stage.set_suspect_talking(false)
	for id in EVERYBODY:
		var actor := _stage.actor(id)
		if actor != null:
			actor.is_talking = false
			actor.be_quiet()
			actor.is_listening = false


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
