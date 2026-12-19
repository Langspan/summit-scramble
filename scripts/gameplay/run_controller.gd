## One run of the core loop: counts the farthest distance, notices when the
## truck is stuck upside down, and restarts instantly (R, or after a flip).
class_name RunController
extends Node

const FLIP_SECONDS := 1.5

@export var truck: PickupTruck

var distance_m := 0
var upside_down_seconds := 0.0
var runs := 1
var _start: Transform3D


func _ready() -> void:
	_start = truck.global_transform


func _physics_process(delta: float) -> void:
	distance_m = maxi(distance_m, int(truck.global_position.x - _start.origin.x))
	if truck.global_basis.y.y < 0.0:
		upside_down_seconds += delta
	else:
		upside_down_seconds = 0.0
	if upside_down_seconds > FLIP_SECONDS:
		restart()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart()


func restart() -> void:
	runs += 1
	distance_m = 0
	upside_down_seconds = 0.0
	truck.linear_velocity = Vector3.ZERO
	truck.angular_velocity = Vector3.ZERO
	truck.global_transform = _start
