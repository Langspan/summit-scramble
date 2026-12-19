## Look rules from the Game Bible: every vehicle model keeps realistic
## proportions and real-car parts, and the red pickup matches its design.
extends TestCase

const VEHICLE_DIR := "res://scenes/vehicles"
const RED_PICKUP := "res://scenes/vehicles/red_pickup.tscn"


func test_every_vehicle_has_realistic_proportions_and_parts() -> void:
	var files := Array(DirAccess.get_files_at(VEHICLE_DIR)).filter(
		func(f: String) -> bool: return f.ends_with(".tscn")
	)
	check(not files.is_empty(), "at least one vehicle scene exists")
	for file_name: String in files:
		var vehicle := await _spawn(VEHICLE_DIR.path_join(file_name))
		var size := _body_size(vehicle)
		var length := size.x
		check(length > 2.5 and length < 6.0, "%s length %.2f m is car-sized" % [file_name, length])
		check(
			size.y / length > 0.3 and size.y / length < 0.6,
			"%s height/length %.2f is realistic" % [file_name, size.y / length]
		)
		check(
			size.z / length > 0.35 and size.z / length < 0.6,
			"%s width/length %.2f is realistic" % [file_name, size.z / length]
		)
		check(_in_group(vehicle, "wheel").size() >= 4, "%s has 4+ wheels" % file_name)
		check(not _in_group(vehicle, "glass").is_empty(), "%s has windows" % file_name)
		check(_in_group(vehicle, "headlight").size() == 2, "%s has 2 headlights" % file_name)
		check(_in_group(vehicle, "taillight").size() == 2, "%s has 2 taillights" % file_name)
		for wheel in _in_group(vehicle, "wheel"):
			var tire_bottom := (wheel as Node3D).position.y - _tire_radius(wheel)
			check(absf(tire_bottom) < 0.02, "%s %s touches the ground" % [file_name, wheel.name])
		vehicle.queue_free()


func test_red_pickup_matches_the_design() -> void:
	var truck := await _spawn(RED_PICKUP)
	check_eq(_in_group(truck, "door").size(), 2, "doors")
	check_eq(_in_group(truck, "glass").size(), 4, "windows (2 doors, windshield, rear)")
	check(truck.find_child("BedCavity") != null, "open bed with no cover")
	var paint: StandardMaterial3D = (truck.find_child("Shell") as CSGShape3D).material
	var red := paint.albedo_color
	check(red.r > 0.5 and red.g < 0.15 and red.b < 0.15, "paint is red, got %s" % red)
	var bed: CSGBox3D = truck.find_child("BedCavity")
	check_eq(bed.operation, CSGShape3D.OPERATION_SUBTRACTION, "bed is cut open")
	for wheel in _in_group(truck, "wheel"):
		check(_tire_radius(wheel) < 0.4, "%s is a little tire" % wheel.name)
	truck.queue_free()


func _spawn(path: String) -> Node3D:
	var vehicle: Node3D = (load(path) as PackedScene).instantiate()
	tree.root.add_child(vehicle)
	await tree.process_frame
	await tree.process_frame
	return vehicle


## Length, height above the ground and width of the painted body, in meters.
func _body_size(vehicle: Node3D) -> Vector3:
	var body: CSGShape3D = vehicle.find_child("Body")
	var mesh: Mesh = body.get_meshes()[1]
	var box := mesh.get_aabb()
	return Vector3(box.size.x, box.end.y, box.size.z)


func _in_group(vehicle: Node, group: String) -> Array[Node]:
	return vehicle.find_children("*", "", true, false).filter(
		func(n: Node) -> bool: return n.is_in_group(group)
	)


func _tire_radius(wheel: Node) -> float:
	var tire: MeshInstance3D = wheel.find_child("Tire")
	return (tire.mesh as CylinderMesh).top_radius
