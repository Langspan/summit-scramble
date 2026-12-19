## Follows the truck from the side and a little above, looking ahead,
## and zooms out a little at speed.
class_name FollowCamera
extends Camera3D

const LOOK_AHEAD := 3.0
const ZOOM_PER_SPEED := 0.25
const FOLLOW_RATE := 4.0
const SNAP_DISTANCE := 30.0
const SHAKE_FROM_IMPACT := 3.0
const SHAKE_PER_IMPACT := 0.08
const MAX_SHAKE := 0.35
const SHAKE_DECAY := 1.8

@export var target: PickupTruck

## How shaken the camera is, 0 to 1. Hard landings add some; it fades quickly.
var trauma := 0.0


func _ready() -> void:
	global_position = _goal()
	target.landed.connect(_on_landed)


func _process(delta: float) -> void:
	var goal := _goal()
	if global_position.distance_to(goal) > SNAP_DISTANCE:
		global_position = goal
	global_position = global_position.lerp(goal, 1.0 - exp(-FOLLOW_RATE * delta))
	var height := target.tuning.camera_height
	look_at(global_position + Vector3(0.0, -height, -_distance()))
	trauma = maxf(trauma - SHAKE_DECAY * delta, 0.0)
	var shake := trauma * trauma * MAX_SHAKE
	h_offset = randf_range(-shake, shake)
	v_offset = randf_range(-shake, shake)


func _on_landed(impact: float, _air_seconds: float) -> void:
	trauma = minf(trauma + maxf(impact - SHAKE_FROM_IMPACT, 0.0) * SHAKE_PER_IMPACT, 1.0)


func _goal() -> Vector3:
	var focus := target.global_position + Vector3(LOOK_AHEAD, 0.5, 0.0)
	return focus + Vector3(0.0, target.tuning.camera_height, _distance())


func _distance() -> float:
	return target.tuning.camera_distance + target.linear_velocity.length() * ZOOM_PER_SPEED
