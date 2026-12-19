## The core loop in the real main scene: drive, measure distance, flip, restart.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"
const SETTLE_FRAMES := 30
const GAS_FRAMES := 300
const FIRST_HILL_END_M := 40.0
const GENTLE_SLOPE := 0.3


func test_controls_exist_for_gas_brake_and_restart() -> void:
	for action: String in ["gas", "brake", "restart"]:
		check(InputMap.has_action(action), "input action '%s' exists" % action)
		check(not InputMap.action_get_events(action).is_empty(), "'%s' has a key" % action)


func test_first_hill_is_gentle_and_the_ground_is_smooth() -> void:
	var x := HillProfile.START_X
	var last := HillProfile.height_at(x)
	var steepest_early := 0.0
	while x < HillProfile.END_X:
		x += 0.25
		var height := HillProfile.height_at(x)
		check(is_finite(height), "height at %.2f is a number" % x)
		check(absf(height - last) < 0.5, "no cliff at x=%.2f" % x)
		if x < FIRST_HILL_END_M:
			steepest_early = maxf(steepest_early, absf(height - last) / 0.25)
		last = height
	check(steepest_early < GENTLE_SLOPE, "first hill slope %.2f is gentle" % steepest_early)


func test_holding_gas_beats_the_first_hill_and_counts_distance() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	check(truck.global_basis.y.y > 0.9, "truck starts on its wheels")
	Input.action_press("gas")
	await physics_frames(GAS_FRAMES)
	Input.action_release("gas")
	check(truck.global_position.x > FIRST_HILL_END_M, "got past the first hill")
	check(truck.global_basis.y.y > 0.0, "still on its wheels")
	check(run.distance_m > int(FIRST_HILL_END_M) - 5, "distance counted: %d m" % run.distance_m)
	await _finish(main)


func test_landing_upside_down_starts_a_new_run() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	truck.global_transform = Transform3D(
		truck.global_basis.rotated(Vector3.BACK, PI), Vector3(5.0, 2.0, 0.0)
	)
	await physics_frames(int((RunController.FLIP_SECONDS + 1.0) * 60.0))
	check(truck.global_basis.y.y > 0.9, "truck is back on its wheels")
	check(truck.global_position.x < 1.0, "truck is back at the start")
	check_eq(run.runs, 2, "a second run started")
	await _finish(main)


func _start() -> Node:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(SETTLE_FRAMES)
	return main


func _finish(main: Node) -> void:
	main.queue_free()
	await tree.process_frame
