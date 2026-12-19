## Coins, fuel and cheers: grabbing things works, fuel limits a run, and a
## new run puts every coin back.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"


func test_layout_is_repeatable_and_floats_above_the_ground() -> void:
	var profile := HillProfile.new(7)
	var chunk := Node3D.new()
	PickupLayout.place(chunk, 100.0, 100.0, profile)
	var coins := 0
	var fuel := 0
	for pickup: Pickup in chunk.get_children():
		var ground := profile.height_at(pickup.position.x)
		check(pickup.position.y > ground + 0.5, "pickup at x=%.1f floats" % pickup.position.x)
		check(pickup.position.z == 0.0, "pickup is on the road")
		if pickup.kind == Pickup.Kind.COIN:
			coins += 1
		else:
			fuel += 1
	check_eq(coins, PickupLayout.COINS_PER_ROW * PickupLayout.COIN_ROWS_PER_CHUNK, "coin rows")
	check_eq(fuel, 1, "the first fuel can is in 100-200 m")
	chunk.free()


func test_fuel_cans_get_farther_apart_but_stay_reachable() -> void:
	var last_gap := 0.0
	for n in range(1, 12):
		var gap := PickupLayout.fuel_x(n) - PickupLayout.fuel_x(n - 1)
		check(gap > last_gap, "gap %d grows" % n)
		last_gap = gap
	check(PickupLayout.fuel_x(0) < 200.0, "first can comes early")


func test_cheers_for_air_and_flips() -> void:
	check_eq(RunController.cheer_for(0.3, 0.2)[0], "", "a hop is not a cheer")
	check_eq(RunController.cheer_for(1.2, 0.5)[0], "Big air!", "long air time")
	check_eq(RunController.cheer_for(1.0, TAU * 0.95)[0], "Flip!", "a full turn is a flip")
	check_eq(RunController.cheer_for(1.5, -TAU * 2.0)[0], "Double flip!", "backflips count")
	check(
		RunController.cheer_for(1.0, TAU)[1] > RunController.cheer_for(1.2, 0.0)[1],
		"flips pay more"
	)


func test_coins_and_fuel_cans_work_and_come_back_next_run() -> void:
	var main := await _start()
	var run: RunController = main.find_child("Run")
	var truck: PickupTruck = main.find_child("Truck")
	var coin := _first(main, Pickup.Kind.COIN)
	check(coin != null, "the hill has coins")
	truck.global_position = coin.global_position - Vector3(0.0, 0.7, 0.0)
	await physics_frames(3)
	check(run.coins >= 1, "grabbing a coin counts it")
	check(coin.is_collected(), "the coin is gone")
	run.fuel = 0.3
	var can := _first(main, Pickup.Kind.FUEL)
	truck.global_position = can.global_position - Vector3(0.0, 0.5, 0.0)
	await physics_frames(3)
	check(run.fuel > 0.95, "a fuel can fills the tank")
	run.restart()
	await physics_frames(2)
	check(not coin.is_collected(), "coins come back for the next run")
	check_eq(run.coins, 0, "a new run starts with 0 coins")
	await _finish(main)


func test_running_out_of_fuel_cuts_the_engine_and_ends_the_run() -> void:
	var main := await _start()
	var run: RunController = main.find_child("Run")
	var truck: PickupTruck = main.find_child("Truck")
	var idle_fuel := run.fuel
	await physics_frames(30)
	check_eq(run.fuel, idle_fuel, "no fuel burns without gas")
	run.fuel = 0.0
	Input.action_press("gas")
	await physics_frames(60)
	check(truck.linear_velocity.length() < 1.0, "no fuel, no go")
	await physics_frames(int(RunController.OUT_OF_FUEL_SECONDS * 60.0) + 10)
	Input.action_release("gas")
	check_eq(run.runs, 2, "a new run started")
	check(run.fuel > 0.95, "with a full tank")
	await _finish(main)


func _first(main: Node, kind: Pickup.Kind) -> Pickup:
	for pickup: Pickup in main.find_children("*", "Pickup", true, false):
		if pickup.kind == kind:
			return pickup
	return null


func _start() -> Node:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(10)
	return main


func _finish(main: Node) -> void:
	main.queue_free()
	await tree.process_frame
