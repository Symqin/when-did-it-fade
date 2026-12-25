class_name PresentRoom
extends Room
## The last room: its curtain opens, a pencil rolls in, and a drawing goes from the floor
## to the wall. How that looks, and when the story goes on, is in the AnimationPlayers.

## Emitted by the animation "open": the people go on while the light still grows.
signal curtain_opened
## Emitted by the animation "roll_in".
signal pencil_arrived

## The umbrella and the camera. Nobody says a word about them.
@onready var _left_behind: Node2D = %LeftBehind
@onready var _umbrella: Sprite2D = %Umbrella
@onready var _floor_drawing: Sprite2D = %FloorDrawing
@onready var _pinned_drawing: PinnedDrawing = %PinnedDrawing
@onready var _pencil: Sprite2D = %Pencil
@onready var _curtain_player: AnimationPlayer = %CurtainPlayer
@onready var _pencil_player: AnimationPlayer = %PencilPlayer


func _ready() -> void:
	super()
	_left_behind.hide()
	_floor_drawing.hide()
	_pinned_drawing.hide()
	_pencil.hide()
	_kite.hide()


## Whoever still waits for something in this room goes on when the room disappears.
func _exit_tree() -> void:
	curtain_opened.emit()
	pencil_arrived.emit()


func show_floor_drawing(is_shown: bool) -> void:
	_floor_drawing.visible = is_shown
	if is_shown:
		_left_behind.show()


## The Archivist is alone, and only the camera is left of the other one.
func show_camera_left() -> void:
	_left_behind.show()
	_umbrella.hide()


## Await it.
func open_curtain() -> void:
	_kite.show()
	_curtain_player.play(&"open")
	await curtain_opened


## Await it.
func roll_pencil_in() -> void:
	_pencil.show()
	_pencil_player.play(&"roll_in")
	await pencil_arrived


func take(id: StringName) -> void:
	if id == &"pencil":
		_pencil.hide()
	else:
		_curtain_player.play(&"take_string")


## Strokes are in the units of the drawing (300 x 210).
func pin_drawing(strokes: Array[PackedVector2Array]) -> void:
	_pinned_drawing.pin(strokes)
