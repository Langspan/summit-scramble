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


func test_first_hill_is_gentle_and_the_ground_is_smooth_for_any_seed() -> void:
	for seed_number in range(1, 21):
		var profile := HillProfile.new(seed_number)
		var x := -30.0
		var last := profile.height_at(x)
		var steepest_early := 0.0
		while x < 1500.0:
			x += 0.25
			var height := profile.height_at(x)
			check(is_finite(height), "seed %d: height at %.2f is a number" % [seed_number, x])
			check(absf(height - last) < 0.5, "seed %d: no cliff at x=%.2f" % [seed_number, x])
			if x < FIRST_HILL_END_M:
				steepest_early = maxf(steepest_early, absf(height - last) / 0.25)
			last = height
		check(
			steepest_early < GENTLE_SLOPE,
			"seed %d: first hill slope %.2f is gentle" % [seed_number, steepest_early]
		)


func test_same_seed_same_hill_and_seeds_differ() -> void:
	var a := HillProfile.new(3)
	var b := HillProfile.new(3)
	var c := HillProfile.new(4)
	var differs := false
	for i in 400:
		var x := float(i) * 2.5
		check_eq(a.height_at(x), b.height_at(x), "same seed, same height at %.1f" % x)
		differs = differs or not is_equal_approx(a.height_at(x), c.height_at(x))
	check(differs, "different seeds make different hills")


func test_ground_keeps_appearing_ahead_of_the_truck() -> void:
	var main := await _start()
	var hill: Hill = main.find_child("Hill")
	var truck: PickupTruck = main.find_child("Truck")
	for x: float in [250.0, 1200.0, 5000.0]:
		truck.global_position = Vector3(x, hill.profile.height_at(x) + 3.0, 0.0)
		truck.linear_velocity = Vector3.ZERO
		await physics_frames(3)
		var chunk := floori(x / Hill.CHUNK)
		var built := hill.built_chunks()
		check(built.has(chunk) and built.has(chunk + 2), "ground around and ahead of x=%d" % x)
		check(built.size() < 12, "old ground gets cleaned up (%d pieces)" % built.size())
	await _finish(main)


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


func test_brake_stops_the_truck_but_never_reverses() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var start_x := truck.global_position.x
	Input.action_press("brake")
	await physics_frames(120)
	check(truck.global_position.x > start_x - 0.1, "brake from a stop does not back up")
	Input.action_release("brake")
	Input.action_press("gas")
	await physics_frames(90)
	Input.action_release("gas")
	check(truck.linear_velocity.length() > 4.0, "got moving")
	Input.action_press("brake")
	await physics_frames(180)
	Input.action_release("brake")
	check(truck.linear_velocity.length() < 0.5, "brake brings the truck to a stop")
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
