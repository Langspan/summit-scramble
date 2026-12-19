## The drivable red pickup: Godot's VehicleBody3D (a car body with springy
## wheels). It drives along its +Z, so the scene turns it to face up the hill.
## Child VehicleWheel3D nodes are named like the model's wheels; the model's
## tires move onto them so they spin and bounce.
class_name PickupTruck
extends VehicleBody3D

## Drove through a coin or fuel can (a Pickup.Kind).
signal picked_up(kind: int)
## All wheels touched down after being in the air; impact is the downward speed.
signal landed(impact: float, air_seconds: float)

const WHEEL_RADIUS := 0.31
const WHEEL_REST := 0.2
const AIR_TORQUE_PER_KG := 0.3
const MIN_AIR_SECONDS := 0.15
## Fastest the truck may spin (rad/s), about one flip a second. Faster spins
## can wedge the truck into the ground.
const MAX_SPIN := 6.0

@export var tuning: VehicleTuning

## No fuel: the gas pedal does nothing, so the truck coasts to a stop.
var out_of_fuel := false
var air_seconds := 0.0

var _wheels: Array[VehicleWheel3D] = []
var _tires: Array[Node3D] = []

@onready var _model: Node3D = $Model


func _ready() -> void:
	if tuning == null:
		tuning = VehicleTuning.new()
	for child in get_children():
		var wheel := child as VehicleWheel3D
		if wheel == null:
			continue
		var tire: Node3D = _model.find_child(wheel.name, false)
		tire.reparent(wheel, true)
		tire.position = Vector3.ZERO
		_wheels.append(wheel)
		_tires.append(tire)
	apply_tuning()


## Copies the tuning numbers onto the body and wheels. Call after changing them.
func apply_tuning() -> void:
	mass = tuning.mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, tuning.center_of_mass_height, 0.0)
	for wheel in _wheels:
		wheel.wheel_radius = WHEEL_RADIUS
		wheel.wheel_rest_length = WHEEL_REST
		wheel.suspension_travel = tuning.suspension_travel
		wheel.suspension_stiffness = tuning.suspension_stiffness
		wheel.suspension_max_force = tuning.mass * 60.0
		wheel.damping_compression = tuning.damping
		wheel.damping_relaxation = tuning.damping * 1.3
		wheel.wheel_friction_slip = tuning.wheel_grip
		wheel.use_as_traction = true


## Puts the truck at a spot, standing still. Sets the physics state directly
## so it works even mid-crash or while the body sleeps.
func teleport(to: Transform3D) -> void:
	var body := get_rid()
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, to)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_SLEEPING, false)
	global_transform = to
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	air_seconds = 0.0


func is_on_ground() -> bool:
	return _wheels.any(func(w: VehicleWheel3D) -> bool: return w.is_in_contact())


func _physics_process(delta: float) -> void:
	var gas := Input.get_action_strength("gas")
	var braking := Input.get_action_strength("brake")
	if out_of_fuel:
		gas = 0.0
	engine_force = gas * tuning.engine_force
	brake = braking * tuning.brake_force
	if is_on_ground():
		if air_seconds > MIN_AIR_SECONDS:
			landed.emit(-linear_velocity.y, air_seconds)
		air_seconds = 0.0
	else:
		air_seconds += delta
		var torque := (gas - braking) * tuning.air_spin_torque * mass * AIR_TORQUE_PER_KG
		var spin_after := angular_velocity.z - signf(torque) * 0.5
		if absf(spin_after) < MAX_SPIN:
			apply_torque(Vector3(0.0, 0.0, -torque))
		if absf(angular_velocity.z) > MAX_SPIN:
			angular_velocity.z = clampf(angular_velocity.z, -MAX_SPIN, MAX_SPIN)


func _process(_delta: float) -> void:
	for i in _wheels.size():
		var wheel := _wheels[i]
		var lift := 0.0
		if wheel.is_in_contact():
			var center := wheel.get_contact_point() + wheel.get_contact_normal() * WHEEL_RADIUS
			lift = maxf((center - wheel.global_position).dot(global_basis.y), 0.0)
		# WHY: VehicleWheel3D reports its center cm too low; lift only the picture.
		_tires[i].global_position = wheel.global_position + global_basis.y * lift
