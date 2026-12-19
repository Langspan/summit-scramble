## Sounds and dust that make driving feel alive: an engine that revs with
## speed, dust behind the back wheels, a thump on hard landings, a cartoon
## bonk when you land on your head, and a ta-da for cheers.
class_name TruckEffects
extends Node

## Engine loudness (0 to 1): a soft idle, louder only while pressing gas.
const ENGINE_IDLE_VOLUME := 0.04
const ENGINE_GAS_VOLUME := 0.35
const ENGINE_IDLE_PITCH := 0.8
const ENGINE_PITCH_PER_SPEED := 0.05
const ENGINE_PITCH_FOR_GAS := 0.35
const ENGINE_SMOOTHING := 6.0
const HARD_LANDING := 3.0
const BONK_AFTER := 0.15
const DUST_MIN_SPEED := 1.5
const DUST_COLOR := Color(0.6, 0.45, 0.3, 0.8)
const REAR_WHEEL_SPOTS: Array[Vector3] = [Vector3(-0.7, 0.05, -1.15), Vector3(0.7, 0.05, -1.15)]

@export var truck: PickupTruck
@export var run: RunController

var engine := AudioStreamPlayer.new()
var _thump := AudioStreamPlayer.new()
var _bonk := AudioStreamPlayer.new()
var _tada := AudioStreamPlayer.new()
var _dust: Array[CPUParticles3D] = []
var _bonked := false


func _ready() -> void:
	engine.stream = SoundSynth.engine_loop()
	engine.volume_db = linear_to_db(ENGINE_IDLE_VOLUME)
	engine.pitch_scale = ENGINE_IDLE_PITCH
	engine.autoplay = true
	add_child(engine)
	_thump.stream = SoundSynth.thump()
	_bonk.stream = SoundSynth.bonk()
	_tada.stream = SoundSynth.tada()
	for player: AudioStreamPlayer in [_thump, _bonk, _tada]:
		add_child(player)
	for spot in REAR_WHEEL_SPOTS:
		var dust := _make_dust()
		dust.position = spot
		truck.add_child(dust)
		_dust.append(dust)
	truck.landed.connect(_on_landed)
	run.cheered.connect(func(_text: String, _bonus: int) -> void: _tada.play())


func _process(delta: float) -> void:
	var gas := Input.get_action_strength("gas") if not truck.out_of_fuel else 0.0
	var speed := truck.linear_velocity.length()
	var goal := ENGINE_IDLE_PITCH + speed * ENGINE_PITCH_PER_SPEED + gas * ENGINE_PITCH_FOR_GAS
	var blend := 1.0 - exp(-ENGINE_SMOOTHING * delta)
	engine.pitch_scale = lerpf(engine.pitch_scale, goal, blend)
	var loudness := lerpf(ENGINE_IDLE_VOLUME, ENGINE_GAS_VOLUME, gas)
	engine.volume_db = linear_to_db(lerpf(db_to_linear(engine.volume_db), loudness, blend))
	var kicking_dirt := truck.is_on_ground() and gas > 0.0 and speed > DUST_MIN_SPEED
	for dust in _dust:
		dust.emitting = kicking_dirt
	if run.tipped_seconds > BONK_AFTER and not _bonked:
		_bonk.play()
		_bonked = true
	elif run.tipped_seconds == 0.0:
		_bonked = false


func _on_landed(impact: float, _air_seconds: float) -> void:
	if impact < HARD_LANDING:
		return
	_thump.volume_db = linear_to_db(clampf(impact / 10.0, 0.3, 1.0))
	_thump.play()
	for dust in _dust:
		dust.restart()
		dust.emitting = true


func _make_dust() -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	dust.emitting = false
	dust.amount = 24
	dust.lifetime = 0.7
	dust.local_coords = false
	dust.direction = Vector3(0.0, 1.0, -1.0)
	dust.spread = 35.0
	dust.initial_velocity_min = 1.0
	dust.initial_velocity_max = 2.5
	dust.gravity = Vector3(0.0, -1.5, 0.0)
	dust.scale_amount_min = 0.6
	dust.scale_amount_max = 1.4
	var puff := SphereMesh.new()
	puff.radius = 0.12
	puff.height = 0.24
	puff.radial_segments = 8
	puff.rings = 4
	var material := StandardMaterial3D.new()
	material.albedo_color = DUST_COLOR
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = material
	dust.mesh = puff
	var fade := Gradient.new()
	fade.set_color(0, DUST_COLOR)
	fade.set_color(1, Color(DUST_COLOR, 0.0))
	dust.color_ramp = fade
	material.vertex_color_use_as_albedo = true
	return dust
