## The debug menu: F1 opens it, and every VehicleTuning number has a live slider.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"


func test_menu_starts_hidden_and_toggles() -> void:
	var main := await _start()
	var menu: DebugMenu = main.find_child("DebugMenu")
	check(not menu.is_open(), "menu starts closed")
	check(InputMap.has_action("debug_menu"), "debug_menu action exists")
	menu.toggle()
	check(menu.is_open(), "menu opens")
	menu.toggle()
	check(not menu.is_open(), "menu closes")
	await _finish(main)


func test_every_tuning_number_has_a_slider_that_changes_the_truck() -> void:
	var main := await _start()
	var menu: DebugMenu = main.find_child("DebugMenu")
	var truck: PickupTruck = main.find_child("Truck")
	var names := DebugMenu.tunable_names(truck.tuning)
	check(names.size() >= 10, "found the tuning numbers (%d)" % names.size())
	for property in names:
		var slider := menu.slider_for(property)
		check(slider != null, "slider for %s" % property)
		if slider == null:
			continue
		check_eq(
			slider.focus_mode,
			Control.FOCUS_NONE,
			"%s slider leaves arrow keys for driving" % property
		)
		slider.value = slider.min_value + (slider.max_value - slider.min_value) * 0.75
		check(
			is_equal_approx(float(truck.tuning.get(property)), slider.value),
			"%s follows its slider" % property
		)
	var wheel: VehicleWheel3D = truck.find_child("WheelFrontLeft")
	check(
		is_equal_approx(wheel.suspension_stiffness, truck.tuning.suspension_stiffness),
		"wheels got the new springs"
	)
	menu.reset_to_defaults()
	check(
		is_equal_approx(truck.tuning.engine_force, VehicleTuning.new().engine_force),
		"reset brings back the defaults"
	)
	await _finish(main)


func test_buttons_and_text_fit_on_screen() -> void:
	var window := Vector2i(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	var headless_size := tree.root.size
	tree.root.size = window
	var main := await _start()
	await tree.process_frame
	var screen := Rect2(Vector2.ZERO, Vector2(window))
	for control: Control in main.find_children("*", "Control", true, false):
		if control.is_visible_in_tree() and control is not Container:
			var rect := control.get_global_rect()
			check(screen.encloses(rect), "%s %s is on screen" % [control.name, rect])
	await _finish(main)
	tree.root.size = headless_size


func _start() -> Node:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await tree.physics_frame
	return main


func _finish(main: Node) -> void:
	main.queue_free()
	await tree.process_frame
