## Where coins and fuel cans go on each 100 m piece of hill. Coins come in
## rows that follow the ground; fuel cans get a little farther apart each time.
class_name PickupLayout
extends RefCounted

const COIN_ROWS_PER_CHUNK := 2
const COINS_PER_ROW := 6
const COIN_SPACING := 1.8
const COIN_HEIGHT := 1.0
const NO_COINS_BEFORE := 20.0
const FIRST_FUEL := 150.0
const FUEL_GAP := 175.0
const FUEL_GAP_GROWTH := 25.0
const FUEL_HEIGHT := 0.8


## Distance of the nth fuel can (0 = first).
static func fuel_x(n: int) -> float:
	return FIRST_FUEL + n * FUEL_GAP + FUEL_GAP_GROWTH * n * (n - 1) / 2.0


static func place(chunk: Node3D, from: float, length: float, profile: HillProfile) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(profile.world_seed, int(from), 77))
	var slot := length / COIN_ROWS_PER_CHUNK
	for row in COIN_ROWS_PER_CHUNK:
		var start := from + row * slot + rng.randf_range(5.0, slot - COINS_PER_ROW * COIN_SPACING)
		if start < NO_COINS_BEFORE:
			continue
		for i in COINS_PER_ROW:
			var x := start + i * COIN_SPACING
			_add(chunk, Pickup.Kind.COIN, i, Vector3(x, profile.height_at(x) + COIN_HEIGHT, 0.0))
	var n := 0
	while fuel_x(n) < from + length:
		var x := fuel_x(n)
		if x >= from:
			_add(chunk, Pickup.Kind.FUEL, 0, Vector3(x, profile.height_at(x) + FUEL_HEIGHT, 0.0))
		n += 1


static func _add(chunk: Node3D, kind: Pickup.Kind, note: int, at: Vector3) -> void:
	var pickup := Pickup.new()
	pickup.kind = kind
	pickup.note = note
	pickup.position = at
	chunk.add_child(pickup)
