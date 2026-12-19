## The shape of the hill, seen from the side: height (m) at each x (m).
## Flat start, a gentle first bump, then bumps that grow the farther you get.
class_name HillProfile
extends RefCounted

const START_X := -30.0
const END_X := 800.0
const FLAT_UNTIL := 12.0
const CLIMB := 0.05
const FIRST_BUMP := 0.5
const BUMP_GROWTH := 0.018
const BIGGEST_BUMP := 4.0


static func height_at(x: float) -> float:
	if x < FLAT_UNTIL:
		return 0.0
	var d := x - FLAT_UNTIL
	var size := minf(FIRST_BUMP + d * BUMP_GROWTH, BIGGEST_BUMP)
	var big_bumps := size * (1.0 - cos(d * 0.16)) * 0.5
	var small_bumps := 0.35 * size * (1.0 - cos(d * 0.41)) * 0.5
	return CLIMB * d + big_bumps + small_bumps
