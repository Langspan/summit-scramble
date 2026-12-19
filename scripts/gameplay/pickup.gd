## Something to grab on the hill: a spinning gold coin or a red fuel can.
## Driving through it plays a sound, pops it up and tells the truck.
## RunController calls reset() on every pickup when a new run starts.
class_name Pickup
extends Area3D

enum Kind { COIN, FUEL }

const MAJOR_SCALE: Array[int] = [0, 2, 4, 5, 7, 9, 11, 12]
const SPIN_SPEED := 2.5
const POP_HEIGHT := 1.6
const POP_SECONDS := 0.35

static var _chime: AudioStreamWAV
static var _gulp: AudioStreamWAV
static var _materials: Dictionary[String, StandardMaterial3D] = {}

@export var kind := Kind.COIN
## Position in a row of coins; each next coin chimes one note higher.
@export var note := 0

var _look := Node3D.new()
var _sound := AudioStreamPlayer.new()


func _ready() -> void:
	add_to_group("pickup")
	if _chime == null:
		_chime = SoundSynth.chime()
		_gulp = SoundSynth.gulp()
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.7 if kind == Kind.COIN else 0.9
	shape.shape = sphere
	add_child(shape)
	add_child(_look)
	if kind == Kind.COIN:
		_build_coin()
		_sound.stream = _chime
		var step := (
			MAJOR_SCALE[note % MAJOR_SCALE.size()] + 12 * floori(note / float(MAJOR_SCALE.size()))
		)
		_sound.pitch_scale = pow(2.0, step / 12.0)
	else:
		_build_fuel_can()
		_sound.stream = _gulp
	add_child(_sound)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_look.rotate_y(SPIN_SPEED * delta * (1.0 if kind == Kind.COIN else 0.4))


func is_collected() -> bool:
	return not monitoring


func reset() -> void:
	set_deferred("monitoring", true)
	_look.visible = true
	_look.position = Vector3.ZERO
	_look.scale = Vector3.ONE


func _on_body_entered(body: Node3D) -> void:
	var truck := body as PickupTruck
	if truck == null or is_collected():
		return
	set_deferred("monitoring", false)
	_sound.play()
	truck.picked_up.emit(kind)
	var pop := create_tween().set_parallel()
	pop.tween_property(_look, "position:y", POP_HEIGHT, POP_SECONDS).set_ease(Tween.EASE_OUT)
	pop.tween_property(_look, "scale", Vector3.ONE * 0.2, POP_SECONDS).set_ease(Tween.EASE_IN)
	pop.chain().tween_callback(func() -> void: _look.visible = false)


func _build_coin() -> void:
	var coin := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.38
	mesh.bottom_radius = 0.38
	mesh.height = 0.08
	mesh.radial_segments = 24
	coin.mesh = mesh
	coin.rotation.x = PI / 2.0
	coin.material_override = _material("gold", Color(1.0, 0.8, 0.1), 0.35, 0.3)
	_look.add_child(coin)


func _build_fuel_can() -> void:
	var red := _material("can", Color(0.85, 0.08, 0.06), 0.3, 0.4)
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.5, 0.66, 0.24)
	body.mesh = box
	body.material_override = red
	body.position.y = 0.0
	_look.add_child(body)
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.06
	cap_mesh.bottom_radius = 0.07
	cap_mesh.height = 0.14
	cap.mesh = cap_mesh
	cap.material_override = _material("cap", Color(1.0, 0.85, 0.1), 0.2, 0.4)
	cap.position = Vector3(0.16, 0.39, 0.0)
	cap.rotation.z = -0.5
	_look.add_child(cap)
	var handle := MeshInstance3D.new()
	var handle_mesh := BoxMesh.new()
	handle_mesh.size = Vector3(0.26, 0.06, 0.1)
	handle.mesh = handle_mesh
	handle.material_override = red
	handle.position = Vector3(-0.08, 0.38, 0.0)
	_look.add_child(handle)


static func _material(key: String, color: Color, metal: float, rough: float) -> StandardMaterial3D:
	if not _materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.metallic = metal
		material.roughness = rough
		material.emission_enabled = true
		material.emission = color * 0.45
		_materials[key] = material
	return _materials[key]
