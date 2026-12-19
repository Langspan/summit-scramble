## One run of the core loop: distance, best, coins, fuel, air cheers, and the
## instant restart (R, after a flip, or after running out of fuel).
class_name RunController
extends Node

## Something to cheer about, like "Big air!" or "Flip!", with bonus coins.
signal cheered(text: String, bonus_coins: int)
## A new run began (after R, a flip or running out of fuel).
signal restarted

## Seconds upside down, or tipped over and stuck, before a new run starts.
const FLIP_SECONDS := 1.5
const TIPPED_UP := 0.5
const OUT_OF_FUEL_SECONDS := 2.0
const STOPPED_SPEED := 0.4
## Seconds of full gas a full tank lasts. Fuel only burns while pressing gas.
const TANK_SECONDS := 25.0
const LOW_FUEL := 0.25
const BIG_AIR_SECONDS := 0.9
const BIG_AIR_BONUS := 2
const FLIP_BONUS := 5
const FLIP_NAMES: Array[String] = ["Flip!", "Double flip!", "Triple flip!", "Mega flip!"]

@export var truck: PickupTruck

var distance_m := 0
var best_m := 0
## The best distance when this run started: the one to beat (where the flag is).
var previous_best_m := 0
var coins := 0
var total_coins := 0
var fuel := 1.0
var tipped_seconds := 0.0
var out_of_fuel_seconds := 0.0
var runs := 1
var _start: Transform3D
var _saved_best_m := 0
var _unsaved_coins := 0
var _air_spin := 0.0


## Cheer text and bonus coins for a landing (empty text = nothing to cheer).
static func cheer_for(air_seconds: float, air_spin: float) -> Array:
	var flips := int((absf(air_spin) + 0.6) / TAU)
	if flips > 0:
		var name_index := mini(flips, FLIP_NAMES.size()) - 1
		return [FLIP_NAMES[name_index], FLIP_BONUS * flips]
	if air_seconds >= BIG_AIR_SECONDS:
		return ["Big air!", BIG_AIR_BONUS]
	return ["", 0]


func _ready() -> void:
	_start = truck.global_transform
	var data := SaveStore.load_data()
	best_m = int(data.best_distance_m)
	previous_best_m = best_m
	_saved_best_m = best_m
	total_coins = data.coins
	truck.picked_up.connect(_on_picked_up)
	truck.landed.connect(_on_landed)


func _physics_process(delta: float) -> void:
	distance_m = maxi(distance_m, int(truck.global_position.x - _start.origin.x))
	best_m = maxi(best_m, distance_m)
	fuel = maxf(fuel - Input.get_action_strength("gas") * delta / TANK_SECONDS, 0.0)
	truck.out_of_fuel = fuel <= 0.0
	if not truck.is_on_ground():
		_air_spin += truck.angular_velocity.z * delta
	var stopped := truck.linear_velocity.length() < STOPPED_SPEED
	var up := truck.global_basis.y.y
	if up < 0.0 or (up < TIPPED_UP and stopped):
		tipped_seconds += delta
	else:
		tipped_seconds = 0.0
	if truck.out_of_fuel and stopped:
		out_of_fuel_seconds += delta
	else:
		out_of_fuel_seconds = 0.0
	if tipped_seconds > FLIP_SECONDS or out_of_fuel_seconds > OUT_OF_FUEL_SECONDS:
		restart()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart()


func _exit_tree() -> void:
	_save_progress()


func is_new_best() -> bool:
	return previous_best_m > 0 and distance_m > previous_best_m


func is_low_on_fuel() -> bool:
	return fuel < LOW_FUEL


func restart() -> void:
	_save_progress()
	previous_best_m = best_m
	runs += 1
	distance_m = 0
	coins = 0
	fuel = 1.0
	tipped_seconds = 0.0
	out_of_fuel_seconds = 0.0
	_air_spin = 0.0
	truck.out_of_fuel = false
	truck.teleport(_start)
	get_tree().call_group("pickup", "reset")
	restarted.emit()


func _add_coins(amount: int) -> void:
	coins += amount
	total_coins += amount
	_unsaved_coins += amount


func _on_picked_up(kind: int) -> void:
	if kind == Pickup.Kind.COIN:
		_add_coins(1)
	elif kind == Pickup.Kind.FUEL:
		fuel = 1.0


func _on_landed(_impact: float, air_seconds: float) -> void:
	var upright := truck.global_basis.y.y > 0.5
	var cheer := cheer_for(air_seconds, _air_spin)
	_air_spin = 0.0
	if upright and cheer[0] != "":
		_add_coins(cheer[1])
		cheered.emit(cheer[0], cheer[1])


func _save_progress() -> void:
	if best_m <= _saved_best_m and _unsaved_coins == 0:
		return
	var data := SaveStore.load_data()
	data.best_distance_m = maxf(data.best_distance_m, best_m)
	data.coins += _unsaved_coins
	SaveStore.save_data(data)
	_saved_best_m = best_m
	_unsaved_coins = 0
