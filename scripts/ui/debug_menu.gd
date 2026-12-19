## Live tuning menu: F1 or the Tune button opens a slider for every
## VehicleTuning number. Changes apply instantly while you drive.
## "Print numbers" writes the current values to the Output panel so good
## ones can be copied into VehicleTuning's defaults.
class_name DebugMenu
extends CanvasLayer

const PANEL_WIDTH := 380.0
const MARGIN := 16.0

@export var truck: PickupTruck

var _panel := PanelContainer.new()
var _sliders: Dictionary[String, HSlider] = {}
var _values: Dictionary[String, Label] = {}


## Names of every number in the tuning that has a slider range.
static func tunable_names(tuning: VehicleTuning) -> Array[String]:
	var out: Array[String] = []
	for prop in tuning.get_property_list():
		var usage: int = prop["usage"]
		var hint: int = prop["hint"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and hint == PROPERTY_HINT_RANGE:
			out.append(prop["name"])
	return out


## The min and max of a property's @export_range.
static func range_of(resource: Resource, property: String) -> Vector2:
	for prop in resource.get_property_list():
		if prop["name"] == property and prop["hint"] == PROPERTY_HINT_RANGE:
			var parts := (prop["hint_string"] as String).split(",")
			return Vector2(float(parts[0]), float(parts[1]))
	return Vector2(0.0, 1.0)


func _ready() -> void:
	var open_button := Button.new()
	open_button.text = "Tune"
	open_button.focus_mode = Control.FOCUS_NONE
	open_button.add_theme_font_size_override("font_size", 24)
	open_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	open_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	open_button.offset_left = -MARGIN - 90.0
	open_button.offset_right = -MARGIN
	open_button.offset_top = MARGIN
	open_button.pressed.connect(toggle)
	add_child(open_button)
	_build_panel()
	_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_menu"):
		toggle()


func is_open() -> bool:
	return _panel.visible


func toggle() -> void:
	_panel.visible = not _panel.visible


func slider_for(property: String) -> HSlider:
	return _sliders.get(property)


func reset_to_defaults() -> void:
	var defaults := VehicleTuning.new()
	for property in _sliders:
		_sliders[property].value = float(defaults.get(property))


func print_numbers() -> void:
	print("VehicleTuning numbers:")
	for property in _sliders:
		print("  %s = %.2f" % [property, float(truck.tuning.get(property))])


func _build_panel() -> void:
	_panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_panel.offset_left = -PANEL_WIDTH - MARGIN
	_panel.offset_right = -MARGIN
	_panel.offset_top = 70.0
	_panel.offset_bottom = -MARGIN
	add_child(_panel)
	var rows := VBoxContainer.new()
	_panel.add_child(rows)
	var title := Label.new()
	title.text = "Truck tuning (F1)"
	title.add_theme_font_size_override("font_size", 22)
	rows.add_child(title)
	for property in tunable_names(truck.tuning):
		_add_slider(rows, property, range_of(truck.tuning, property))
	var buttons := HBoxContainer.new()
	rows.add_child(buttons)
	_add_button(buttons, "Reset", reset_to_defaults)
	_add_button(buttons, "Print numbers", print_numbers)


func _add_slider(rows: VBoxContainer, property: String, range_values: Vector2) -> void:
	var header := HBoxContainer.new()
	rows.add_child(header)
	var name_label := Label.new()
	name_label.text = property.capitalize()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(name_label)
	var value_label := Label.new()
	header.add_child(value_label)
	var slider := HSlider.new()
	slider.focus_mode = Control.FOCUS_NONE
	slider.min_value = range_values.x
	slider.max_value = range_values.y
	slider.step = 0.0
	slider.value = float(truck.tuning.get(property))
	value_label.text = "%.2f" % slider.value
	slider.value_changed.connect(_on_slider_changed.bind(property))
	rows.add_child(slider)
	_sliders[property] = slider
	_values[property] = value_label


func _add_button(row: HBoxContainer, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	row.add_child(button)


func _on_slider_changed(value: float, property: String) -> void:
	truck.tuning.set(property, value)
	_values[property].text = "%.2f" % value
	truck.apply_tuning()
