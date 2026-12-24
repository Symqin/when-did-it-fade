class_name RedString
extends Line2D
## A red string that hangs a little between two pins.

const SEGMENTS := 16

## How far the middle hangs below the straight line.
@export_range(0.0, 200.0) var slack := 42.0


## Both ends in the coordinates of the canvas.
func tie(from: Vector2, to: Vector2) -> void:
	var start := to_local(from)
	var end := to_local(to)
	var lowest := (start + end) / 2.0 + Vector2(0.0, slack)
	clear_points()
	for i in SEGMENTS + 1:
		var t := float(i) / SEGMENTS
		add_point(start.lerp(lowest, t).lerp(lowest.lerp(end, t), t))


func untie() -> void:
	clear_points()
