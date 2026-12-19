## Best distance: remembered between sessions, shown as a flag on the hill,
## and beating it says "New best!".
extends TestCase

const MAIN_SCENE := "res://scenes/main.tscn"
const OLD_BEST := 20


func test_best_distance_is_saved_flagged_and_celebrated() -> void:
	var old := SaveData.new()
	old.best_distance_m = OLD_BEST
	SaveStore.save_data(old)
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(10)
	var run: RunController = main.find_child("Run")
	var flag: BestFlag = main.find_child("BestFlag")
	check_eq(run.best_m, OLD_BEST, "best distance loaded from the save")
	check(flag.visible, "best flag shows")
	check(absf(flag.global_position.x - OLD_BEST) < 1.0, "flag stands at %d m" % OLD_BEST)
	check(not run.is_new_best(), "no cheer before passing the flag")

	Input.action_press("gas")
	await physics_frames(300)
	Input.action_release("gas")
	check(run.distance_m > OLD_BEST, "drove past the flag")
	check(run.is_new_best(), "passing the flag is a new best")
	var reached := run.distance_m
	run.restart()
	await physics_frames(2)
	check_eq(int(SaveStore.load_data().best_distance_m), reached, "new best saved")
	check(absf(flag.global_position.x - reached) < 1.0, "flag moved to the new best")
	check(not run.is_new_best(), "new run starts without a cheer")
	main.queue_free()
	await tree.process_frame


func test_no_flag_before_the_first_run() -> void:
	SaveStore.save_data(SaveData.new())
	var main := (load(MAIN_SCENE) as PackedScene).instantiate()
	tree.root.add_child(main)
	await physics_frames(2)
	check(not (main.find_child("BestFlag") as BestFlag).visible, "no flag with no best yet")
	main.queue_free()
	await tree.process_frame
