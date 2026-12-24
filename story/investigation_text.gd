class_name InvestigationText
extends RefCounted
## Tips and lines that are the same in every room.

var tip_first_room: String
var tip_photographer: String
var tip_archivist: String
var tip_after_a_look: String
var tip_shadow_missing: String
var tip_frozen: String
var tip_needs_photographer: String
## Said when the Archivist is sent to the small shadow.
var archivist_leaves_shadow: Array[DialogueLine] = []


static func from_dict(data: Dictionary) -> InvestigationText:
	var investigation := InvestigationText.new()
	var tips: Dictionary = data["tips"]
	investigation.tip_first_room = tips["first_room"]
	investigation.tip_photographer = tips["photographer"]
	investigation.tip_archivist = tips["archivist"]
	investigation.tip_after_a_look = tips["after_a_look"]
	investigation.tip_shadow_missing = tips["shadow_missing"]
	investigation.tip_frozen = tips["frozen"]
	investigation.tip_needs_photographer = tips["needs_photographer"]
	investigation.archivist_leaves_shadow = DialogueLine.list_from(data["archivist_leaves_shadow"])
	return investigation
