## Makes the game's sounds from math, so we need no audio files or licenses.
## Every sound is a short mono 16-bit AudioStreamWAV.
class_name SoundSynth
extends RefCounted

const RATE := 22050


## A bright bell "ding" for coins.
static func chime(frequency: float = 1318.5) -> AudioStreamWAV:
	return _make(
		0.45,
		func(t: float) -> float:
			var ring := sin(TAU * frequency * t) + 0.4 * sin(TAU * frequency * 2.0 * t)
			return ring * exp(-t * 9.0) * 0.45
	)


## A rising "bloop-bloop" for the fuel can.
static func gulp() -> AudioStreamWAV:
	return _make(
		0.35,
		func(t: float) -> float:
			var pitch := 300.0 + 900.0 * t + 120.0 * sin(TAU * 14.0 * t)
			return sin(TAU * pitch * t) * exp(-t * 4.0) * 0.5
	)


## A cartoon "bonk" for landing on your head.
static func bonk() -> AudioStreamWAV:
	return _make(
		0.4,
		func(t: float) -> float:
			var pitch := 420.0 * exp(-t * 6.0) + 90.0
			return sin(TAU * pitch * t) * exp(-t * 7.0) * 0.8
	)


## A soft low thump for hard landings.
static func thump() -> AudioStreamWAV:
	return _make(
		0.25,
		func(t: float) -> float:
			return sin(TAU * (70.0 + 60.0 * exp(-t * 20.0)) * t) * exp(-t * 14.0) * 0.9
	)


## A happy three-note "ta-da" for cheers.
static func tada() -> AudioStreamWAV:
	var notes: Array[float] = [784.0, 988.0, 1175.0]
	return _make(
		0.6,
		func(t: float) -> float:
			var index := mini(int(t / 0.12), notes.size() - 1)
			var local := t - index * 0.12
			return sin(TAU * notes[index] * t) * exp(-local * 5.0) * 0.35
	)


## A seamless loop of a putt-putt engine (pitch it up with speed).
static func engine_loop() -> AudioStreamWAV:
	var stream := _make(
		0.5,
		func(t: float) -> float:
			var base := 56.0
			var buzz := sin(TAU * base * t) + 0.5 * sin(TAU * base * 2.0 * t + 0.3)
			buzz += 0.25 * sin(TAU * base * 3.0 * t + 1.1)
			var putt := 0.6 + 0.4 * absf(sin(TAU * base * 0.25 * t))
			return buzz * putt * 0.22
	)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(0.5 * RATE)
	return stream


static func _make(seconds: float, wave: Callable) -> AudioStreamWAV:
	var count := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var sample: float = wave.call(float(i) / RATE)
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
