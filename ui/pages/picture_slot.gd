class_name PictureSlot
extends Control
## The place of the picture in a PageShape. The picture itself is never moved to another
## parent, because the stage would lose what it is doing; it follows this place instead.

signal place_changed


func _ready() -> void:
	set_notify_transform(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED or what == NOTIFICATION_RESIZED:
		place_changed.emit()
