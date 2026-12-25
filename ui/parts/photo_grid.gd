class_name PhotoGrid
extends GridContainer
## Photos in rows, each a little askew. The rows share the height that is there.

## Few photos lie in two rows, so that they can be large.
const WANTED_ROWS := 2
const FEWEST_COLUMNS := 3

const APPEAR_SECONDS := 0.45
const APPEAR_DELAY := 0.05

@export var cell_scene: PackedScene
@export var names_rooms := false
## Every photo takes the next one of these, in degrees.
@export var tilts: Array[float] = [-1.2, 1.0]

var _cards: Array[PhotoCard] = []
var _cell_height := 0.0
var _most_columns := 4


func apply_layout(layout: ScreenLayout) -> void:
	_most_columns = layout.most_columns
	_cell_height = layout.photo_min_height
	for cell: Control in get_children():
		cell.custom_minimum_size.y = _cell_height
	_choose_columns()


func show_photos(photos: Array[Photo], are_choosable: bool) -> void:
	_cards.clear()
	for old_cell in get_children():
		remove_child(old_cell)
		old_cell.queue_free()
	for i in photos.size():
		var cell: Control = cell_scene.instantiate()
		add_child(cell)
		cell.custom_minimum_size.y = _cell_height
		var card: PhotoCard = cell.get_node("%PhotoCard")
		card.names_the_room = names_rooms
		card.show_photo(photos[i], are_choosable)
		card.offset_transform_rotation = deg_to_rad(tilts[i % tilts.size()])
		Motion.fade_in(card, APPEAR_SECONDS, i * APPEAR_DELAY)
		_cards.append(card)
	_choose_columns()


func cards() -> Array[PhotoCard]:
	return _cards


func _choose_columns() -> void:
	var total := _cards.size()
	var wanted := maxi(ceili(float(total) / WANTED_ROWS), mini(total, FEWEST_COLUMNS))
	columns = clampi(wanted, 1, _most_columns)
	_pull_rows_together()


## Free height goes above and below two rows, not between them.
func _pull_rows_together() -> void:
	var has_two_rows := ceili(float(_cards.size()) / columns) == 2
	for i in get_child_count():
		var cell: AspectRatioContainer = get_child(i)
		if not has_two_rows:
			cell.alignment_vertical = AspectRatioContainer.ALIGNMENT_CENTER
		elif i < columns:
			cell.alignment_vertical = AspectRatioContainer.ALIGNMENT_END
		else:
			cell.alignment_vertical = AspectRatioContainer.ALIGNMENT_BEGIN
