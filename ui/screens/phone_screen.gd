class_name PhoneScreen
extends OverlayScreen
## The old phone. A message is typed, taken back, and typed again; the player sends it.
##
## The typing is the animation "write", the rest after sending is the animation "send",
## in which the oldest two messages move out of sight.

@onready var _contact: Label = %Contact
@onready var _invitations: Array[Label] = [%Invitation, %NextInvitation, %LastInvitation]
@onready var _last_answer: Label = %LastAnswer
@onready var _first_try: Label = %FirstTry
@onready var _message: Label = %Message
@onready var _sent_message: Label = %SentMessage
@onready var _sent_mark: Label = %SentMark
@onready var _reply: Label = %Reply
@onready var _send: Button = %Send
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_send.pressed.connect(_on_send_pressed)
	_player.animation_finished.connect(_on_animation_finished)
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()


## On an upright phone the longest message needs a second line.
func apply_layout(layout: ScreenLayout) -> void:
	var is_narrow := layout.has_narrow_papers()
	for invitation in _invitations:
		invitation.autowrap_mode = (
				TextServer.AUTOWRAP_WORD_SMART if is_narrow else TextServer.AUTOWRAP_OFF)
		invitation.size_flags_horizontal = (
				Control.SIZE_FILL if is_narrow else Control.SIZE_SHRINK_BEGIN)


func fill(text: PhoneText) -> void:
	_contact.text = text.contact
	for invitation in _invitations:
		invitation.text = text.invitation
	_last_answer.text = text.last_answer
	_first_try.text = text.first_try
	_message.text = text.message
	_sent_message.text = text.message
	_sent_mark.text = text.sent
	_reply.text = text.reply
	_send.text = text.send
	_send.disabled = true
	_player.play(&"write")


## Nothing is typed while the settings lie over the phone.
func _on_visibility_changed() -> void:
	_player.speed_scale = 1.0 if is_visible_in_tree() else 0.0


func _on_send_pressed() -> void:
	_send.disabled = true
	_player.play(&"send")


func _on_animation_finished(animation: StringName) -> void:
	if animation == &"write":
		_send.disabled = false
		KeyboardFocus.give(_send)
	elif animation == &"send":
		closed.emit()
