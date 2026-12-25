@tool
class_name TwoBoneReach
extends Node
## Bends an arm or a leg so that its end reaches a marker. Move the marker, not the bones.
##
## The limb is a chain of five bones: upper, two in the elbow or knee, lower, end. The two in
## the middle share the bend and lie a little inside it, which keeps the cloth round.

## FLATTEN is for limbs that keep their side. SWING turns the elbow around the shoulder and
## shortens the forearm, as if it pointed at the viewer. STRETCH reaches out until the arm is
## straight; the hand has to follow the end bone.
enum Crossing { FLATTEN, SWING, STRETCH }

## Close to its full length a limb stretches softly instead of snapping straight.
const STRAIGHT_FROM := 0.93
## How far the bones of a sharply bent elbow lie inside the bend, as a part of the roundness.
const INSIDE := 0.3
## The cloth of a forearm that points at the viewer is squeezed to this part of its length.
const SHORTEST := 0.3
## The curve of the elbow takes up at most this part of the forearm.
const ROUND_PART := 0.45

@export var upper: Bone2D
@export var joint_upper: Bone2D
@export var joint_lower: Bone2D
@export var lower: Bone2D
## The wrist or ankle.
@export var end: Bone2D
@export var target: Node2D
## The side the elbow or knee points to; between -1 and 1 the limb gets flatter.
@export_range(-1.0, 1.0, 0.01) var bend := 1.0
## What an arm does while its elbow changes the side.
@export var crossing := Crossing.FLATTEN
## Length from shoulder to elbow; less when the arm points at the viewer.
@export_range(10.0, 200.0, 0.5, "suffix:px") var upper_length := 97.0
@export_range(10.0, 200.0, 0.5, "suffix:px") var lower_length := 95.0
## The cloth curves over this length on both sides of the elbow or knee. The weights of the
## polygon reach just as far.
@export_range(0.0, 80.0, 0.5, "suffix:px") var roundness := 30.0
## How much the end turns with the marker: 0 goes on straight from the limb.
@export_range(0.0, 1.0, 0.01) var follow_turn := 0.0


func _process(_delta: float) -> void:
	solve()


func solve() -> void:
	if not (upper and joint_upper and joint_lower and lower and end and target):
		return
	var frame: Transform2D = upper.get_parent().global_transform.affine_inverse()
	var start := upper.position
	var goal := frame * target.global_position
	if crossing == Crossing.STRETCH:
		var least := (upper_length + lower_length) * STRAIGHT_FROM * (1.0 - absf(bend))
		goal = start + (goal - start).normalized() * maxf(start.distance_to(goal), least)
	var bent := _joint_place(start, goal)
	var upper_angle := (bent - start).angle()
	var turn := wrapf((goal - bent).angle() - upper_angle, -PI, PI)
	upper.rotation = upper_angle
	var reach := bent.distance_to(goal)
	var curve := minf(roundness, reach * ROUND_PART) if crossing == Crossing.SWING else roundness
	_round_the_bend(start.distance_to(bent), turn, curve)
	var shortened := clampf(reach / lower_length, SHORTEST, 1.0) if crossing == Crossing.SWING else 1.0
	lower.scale.x = shortened
	end.position = Vector2(reach / shortened, 0.0)
	end.scale.x = 1.0 / shortened
	end.rotation = 0.0
	if follow_turn > 0.0:
		var target_angle := (frame * target.global_transform).get_rotation() + PI / 2.0
		end.rotation = wrapf(target_angle - upper_angle - turn, -PI, PI) * follow_turn


## Lays the bones of the elbow so that the cloth leaves both straight parts without a kink.
## Everything here is seen from the upper bone, which points along x.
func _round_the_bend(length: float, turn: float, curve: float) -> void:
	var third := turn / 3.0
	var inside := 1.0 + INSIDE * (1.0 - cos(turn / 2.0))
	var first := (Vector2.from_angle(third) - Vector2.RIGHT * inside) * curve
	var second := (Vector2.from_angle(turn) * inside - Vector2.from_angle(third * 2.0)) * curve
	joint_upper.position = Vector2(length, 0.0) + first
	joint_upper.rotation = third
	joint_lower.position = (second - first).rotated(-third)
	joint_lower.rotation = third
	lower.position = -second.rotated(-third * 2.0)
	lower.rotation = third


func _joint_place(start: Vector2, goal: Vector2) -> Vector2:
	var distance := maxf(start.distance_to(goal), 0.001)
	var direction := (goal - start) / distance
	var first := upper_length
	var second := lower_length
	var straight := (first + second) * STRAIGHT_FROM
	if distance > straight:
		var slack := first + second - straight
		var stretch := distance / (straight + slack * (1.0 - exp((straight - distance) / slack)))
		first *= stretch
		second *= stretch
	distance = maxf(distance, absf(first - second) + 1.0)
	var along := (first * first + distance * distance - second * second) / (2.0 * distance)
	if crossing == Crossing.SWING:
		return start + direction.rotated(acos(clampf(along / first, -1.0, 1.0)) * bend) * first
	var aside := sqrt(maxf(0.0, first * first - along * along)) * bend
	return start + direction * along - direction.orthogonal() * aside
