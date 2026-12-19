## Follows the truck from the side and a little above, looking ahead,
## and zooms out a little at speed.
class_name FollowCamera
extends Camera3D

const LOOK_AHEAD := 3.0
const ZOOM_PER_SPEED := 0.25
const FOLLOW_RATE := 4.0
const SNAP_DISTANCE := 30.0

@export var target: PickupTruck


func _ready() -> void:
	global_position = _goal()


func _process(delta: float) -> void:
	var goal := _goal()
	if global_position.distance_to(goal) > SNAP_DISTANCE:
		global_position = goal
	global_position = global_position.lerp(goal, 1.0 - exp(-FOLLOW_RATE * delta))
	var height := target.tuning.camera_height
	look_at(global_position + Vector3(0.0, -height, -_distance()))


func _goal() -> Vector3:
	var focus := target.global_position + Vector3(LOOK_AHEAD, 0.5, 0.0)
	return focus + Vector3(0.0, target.tuning.camera_height, _distance())


func _distance() -> float:
	return target.tuning.camera_distance + target.linear_velocity.length() * ZOOM_PER_SPEED
