class_name PromptedSpot
extends RefCounted
## The one thing the player has to press now, and the sentence that asks for it.

var prompt: String
var spot: Spot


static func from_dict(data: Dictionary, plan: RoomPlan) -> PromptedSpot:
	var prompted := PromptedSpot.new()
	prompted.prompt = data["prompt"]
	prompted.spot = Spot.from_dict(data, plan)
	return prompted
