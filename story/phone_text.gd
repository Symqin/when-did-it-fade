class_name PhoneText
extends RefCounted
## What is on the old phone at the very end, and what is written on it.

var contact: String
var invitation: String
var last_answer: String
## Typed first, and taken back.
var first_try: String
var message: String
## Written instead by somebody who mostly cheered the Archivist up.
var _cheerful_message: String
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
	phone._cheerful_message = data["message_after_cheering"]
	phone.send = data["send"]
	phone.sent = data["sent"]
	phone.reply = data["reply"]
	return phone


## The same phone with the other message on it.
func with_cheerful_message() -> PhoneText:
	var phone := PhoneText.new()
	phone.contact = contact
	phone.invitation = invitation
	phone.last_answer = last_answer
	phone.first_try = first_try
	phone.message = _cheerful_message
	phone.send = send
	phone.sent = sent
	phone.reply = reply
	return phone
