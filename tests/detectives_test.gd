class_name DetectivesTest
extends Node
## Where the detectives stand: beside a thing, and not in front of what was not seen yet.

const THING := Rect2(300, 200, 40, 40)


func run(check: Check) -> void:
	var detectives := Detectives.new()
	check.are_equal(detectives.place_before(THING, 30.0), 370.0, "on the side of the middle")
	detectives.keep_clear = [Rect2(350, 210, 40, 40)]
	check.are_equal(detectives.place_before(THING, 30.0), 270.0, "not in front of a clue")
	detectives.keep_clear.append(Rect2(200, 100, 120, 200))
	check.are_equal(detectives.place_before(THING, 30.0), 270.0, "or where the least is hidden")
	detectives.free()
