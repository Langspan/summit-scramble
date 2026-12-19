## The endless hill: builds 100 m pieces of ground from HillProfile ahead of
## the truck and removes old ones behind it. A distance sign every 25 m.
class_name Hill
extends Node3D

const CHUNK := 100.0
const AHEAD := 300.0
const BEHIND := 100.0
const FRONT_EDGE := 4.0
const BACK_EDGE := -30.0
const DEPTH := 40.0
const STEP := 1.0
const SIGN_EVERY := 25
const GROUND_SHADER := preload("res://assets/shaders/ground.gdshader")

@export var world_seed := 7
@export var follow: Node3D

var profile: HillProfile
var _chunks: Dictionary[int, Node3D] = {}
var _ground_material := ShaderMaterial.new()


func _ready() -> void:
	profile = HillProfile.new(world_seed)
	_ground_material.shader = GROUND_SHADER
	_update_chunks()


func _physics_process(_delta: float) -> void:
	_update_chunks()


## Chunk numbers currently built (chunk n covers x from n*100 to (n+1)*100).
func built_chunks() -> Array[int]:
	var out: Array[int] = []
	out.assign(_chunks.keys())
	out.sort()
	return out


func _update_chunks() -> void:
	var x := follow.global_position.x if follow else 0.0
	var first := floori((x - BEHIND) / CHUNK)
	var last := floori((x + AHEAD) / CHUNK)
	for i in range(mini(first, -1), last + 1):
		if not _chunks.has(i):
			_chunks[i] = _build_chunk(i)
	for i: int in _chunks.keys():
		var is_start_area := i <= 0
		if (i < first or i > last) and not is_start_area:
			_chunks[i].queue_free()
			_chunks.erase(i)


func _build_chunk(index: int) -> Node3D:
	var chunk := Node3D.new()
	chunk.name = "Chunk%d" % index
	add_child(chunk)
	var from := index * CHUNK
	var points := PackedVector2Array()
	var lowest := INF
	var x := from
	while x <= from + CHUNK + 0.001:
		var y := profile.height_at(x)
		lowest = minf(lowest, y)
		points.append(Vector2(x, y))
		x += STEP
	points.append(Vector2(from + CHUNK, lowest - DEPTH))
	points.append(Vector2(from, lowest - DEPTH))
	var ground := CSGPolygon3D.new()
	ground.name = "Ground"
	ground.polygon = points
	ground.depth = FRONT_EDGE - BACK_EDGE
	ground.position.z = FRONT_EDGE
	ground.use_collision = true
	ground.material = _ground_material
	chunk.add_child(ground)
	Scenery.decorate(chunk, from, CHUNK, profile)
	PickupLayout.place(chunk, from, CHUNK, profile)
	for meters in range(int(from), int(from + CHUNK), SIGN_EVERY):
		if meters > 0:
			_add_sign(chunk, meters)
	return chunk


func _add_sign(chunk: Node3D, meters: int) -> void:
	var x := float(meters)
	var ground_y := profile.height_at(x)
	var text := Label3D.new()
	text.text = "%d m" % meters
	text.font_size = 96
	text.outline_size = 24
	text.position = Vector3(x, ground_y + 3.0, -2.5)
	chunk.add_child(text)
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.12, 2.5, 0.12)
	post.mesh = post_mesh
	post.position = Vector3(x, ground_y + 1.25, -2.5)
	chunk.add_child(post)
