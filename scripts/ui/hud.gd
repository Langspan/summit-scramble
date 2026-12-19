## The screen display: distance, best, coins, a fuel gauge that blinks when
## low, friendly messages, and big bouncy cheers for air time and flips.
class_name Hud
extends CanvasLayer

const SHOW_MESSAGE_AFTER := 0.3
const CONTROLS := "→ gas    ← brake    R start over"
const FLIP_MESSAGES: Array[String] = [
	"Whoops! Upside down! Let's go again!",
	"Oopsie daisy! Truck nap time!",
	"Wheels up! Try again!",
]
const OUT_OF_GAS := "Out of gas! Great drive!"
const CHEER := Color(1.0, 0.85, 0.2)
const GOLD := Color(1.0, 0.78, 0.15)
const FUEL_FULL := Color(0.3, 0.85, 0.3)
const FUEL_EMPTY := Color(0.95, 0.2, 0.15)
const GAUGE_SIZE := Vector2(240.0, 22.0)
const BLINK_SPEED := 8.0
const CHEER_SECONDS := 1.4

@export var run: RunController

var _distance := Label.new()
var _info := Label.new()
var _coins := Label.new()
var _fuel_bar := ProgressBar.new()
var _fuel_fill := StyleBoxFlat.new()
var _cheer := Label.new()


func _ready() -> void:
	var column := VBoxContainer.new()
	column.position = Vector2(24.0, 16.0)
	add_child(column)
	_style(_distance, 48, Color.WHITE)
	column.add_child(_distance)
	column.add_child(_build_fuel_row())
	_style(_coins, 30, GOLD)
	column.add_child(_coins)
	_style(_info, 26, Color.WHITE)
	column.add_child(_info)
	_build_cheer()
	run.cheered.connect(_on_cheered)


func _process(_delta: float) -> void:
	_distance.text = "%d m" % run.distance_m
	var new_best := run.is_new_best()
	_distance.add_theme_color_override("font_color", CHEER if new_best else Color.WHITE)
	_coins.text = "● %d" % run.coins
	_fuel_bar.value = run.fuel
	_fuel_fill.bg_color = FUEL_EMPTY.lerp(FUEL_FULL, run.fuel)
	var blink := (
		run.is_low_on_fuel() and fmod(Time.get_ticks_msec() / 1000.0 * BLINK_SPEED, 2.0) < 1.0
	)
	_fuel_bar.modulate.a = 0.35 if blink else 1.0
	var lines: Array[String] = []
	if new_best:
		lines.append("New best!")
	elif run.best_m > 0:
		lines.append("Best: %d m" % run.best_m)
	if run.upside_down_seconds > SHOW_MESSAGE_AFTER:
		lines.append(FLIP_MESSAGES[run.runs % FLIP_MESSAGES.size()])
	elif run.out_of_fuel_seconds > SHOW_MESSAGE_AFTER:
		lines.append(OUT_OF_GAS)
	lines.append(CONTROLS)
	_info.text = "\n".join(lines)


## The cheer currently on screen ("" when none).
func current_cheer() -> String:
	return _cheer.text if _cheer.visible else ""


func _on_cheered(text: String, bonus_coins: int) -> void:
	_cheer.text = "%s  +%d" % [text, bonus_coins]
	_cheer.visible = true
	_cheer.scale = Vector2.ONE * 0.3
	_cheer.modulate.a = 1.0
	var pop := create_tween()
	pop.tween_property(_cheer, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(
		Tween.EASE_OUT
	)
	pop.tween_interval(CHEER_SECONDS - 0.75)
	pop.tween_property(_cheer, "modulate:a", 0.0, 0.3)
	pop.tween_callback(func() -> void: _cheer.visible = false)


func _build_fuel_row() -> Control:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = "Fuel"
	_style(label, 24, Color.WHITE)
	row.add_child(label)
	_fuel_bar.custom_minimum_size = GAUGE_SIZE
	_fuel_bar.max_value = 1.0
	_fuel_bar.show_percentage = false
	_fuel_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.0, 0.0, 0.0, 0.5)
	back.set_corner_radius_all(8)
	_fuel_fill.set_corner_radius_all(8)
	_fuel_bar.add_theme_stylebox_override("background", back)
	_fuel_bar.add_theme_stylebox_override("fill", _fuel_fill)
	row.add_child(_fuel_bar)
	return row


func _build_cheer() -> void:
	_style(_cheer, 72, CHEER)
	_cheer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cheer.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_cheer.offset_left = -400.0
	_cheer.offset_right = 400.0
	_cheer.offset_top = 150.0
	_cheer.offset_bottom = 250.0
	_cheer.pivot_offset = Vector2(400.0, 50.0)
	_cheer.visible = false
	add_child(_cheer)


func _style(label: Label, size: int, color: Color) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 10)
