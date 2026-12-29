class_name StillGround
extends RefCounted
## What a character stands on, for parts that feel how it moves. A camera that comes closer moves
## the whole picture; that is no wind for the hair and no step for the feet.
##
## In a scene with a camera the node below it, which holds the place and everybody in it, belongs
## to the group GROUP. Without such a node movement is measured on the screen.

const GROUP := &"still_ground"


## Null when nothing above this node is one.
static func under(part: Node) -> CanvasItem:
	var above := part.get_parent()
	while above and not above.is_in_group(GROUP):
		above = above.get_parent()
	return above as CanvasItem


static func frame_of(part: CanvasItem, ground: CanvasItem) -> Transform2D:
	var frame := part.get_global_transform()
	return ground.get_global_transform().affine_inverse() * frame if ground else frame
