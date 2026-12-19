## One run of the core loop: counts the farthest distance, remembers the best
## one in the save, notices when the truck is stuck upside down, and restarts
## instantly (R, or after a flip).
class_name RunController
extends Node

const FLIP_SECONDS := 1.5

@export var truck: PickupTruck

var distance_m := 0
var best_m := 0
## The best distance when this run started: the one to beat (where the flag is).
var previous_best_m := 0
var upside_down_seconds := 0.0
var runs := 1
var _start: Transform3D
var _saved_best_m := 0


func _ready() -> void:
	_start = truck.global_transform
	best_m = int(SaveStore.load_data().best_distance_m)
	previous_best_m = best_m
	_saved_best_m = best_m


func _physics_process(delta: float) -> void:
	distance_m = maxi(distance_m, int(truck.global_position.x - _start.origin.x))
	best_m = maxi(best_m, distance_m)
	if truck.global_basis.y.y < 0.0:
		upside_down_seconds += delta
	else:
		upside_down_seconds = 0.0
	if upside_down_seconds > FLIP_SECONDS:
		restart()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart()


func _exit_tree() -> void:
	_save_best()


func is_new_best() -> bool:
	return previous_best_m > 0 and distance_m > previous_best_m


func restart() -> void:
	_save_best()
	previous_best_m = best_m
	runs += 1
	distance_m = 0
	upside_down_seconds = 0.0
	truck.linear_velocity = Vector3.ZERO
	truck.angular_velocity = Vector3.ZERO
	truck.global_transform = _start


func _save_best() -> void:
	if best_m <= _saved_best_m:
		return
	var data := SaveStore.load_data()
	data.best_distance_m = maxf(data.best_distance_m, best_m)
	SaveStore.save_data(data)
	_saved_best_m = best_m
