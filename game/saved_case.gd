class_name SavedCase
extends RefCounted
## What the player sees of a saved case before opening it.

const MONTHS: Array[String] = [
	"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

var slot: int
var chapter_index: int
var photo_ids: Array[StringName] = []
## Seconds since 1970, in universal time.
var saved_at: int


static func from_dict(data: Dictionary, p_slot: int, p_saved_at: int) -> SavedCase:
	var saved := SavedCase.new()
	saved.slot = p_slot
	saved.saved_at = p_saved_at
	saved.chapter_index = int(data["chapter_index"])
	for photo_id: Variant in data["photos"]:
		saved.photo_ids.append(StringName(str(photo_id)))
	return saved


## Day and time on the player's clock, such as "24 Dec, 14:05".
func saved_on() -> String:
	var minutes_from_utc: int = Time.get_time_zone_from_system()["bias"]
	var date := Time.get_datetime_dict_from_unix_time(saved_at + minutes_from_utc * 60)
	return "%d %s, %02d:%02d" % [
			date["day"], MONTHS[date["month"] - 1], date["hour"], date["minute"]]
