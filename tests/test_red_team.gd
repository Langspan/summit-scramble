## Red team: mash buttons like a kid and check the rules never break.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"
const SECONDS := 240.0
const SEEDS: Array[int] = [7, 1, 99]
const MAX_SPEED := 40.0


func test_button_mashing_never_breaks_the_rules() -> void:
	for world_seed in SEEDS:
		await _mash_session(world_seed)


func _mash_session(world_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 31
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	(main.find_child("Hill") as Hill).world_seed = world_seed
	tree.root.add_child(main)
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	var hill: Hill = main.find_child("Hill")
	var problems: Dictionary[String, String] = {}
	var last_runs := run.runs
	var last_coins := 0
	var still_ticks := 0
	var last_x := 0.0
	for tick in int(SECONDS * 60.0):
		if tick % 30 == 0:
			_mash(rng, run)
		await tree.physics_frame
		var p := truck.global_position
		if not (p.is_finite() and truck.linear_velocity.is_finite()):
			problems["broken numbers"] = str(p)
			break
		if absf(p.z) > 0.05:
			problems["left the road"] = str(p)
		if p.y < hill.profile.height_at(p.x) - 2.0:
			problems["under the ground"] = str(p)
		if truck.linear_velocity.length() > MAX_SPEED:
			problems["too fast"] = str(truck.linear_velocity)
		if run.fuel < 0.0 or run.fuel > 1.0:
			problems["fuel out of range"] = str(run.fuel)
		if run.runs == last_runs and run.coins < last_coins:
			problems["coins went down"] = "%d -> %d" % [last_coins, run.coins]
		if run.runs != last_runs and p.distance_to(Vector3(0.0, 0.15, 0.0)) > 1.0:
			problems["restart not at the start"] = str(p)
		last_runs = run.runs
		last_coins = run.coins
		still_ticks = still_ticks + 1 if absf(p.x - last_x) < 0.01 else 0
		last_x = p.x
		if still_ticks > 20 * 60 and not Input.is_action_pressed("brake"):
			problems["stuck with no new run"] = "x=%.1f fuel=%.2f" % [p.x, run.fuel]
	Input.action_release("gas")
	Input.action_release("brake")
	for problem in problems:
		check(false, "seed %d %s: %s" % [world_seed, problem, problems[problem]])
	check(run.runs > 1, "seed %d: the session had several runs (%d)" % [world_seed, run.runs])
	main.queue_free()
	await tree.process_frame


func test_rocking_with_no_fuel_still_ends_the_run() -> void:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(5)
	var truck: PickupTruck = main.find_child("Truck")
	var run: RunController = main.find_child("Run")
	run.fuel = 0.0
	var ticks := int((RunController.MAX_COASTING_SECONDS + 1.0) * 60.0)
	for tick in ticks:
		truck.linear_velocity = Vector3(sin(tick * 0.05) * 2.0, 0.0, 0.0)
		await tree.physics_frame
	check(run.runs >= 2, "rocking in a dip forever is not allowed")
	main.queue_free()
	await tree.process_frame


func test_every_slider_still_drives_at_both_ends() -> void:
	var physics_numbers: Array[String] = [
		"engine_force",
		"wheel_grip",
		"suspension_stiffness",
		"suspension_travel",
		"damping",
		"mass",
		"center_of_mass_height",
	]
	for property in physics_numbers:
		var limits := DebugMenu.range_of(VehicleTuning.new(), property)
		for value: float in [limits.x, limits.y]:
			var main := (load(MAIN_SCENE) as PackedScene).instantiate()
			tree.root.add_child(main)
			var truck: PickupTruck = main.find_child("Truck")
			truck.tuning.set(property, value)
			truck.apply_tuning()
			Input.action_press("gas")
			var farthest := 0.0
			for tick in 6 * 60:
				await tree.physics_frame
				farthest = maxf(farthest, truck.global_position.x)
			Input.action_release("gas")
			check(farthest > 5.0, "%s = %.2f still drives (%.1f m)" % [property, value, farthest])
			main.queue_free()
			await tree.process_frame


func _mash(rng: RandomNumberGenerator, run: RunController) -> void:
	Input.action_release("gas")
	Input.action_release("brake")
	var roll := rng.randf()
	if roll < 0.65:
		Input.action_press("gas")
	elif roll < 0.8:
		Input.action_press("brake")
	if rng.randf() < 0.01:
		run.restart()
