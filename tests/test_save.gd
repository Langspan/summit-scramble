## Property-style checks: any data round-trips, and junk input never crashes or corrupts.
extends TestCase

const PATH := "user://test_save.json"
const RUNS := 200


func test_round_trip_random_data() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for i in RUNS:
		var data := SaveData.new()
		data.best_distance_m = rng.randf_range(0.0, 100000.0)
		data.coins = rng.randi_range(0, 1_000_000)
		data.unlocked_vehicles = ["buggy", "truck_%d" % rng.randi_range(0, 9)]
		check_eq(SaveStore.save_data(data, PATH), OK, "save succeeds")
		var loaded := SaveStore.load_data(PATH)
		check(is_equal_approx(loaded.best_distance_m, data.best_distance_m), "distance survives")
		check_eq(loaded.coins, data.coins, "coins survive")
		check_eq(loaded.unlocked_vehicles, data.unlocked_vehicles, "vehicles survive")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func test_junk_input_gives_safe_defaults() -> void:
	var junk: Array = [
		{},
		{"coins": "lots", "best_distance_m": null, "unlocked_vehicles": 7},
		{"coins": -5, "best_distance_m": -1.0, "unlocked_vehicles": []},
		{"coins": INF, "best_distance_m": NAN, "unlocked_vehicles": [1, null, "buggy", "buggy"]},
		{"version": 999, "surprise": true},
	]
	for raw: Dictionary in junk:
		var data := SaveData.from_dict(raw)
		check(data.coins >= 0, "coins never negative for %s" % raw)
		check(data.best_distance_m >= 0.0, "distance never negative for %s" % raw)
		check(is_finite(data.best_distance_m), "distance finite for %s" % raw)
		check(not data.unlocked_vehicles.is_empty(), "always own a vehicle for %s" % raw)


func test_corrupt_or_missing_file_loads_defaults() -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	check_eq(SaveStore.load_data(PATH).coins, 0, "corrupt file gives fresh save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	check_eq(SaveStore.load_data(PATH).coins, 0, "missing file gives fresh save")
