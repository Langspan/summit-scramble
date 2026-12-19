## Shows how far you got, your best, a cheer for a new best, a friendly flip
## message, and the controls.
class_name Hud
extends CanvasLayer

const SHOW_FLIP_AFTER := 0.3
const CONTROLS := "→ gas    ← brake    R start over"
const FLIP_MESSAGES: Array[String] = [
	"Whoops! Upside down! Let's go again!",
	"Oopsie daisy! Truck nap time!",
	"Wheels up! Try again!",
]
const CHEER := Color(1.0, 0.85, 0.2)

@export var run: RunController

var _distance := Label.new()
var _info := Label.new()


func _ready() -> void:
	var column := VBoxContainer.new()
	column.position = Vector2(24.0, 16.0)
	add_child(column)
	_style(_distance, 48)
	_style(_info, 26)
	column.add_child(_distance)
	column.add_child(_info)


func _process(_delta: float) -> void:
	_distance.text = "%d m" % run.distance_m
	var new_best := run.is_new_best()
	_distance.add_theme_color_override("font_color", CHEER if new_best else Color.WHITE)
	var lines: Array[String] = []
	if new_best:
		lines.append("New best!")
	elif run.best_m > 0:
		lines.append("Best: %d m" % run.best_m)
	if run.upside_down_seconds > SHOW_FLIP_AFTER:
		lines.append(FLIP_MESSAGES[run.runs % FLIP_MESSAGES.size()])
	lines.append(CONTROLS)
	_info.text = "\n".join(lines)


func _style(label: Label, size: int) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 10)
