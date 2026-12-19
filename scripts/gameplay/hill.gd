## Builds the drivable hill from HillProfile, with a distance sign every 25 m.
class_name Hill
extends Node3D

const ROAD_WIDTH := 8.0
const DEPTH := 40.0
const STEP := 1.0
const SIGN_EVERY := 25
const GRASS := Color(0.35, 0.75, 0.3)


func _ready() -> void:
	var points := PackedVector2Array()
	var x := HillProfile.START_X
	while x <= HillProfile.END_X:
		points.append(Vector2(x, HillProfile.height_at(x)))
		x += STEP
	points.append(Vector2(HillProfile.END_X, -DEPTH))
	points.append(Vector2(HillProfile.START_X, -DEPTH))
	var ground := CSGPolygon3D.new()
	ground.name = "Ground"
	ground.polygon = points
	ground.depth = ROAD_WIDTH
	ground.position.z = ROAD_WIDTH / 2.0
	ground.use_collision = true
	var grass := StandardMaterial3D.new()
	grass.albedo_color = GRASS
	grass.roughness = 0.9
	ground.material = grass
	add_child(ground)
	for meters in range(SIGN_EVERY, int(HillProfile.END_X), SIGN_EVERY):
		_add_sign(meters)


func _add_sign(meters: int) -> void:
	var x := float(meters)
	var ground_y := HillProfile.height_at(x)
	var text := Label3D.new()
	text.text = "%d m" % meters
	text.font_size = 96
	text.outline_size = 24
	text.position = Vector3(x, ground_y + 3.0, -2.5)
	add_child(text)
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.12, 2.5, 0.12)
	post.mesh = post_mesh
	post.position = Vector3(x, ground_y + 1.25, -2.5)
	add_child(post)
