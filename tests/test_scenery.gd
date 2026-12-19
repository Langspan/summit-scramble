## Scenery decorates the hill without ever blocking the road, and the same
## seed always gives the same scenery.
extends TestCase

const ROAD_BACK := -4.0


func test_scenery_stays_off_the_road_and_is_repeatable() -> void:
	var profile := HillProfile.new(7)
	var first := _decorated(profile, 200.0)
	var again := _decorated(profile, 200.0)
	check(first.get_child_count() > 10, "a chunk gets plenty of scenery")
	check_eq(first.get_child_count(), again.get_child_count(), "same seed, same amount")
	for i in first.get_child_count():
		var thing := first.get_child(i) as Node3D
		check(thing.position.z < ROAD_BACK, "%s is behind the road" % thing.name)
		check_eq(thing.position, (again.get_child(i) as Node3D).position, "same place")
	first.free()
	again.free()


func _decorated(profile: HillProfile, from: float) -> Node3D:
	var chunk := Node3D.new()
	Scenery.decorate(chunk, from, 100.0, profile)
	return chunk
