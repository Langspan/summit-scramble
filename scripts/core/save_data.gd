## Everything the game remembers between sessions. Plain data, no nodes.
## To add a field: add the var, write it in to_dict(), read it in from_dict(),
## bump VERSION and add a step in migrate().
class_name SaveData
extends RefCounted

const VERSION := 1
const DEFAULT_VEHICLES: Array[String] = ["buggy"]

var best_distance_m: float = 0.0
var coins: int = 0
var unlocked_vehicles: Array[String] = DEFAULT_VEHICLES.duplicate()


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"best_distance_m": best_distance_m,
		"coins": coins,
		"unlocked_vehicles": unlocked_vehicles.duplicate(),
	}


static func from_dict(raw: Dictionary) -> SaveData:
	var d := migrate(raw)
	var data := SaveData.new()
	data.best_distance_m = maxf(_as_float(d.get("best_distance_m"), 0.0), 0.0)
	data.coins = maxi(int(_as_float(d.get("coins"), 0.0)), 0)
	data.unlocked_vehicles = _as_string_array(d.get("unlocked_vehicles"), DEFAULT_VEHICLES)
	return data


static func migrate(raw: Dictionary) -> Dictionary:
	var d := raw.duplicate(true)
	d["version"] = VERSION
	return d


static func _as_float(value: Variant, fallback: float) -> float:
	if value is float or value is int:
		var f := float(value)
		return f if is_finite(f) else fallback
	return fallback


static func _as_string_array(value: Variant, fallback: Array[String]) -> Array[String]:
	var out: Array[String] = []
	if value is Array:
		for item: Variant in value:
			if item is String and not out.has(item):
				out.append(item)
	return out if not out.is_empty() else fallback.duplicate()
