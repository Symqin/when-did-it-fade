class_name CountText
extends RefCounted
## What the player presses to finish the count that once stopped at seven.

## The numbers after seven, in words.
var numbers: Array[String] = []
## Called out behind the last of them.
var ready: String


static func from_dict(data: Dictionary) -> CountText:
	var count := CountText.new()
	count.numbers.assign(data["numbers"])
	count.ready = data["ready"]
	return count
