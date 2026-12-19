## Crashes never strand you: the truck stays on the road, R always puts it
## back at the start, and getting stuck tipped over starts a new run.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"
const STUCK_WAIT := 4.0


func test_truck_stays_on_the_road_when_knocked_sideways() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	truck.apply_central_impulse(Vector3(0.0, 2000.0, 3000.0))
	truck.apply_torque_impulse(Vector3(3000.0, 1500.0, 0.0))
	await physics_frames(120)
	check(
		absf(truck.global_position.z) < 0.05, "still on the road (z=%.2f)" % truck.global_position.z
	)
	var axle := truck.global_basis.x
	var side_tilt := absf(axle.y) + absf(axle.x)
	check(side_tilt < 0.05, "never tips sideways (tilt %.2f)" % side_tilt)
	await _finish(main)


func test_pressing_r_puts_the_truck_back_at_the_start() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var start := truck.global_transform
	Input.action_press("gas")
	await physics_frames(180)
	Input.action_release("gas")
	truck.global_transform = Transform3D(
		Basis(Vector3.RIGHT, PI / 2.0) * Basis(Vector3.UP, 0.7), Vector3(40.0, -15.0, 12.0)
	)
	truck.angular_velocity = Vector3(3.0, 2.0, 1.0)
	truck.linear_velocity = Vector3(0.0, -10.0, 4.0)
	await physics_frames(20)
	var press := InputEventAction.new()
	press.action = "restart"
	press.pressed = true
	Input.parse_input_event(press)
	await physics_frames(30)
	check(truck.global_position.distance_to(start.origin) < 0.5, "truck is back at the start")
	check(truck.global_basis.y.y > 0.95, "truck is upright")
	check(truck.linear_velocity.length() < 1.0, "truck is not still flying")
	await _finish(main)


func test_pressing_r_works_even_after_the_truck_fell_asleep() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var start := truck.global_transform
	truck.global_transform = Transform3D(truck.global_basis, Vector3(8.0, 0.2, 0.0))
	await physics_frames(240)
	var press := InputEventAction.new()
	press.action = "restart"
	press.pressed = true
	Input.parse_input_event(press)
	await physics_frames(30)
	check(
		truck.global_position.distance_to(start.origin) < 0.5,
		(
			"truck is back at the start (sleeping=%s, x=%.1f)"
			% [truck.sleeping, truck.global_position.x]
		)
	)
	await _finish(main)


func test_wedged_tipped_over_starts_a_new_run() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	truck.freeze = true
	truck.global_transform = Transform3D(
		truck.global_basis.rotated(Vector3.BACK, 1.3), Vector3(6.0, 1.0, 0.0)
	)
	truck.linear_velocity = Vector3.ZERO
	truck.angular_velocity = Vector3.ZERO
	await physics_frames(int((RunController.FLIP_SECONDS + 0.5) * 60.0))
	check(run.runs >= 2, "a new run started")
	truck.freeze = false
	await _finish(main)


func test_tilted_but_moving_is_not_stuck() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	truck.freeze = true
	truck.global_transform = Transform3D(
		truck.global_basis.rotated(Vector3.BACK, 1.3), Vector3(6.0, 1.0, 0.0)
	)
	truck.freeze = false
	for i in 90:
		truck.linear_velocity = Vector3(3.0, 0.0, 0.0)
		await tree.physics_frame
	check_eq(run.runs, 1, "a steep wheelie that is still moving keeps the run going")
	await _finish(main)


func test_spinning_is_capped_even_at_max_air_spin() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	truck.tuning.air_spin_torque = DebugMenu.range_of(truck.tuning, "air_spin_torque").y
	truck.teleport(Transform3D(truck.global_basis, Vector3(20.0, 40.0, 0.0)))
	Input.action_press("gas")
	await physics_frames(60)
	Input.action_release("gas")
	check(
		absf(truck.angular_velocity.z) <= PickupTruck.MAX_SPIN + 0.01,
		"spin is capped (%.1f rad/s)" % truck.angular_velocity.z
	)
	await _finish(main)


func test_a_truck_under_the_ground_is_popped_back_on_top() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	var hill: Hill = main.find_child("Hill")
	var x := 150.0
	truck.teleport(
		Transform3D(truck.global_basis, Vector3(x, hill.profile.height_at(x) - 5.0, 0.0))
	)
	await physics_frames(30)
	var p := truck.global_position
	check(p.y > hill.profile.height_at(p.x) - 0.5, "truck is back on top of the hill")
	check(absf(p.x - x) < 3.0, "at the same spot, not sent back to the start")
	check_eq(run.runs, 1, "the run keeps going")
	await _finish(main)


func _start() -> Node:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(10)
	return main


func _finish(main: Node) -> void:
	main.queue_free()
	await tree.process_frame
