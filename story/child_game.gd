class_name ChildGame
extends RefCounted
## What the child plays while time is frozen. The player helps her from one step to the next
## and cannot lose, but can try the wrong place. Afterwards she stands still long enough for a photo.

## In the order in which they are played. Each one says something when it is over, or nothing.
var steps: Array[Spot] = []
## What to do, for the panel below the picture. A step can have a tip of its own.
var tip: String
var _step_tips: Array[String] = []
## Said in turn when the wrong place was pressed. Empty: only the right one can be pressed.
var wrong: Array[DialogueLine] = []


static func from_dict(data: Dictionary, plan: RoomPlan) -> ChildGame:
	var game := ChildGame.new()
	game.tip = data["tip"]
	game.wrong = DialogueLine.list_from(data.get("wrong", []))
	for item: Dictionary in data["steps"]:
		game.steps.append(Spot.from_dict(item, plan))
		game._step_tips.append(item.get("tip", game.tip))
	return game


## steps_done: how many are over.
func tip_after(steps_done: int) -> String:
	return _step_tips[steps_done]


func has_step(id: StringName) -> bool:
	return steps.any(func(step: Spot) -> bool: return step.id == id)
