class_name PhoneText
extends RefCounted
## What is on the old phone at the very end, and what is written on it.

var contact: String
var invitation: String
var last_answer: String
## Typed first, and taken back.
var first_try: String
var message: String
var send: String
var sent: String
## Arrives a moment later.
var reply: String


static func from_dict(data: Dictionary) -> PhoneText:
	var phone := PhoneText.new()
	phone.contact = data["contact"]
	phone.invitation = data["invitation"]
	phone.last_answer = data["last_answer"]
	phone.first_try = data["first_try"]
	phone.message = data["message"]
	phone.send = data["send"]
	phone.sent = data["sent"]
	phone.reply = data["reply"]
	return phone
