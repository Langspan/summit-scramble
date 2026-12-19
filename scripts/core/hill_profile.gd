## The shape of the endless hill, seen from the side: height (m) at each x (m).
## Flat start, a gentle first bump, then bumps that grow the farther you get.
## The same world_seed always makes the same hill, so tests are repeatable.
class_name HillProfile
extends RefCounted

const FLAT_UNTIL := 12.0
const CLIMB := 0.05
const FIRST_BUMP := 0.5
const BUMP_GROWTH := 0.026
const BIGGEST_BUMP := 5.0
const WOBBLE := 0.45
const WOBBLE_FADE_IN := 60.0
const WOBBLE_FREQUENCY := 0.035

var world_seed: int
var _noise := FastNoiseLite.new()


func _init(seed_number: int = 1) -> void:
	world_seed = seed_number
	_noise.seed = seed_number
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = WOBBLE_FREQUENCY


func height_at(x: float) -> float:
	if x < FLAT_UNTIL:
		return 0.0
	var d := x - FLAT_UNTIL
	var size := minf(FIRST_BUMP + d * BUMP_GROWTH, BIGGEST_BUMP)
	var big_bumps := size * (1.0 - cos(d * 0.16)) * 0.5
	var small_bumps := 0.35 * size * (1.0 - cos(d * 0.41)) * 0.5
	var fade_in := minf(d / WOBBLE_FADE_IN, 1.0)
	var wobble := WOBBLE * size * fade_in * _noise.get_noise_1d(d)
	return CLIMB * d + big_bumps + small_bumps + wobble
