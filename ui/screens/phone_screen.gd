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
@onready var _send: Button = %Send
@onready var _player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	_send.pressed.connect(_on_send_pressed)
	_player.animation_finished.connect(_on_animation_finished)


func fill(text: PhoneText) -> void:
	_contact.text = text.contact
	for invitation in _invitations:
		invitation.text = text.invitation
	_last_answer.text = text.last_answer
	_first_try.text = text.first_try
	_message.text = text.message
	_sent_message.text = text.message
	_sent_mark.text = text.sent
	_send.text = text.send
	_send.disabled = true
	_player.play(&"write")


func _on_send_pressed() -> void:
	_send.disabled = true
	_player.play(&"send")


func _on_animation_finished(animation: StringName) -> void:
	if animation == &"write":
		_send.disabled = false
		KeyboardFocus.give(_send)
	elif animation == &"send":
		closed.emit()
