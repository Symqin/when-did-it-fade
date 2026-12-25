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
@onready var _wardrobe_player: AnimationPlayer = %WardrobePlayer
@onready var _pencil_player: AnimationPlayer = %PencilPlayer


func _ready() -> void:
	super()
	_left_behind.hide()
	_floor_drawing.hide()
	_pinned_drawing.hide()
	_pencil.hide()


## Whoever still waits for something in this room goes on when the room disappears.
func _exit_tree() -> void:
	curtain_opened.emit()
	pencil_arrived.emit()


func show_floor_drawing(is_shown: bool) -> void:
	_floor_drawing.visible = is_shown
	if is_shown:
		_left_behind.show()


## Await it.
func act(id: StringName) -> void:
	match id:
		&"leave_camera":
			_left_behind.show()
			_umbrella.hide()
		&"put_out_light":
			_wardrobe_player.play(&"put_out_light")
		&"open_wardrobe":
			_wardrobe_player.play(&"open")
			await _wardrobe_player.animation_finished
		&"open_curtain":
			_curtain_player.play(&"open")
			await curtain_opened
		&"roll_pencil_in":
			_pencil.show()
			_pencil_player.play(&"roll_in")
			await pencil_arrived
		&"take_pencil":
			_pencil.hide()
		_:
			await super(id)


## Strokes are in the units of the drawing (300 x 210).
func pin_drawing(strokes: Array[PackedVector2Array]) -> void:
	_pinned_drawing.pin(strokes)
