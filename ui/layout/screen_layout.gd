class_name ScreenLayout
extends Resource
## What changes in the interface for one shape of screen.
##
## This is the only place that decides which arrangement is used. Where the picture, the
## buttons and the papers lie is a scene in ui/pages; font sizes and margins are in the
## theme, which only names what differs from ui/theme/paper_theme.tres. Whenever the layout
## changes, GameUi calls apply_layout(layout) on every node below it that has that function.
## All measures are in units, see ContentScale.

const WIDE := "res://ui/layout/wide.tres"
## A small window: wide, but only a few lines fit below each other.
const LOW := "res://ui/layout/low.tres"
const TALL := "res://ui/layout/tall.tres"
const SHORT := "res://ui/layout/short.tres"
const SIDEWAYS := "res://ui/layout/sideways.tres"

const SHORT_MAX_HEIGHT := 1120.0
const SIDEWAYS_MAX_HEIGHT := 760.0
const LOW_MAX_HEIGHT := 960.0
const SIDEWAYS_MIN_ASPECT := 1.4

## A PageShape: the places of the picture, the buttons and the papers.
@export var page: PackedScene
@export var theme: Theme
## Narrow paper: its parts stand below each other and buttons use the whole width.
@export var is_stacked := false
## A phone held sideways: all papers are in a column beside the picture.
@export var is_sideways := false

## Few lines fit below each other: menus go without a sentence, forms have two pairs in a row.
@export var is_low := false

@export_group("Papers")
@export var portrait_size := Vector2(92, 97)
## The faces of the detectives beside a question; small screens have no room for them.
@export var shows_listeners := true
## The portrait may stand out of the bar by this factor, so that its feeling can be read.
@export_range(1.0, 2.0, 0.05) var portrait_zoom := 1.6
## Room for the longest line of dialogue, so that the paper keeps its height.
@export_range(40.0, 300.0) var words_min_height := 94.0
@export var detective_face := Vector2(64, 64)
## Buttons of a menu are at least this wide; 0 is as wide as the text.
@export_range(0.0, 600.0) var option_width := 0.0
## The same for a menu without a sentence, which has many buttons.
@export_range(0.0, 600.0) var bare_option_width := 0.0
## The same for a few answers that fill the paper together; see MenuPanel.
@export_range(0.0, 600.0) var slip_width := 260.0

## The drawing beside the report on the last page.
@export var last_drawing_size := Vector2(620, 434)

@export_group("Saved cases")
## The photo on the folder of a saved case.
@export var case_photo_size := Vector2(330, 287)

@export_group("Boards")
## Title and buttons are in a column beside the photos, not above and below them.
@export var has_side_column := true
## The suspect a question is about.
@export var board_face_size := Vector2(200, 210)
## What a detective answers lies below the things on the board, close to the last click.
## Otherwise it lies above the button.
@export var has_reply_below := true
@export_range(1, 6) var most_columns := 4
## Photos share the free height, but the board scrolls before they become lower than this.
@export_range(100.0, 600.0) var photo_min_height := 280.0
## The views out of a window that are put in order.
@export_range(100.0, 400.0) var window_height := 230.0


## The papers are narrow, so what lies on them stands below each other.
func has_narrow_papers() -> bool:
	return is_stacked or is_sideways


static func for_size(size: Vector2) -> ScreenLayout:
	return load(_path_for_size(size))


static func _path_for_size(size: Vector2) -> String:
	if size.aspect() <= 1.0:
		return SHORT if size.y <= SHORT_MAX_HEIGHT else TALL
	if size.y <= SIDEWAYS_MAX_HEIGHT and size.aspect() >= SIDEWAYS_MIN_ASPECT:
		return SIDEWAYS
	return LOW if size.y <= LOW_MAX_HEIGHT else WIDE
