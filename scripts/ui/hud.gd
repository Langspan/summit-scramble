## Shows how far you got, a friendly flip message, and the controls.
class_name Hud
extends CanvasLayer

const SHOW_FLIP_AFTER := 0.3
const CONTROLS := "→ gas    ← brake / back up    R start over"

@export var run: RunController

var _label := Label.new()


func _ready() -> void:
	_label.position = Vector2(24.0, 16.0)
	_label.add_theme_font_size_override("font_size", 32)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 8)
	add_child(_label)


func _process(_delta: float) -> void:
	var lines := ["%d m" % run.distance_m]
	if run.upside_down_seconds > SHOW_FLIP_AFTER:
		lines.append("Whoops! Upside down! Let's go again!")
	lines.append(CONTROLS)
	_label.text = "\n".join(lines)
