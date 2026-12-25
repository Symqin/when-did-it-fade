class_name FakeActor
extends Actor
## A character that is wherever it is told to be, at once.


func _init(p_id: StringName, x: float) -> void:
	id = p_id
	position.x = x


func set_mood(_mood: StringName) -> void:
	pass


func rest() -> void:
	pass


func speak(_seconds: float) -> void:
	pass


func be_quiet() -> void:
	pass


func walk_to(x: float) -> void:
	position.x = x


func place_at(x: float) -> void:
	position.x = x
