## Feel touches: hard landings shake the camera (then it settles), the engine
## revs up with speed, and dust flies only while driving on the ground.
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"


func test_hard_landing_shakes_then_settles_and_soft_landing_does_not() -> void:
	var main := await _start()
	var truck: PickupTruck = main.find_child("Truck")
	var camera: FollowCamera = main.find_child("Camera")
	truck.landed.emit(1.5, 0.3)
	check_eq(camera.trauma, 0.0, "a soft landing does not shake")
	truck.landed.emit(9.0, 1.0)
	check(camera.trauma > 0.3, "a hard landing shakes the camera")
	await physics_frames(90)
	check_eq(camera.trauma, 0.0, "the shake settles")
	await _finish(main)


func test_engine_revs_with_speed_and_dust_only_while_driving() -> void:
	var main := await _start()
	var effects: TruckEffects = main.find_child("Effects")
	var dust: Array[Node] = main.find_child("Truck").find_children(
		"*", "CPUParticles3D", true, false
	)
	check_eq(dust.size(), 2, "dust behind both back wheels")
	var idle_pitch := effects.engine.pitch_scale
	check(not (dust[0] as CPUParticles3D).emitting, "no dust while parked")
	Input.action_press("gas")
	await physics_frames(120)
	check(effects.engine.pitch_scale > idle_pitch + 0.2, "engine revs up")
	check((dust[0] as CPUParticles3D).emitting, "dust flies while driving")
	Input.action_release("gas")
	await _finish(main)


func test_engine_is_quiet_unless_pressing_gas() -> void:
	var main := await _start()
	var effects: TruckEffects = main.find_child("Effects")
	await physics_frames(60)
	var idle_volume := db_to_linear(effects.engine.volume_db)
	check(idle_volume < 0.1, "idle engine is very quiet (%.2f)" % idle_volume)
	Input.action_press("gas")
	await physics_frames(60)
	var gas_volume := db_to_linear(effects.engine.volume_db)
	check(gas_volume > idle_volume * 4.0, "pressing gas makes it louder (%.2f)" % gas_volume)
	Input.action_release("gas")
	await physics_frames(90)
	check(db_to_linear(effects.engine.volume_db) < 0.1, "letting go makes it quiet again")
	await _finish(main)


func _start() -> Node:
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(10)
	return main


func _finish(main: Node) -> void:
	main.queue_free()
	await tree.process_frame
