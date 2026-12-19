## Decorates one 100 m piece of hill: pine trees and bushes behind the road,
## distant snowy mountains and clouds. Seeded, so the same hill always looks
## the same.
class_name Scenery
extends RefCounted

const TREES_PER_CHUNK := 14
const BUSHES_PER_CHUNK := 10
const MOUNTAINS_PER_CHUNK := 3
const CLOUDS_PER_CHUNK := 2
const ROAD_BACK_EDGE := -4.5
const SCENERY_BACK_EDGE := -26.0

static var _materials: Dictionary[String, StandardMaterial3D] = {}


static func decorate(chunk: Node3D, from: float, length: float, profile: HillProfile) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(profile.world_seed, int(from)))
	for i in TREES_PER_CHUNK:
		var x := from + rng.randf() * length
		var z := rng.randf_range(SCENERY_BACK_EDGE, ROAD_BACK_EDGE - 1.0)
		chunk.add_child(_pine(rng, Vector3(x, profile.height_at(x) - 0.1, z)))
	for i in BUSHES_PER_CHUNK:
		var x := from + rng.randf() * length
		var z := rng.randf_range(SCENERY_BACK_EDGE * 0.6, ROAD_BACK_EDGE)
		chunk.add_child(_bush(rng, Vector3(x, profile.height_at(x), z)))
	for i in MOUNTAINS_PER_CHUNK:
		var x := from + rng.randf() * length
		var base_y := profile.height_at(x) - 30.0
		chunk.add_child(_mountain(rng, Vector3(x, base_y, rng.randf_range(-300.0, -200.0))))
	for i in CLOUDS_PER_CHUNK:
		var x := from + rng.randf() * length
		var y := profile.height_at(x) + rng.randf_range(18.0, 34.0)
		chunk.add_child(_cloud(rng, Vector3(x, y, rng.randf_range(-90.0, -50.0))))


static func _pine(rng: RandomNumberGenerator, at: Vector3) -> Node3D:
	var tree := Node3D.new()
	tree.position = at
	var size := rng.randf_range(0.8, 1.7)
	tree.scale = Vector3.ONE * size
	tree.rotation.y = rng.randf() * TAU
	var trunk := _cylinder(0.12, 0.18, 1.2, _material("trunk", Color(0.36, 0.23, 0.13)))
	trunk.position.y = 0.6
	tree.add_child(trunk)
	var green := Color(0.13, 0.38, 0.17).lerp(Color(0.2, 0.48, 0.2), rng.randf())
	for layer in 3:
		var width := 1.3 - layer * 0.35
		var cone := _cylinder(0.0, width, 1.5, _material("pine%d" % int(green.g * 100), green))
		cone.position.y = 1.4 + layer * 0.8
		tree.add_child(cone)
	return tree


static func _bush(rng: RandomNumberGenerator, at: Vector3) -> Node3D:
	var bush := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 0.8
	mesh.radial_segments = 10
	mesh.rings = 5
	bush.mesh = mesh
	bush.material_override = _material("bush", Color(0.24, 0.52, 0.2))
	bush.position = at
	bush.scale = Vector3.ONE * rng.randf_range(0.6, 1.4)
	return bush


static func _mountain(rng: RandomNumberGenerator, at: Vector3) -> Node3D:
	var mountain := Node3D.new()
	mountain.position = at
	var height := rng.randf_range(45.0, 85.0)
	var width := height * rng.randf_range(0.8, 1.3)
	var rock := _cylinder(0.0, width, height, _material("rock", Color(0.42, 0.47, 0.55)), 7)
	rock.position.y = height / 2.0
	mountain.add_child(rock)
	var cap_height := height * 0.28
	var snow := _cylinder(0.0, width * 0.28 * 1.03, cap_height, _material("snow", Color.WHITE), 7)
	snow.position.y = height - cap_height / 2.0 + 0.2
	mountain.add_child(snow)
	mountain.rotation.y = rng.randf() * TAU
	return mountain


static func _cloud(rng: RandomNumberGenerator, at: Vector3) -> Node3D:
	var cloud := Node3D.new()
	cloud.position = at
	var white := _material("cloud", Color(1.0, 1.0, 1.0))
	for puff in rng.randi_range(4, 7):
		var ball := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(2.0, 3.5)
		mesh.height = mesh.radius * 1.6
		ball.mesh = mesh
		ball.material_override = white
		ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ball.position = Vector3(
			puff * 2.6 - 6.0, rng.randf_range(-0.8, 1.2), rng.randf_range(-1.0, 1.0)
		)
		cloud.add_child(ball)
	return cloud


static func _cylinder(
	top: float, bottom: float, height: float, material: Material, sides: int = 10
) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	return instance


static func _material(key: String, color: Color) -> StandardMaterial3D:
	if not _materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.9
		_materials[key] = material
	return _materials[key]
