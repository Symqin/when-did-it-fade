class_name QuestionBoard
extends OverlayScreen
## The cork board with a question. Every kind of question has a board that inherits this one.

## The right answer was given, and the player has seen it.
signal solved

const WRONG_REPLY := "No. Look again."
const REPLY := "%s: %s"
## The happy faces are seen this long before the board is put away.
const SEEN_SECONDS := 0.8

var _asked: Question
var _is_right := false
var _wrong_answers := 0
var _keeps_reply_place := true
## On a phone the title, the suspect and the answer do not fit below each other.
var _hides_head_for_reply := false

@onready var _title: Label = %Title
@onready var _question_slip: Label = %Question
@onready var _scroll: ScrollContainer = %Scroll
@onready var _middle: Control = %Middle
@onready var _foot: Control = %Foot
@onready var _suspect_paper: Control = %SuspectPaper
@onready var _suspect_face: Portrait = %SuspectFace
@onready var _reply: Label = %Reply
@onready var _detectives: Control = %Detectives
@onready var _photographer_face: Portrait = %PhotographerFace
@onready var _archivist_face: Portrait = %ArchivistFace


func _ready() -> void:
	(%Settings as Button).pressed.connect(settings_requested.emit)
	(%CaseFileButton as Button).pressed.connect(case_file_requested.emit)


func apply_layout(layout: ScreenLayout) -> void:
	_keeps_reply_place = layout.has_reply_below
	_hides_head_for_reply = layout.is_sideways
	_suspect_paper.custom_minimum_size = layout.board_face_size
	_detectives.visible = layout.shows_listeners
	_reply.reparent(_middle if layout.has_reply_below else _foot, false)
	# Below the cards it is as wide as they are, so that a long answer breaks its lines.
	_reply.size_flags_horizontal = SIZE_FILL if layout.has_reply_below else SIZE_SHRINK_CENTER
	if not layout.has_reply_below:
		_foot.move_child(_reply, 0)
	_show_reply(_reply.text)


## photos are those that belong to the question; see Question.photos_from.
func fill(question: Question, photos: Array[Photo]) -> void:
	_asked = question
	_is_right = false
	_wrong_answers = 0
	_title.text = question.title
	_question_slip.text = question.question
	if not question.suspect_id.is_empty():
		_suspect_face.show_face(question.suspect_id)
	_show_reply("")
	_photographer_face.show_face(DialogueLine.PHOTOGRAPHER, &"excited")
	_archivist_face.show_face(DialogueLine.ARCHIVIST, &"think")
	_lay_out(photos)
	# The first focus would scroll to a card before the cards have found their places.
	_scroll.set_deferred(&"scroll_vertical", 0)


## Puts the things of this kind of question on the board. Every board has its own version.
func _lay_out(_photos: Array[Photo]) -> void:
	pass


## A detective answers, and the Archivist adds her hint.
func _reject(reply: String, speaker := DialogueLine.ARCHIVIST) -> void:
	if _is_right:
		return
	Sound.play(Sound.Effect.WRONG)
	_photographer_face.show_face(DialogueLine.PHOTOGRAPHER, &"think")
	_archivist_face.show_face(DialogueLine.ARCHIVIST, &"tired")
	_wrong_answers += 1
	var hint := tr(_asked.nudge if _wrong_answers == 1 else _asked.second_nudge)
	var archivist := DialoguePanel.NAMES[DialogueLine.ARCHIVIST]
	if speaker == DialogueLine.ARCHIVIST:
		_show_reply(REPLY % [archivist, tr(reply) + " " + hint])
	else:
		_show_reply(REPLY % [DialoguePanel.NAMES[speaker], tr(reply)]
				+ "\n" + REPLY % [archivist, hint])


func _accept() -> void:
	if _is_right:
		return
	_is_right = true
	Sound.play(Sound.Effect.RIGHT)
	_photographer_face.show_face(DialogueLine.PHOTOGRAPHER, &"happy")
	_archivist_face.show_face(DialogueLine.ARCHIVIST, &"soft")
	await get_tree().create_timer(SEEN_SECONDS).timeout
	solved.emit()


## Its place stays free where the things on the board would otherwise change their size.
func _show_reply(text: String) -> void:
	_reply.text = text
	_reply.visible = _keeps_reply_place or not text.is_empty()
	var has_suspect := _asked != null and not _asked.suspect_id.is_empty()
	var has_room := text.is_empty() or not _hides_head_for_reply
	_title.visible = has_room
	_suspect_paper.visible = has_suspect and has_room
	_reply.modulate.a = 0.0 if text.is_empty() else 1.0
