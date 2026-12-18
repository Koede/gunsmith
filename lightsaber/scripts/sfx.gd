class_name Sfx
extends RefCounted
## Synthesised sounds (no audio files): idle hum loop, ignite, retract and clash.

const SR := 22000

static func _wav(s: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(s.size() * 2)
	for i in range(s.size()):
		bytes.encode_s16(i * 2, int(clampf(s[i], -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = s.size()
	return w

static func hum() -> AudioStreamWAV:
	# 1 second loop; every partial is a whole number of cycles so it loops without a click.
	var n := SR
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(n):
		var t := float(i) / SR
		var v := 0.50 * sin(TAU * 100.0 * t) + 0.36 * sin(TAU * 102.0 * t) + 0.22 * sin(TAU * 200.0 * t + 0.6)
		v += 0.10 * sin(TAU * 303.0 * t) + 0.07 * sin(TAU * 51.0 * t) + rng.randf_range(-0.03, 0.03)
		s[i] = v * 0.55
	return _wav(s, true)

static func ignite() -> AudioStreamWAV:
	var dur := 0.6
	var n := int(SR * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var ph := 0.0
	for i in range(n):
		var t := float(i) / n
		var f := 70.0 + 360.0 * t * t + 60.0 * t
		ph += TAU * f / SR
		var env := minf(1.0, t * 30.0) * (1.0 - 0.35 * t)
		var v := sin(ph) + 0.5 * sin(2.0 * ph) + 0.3 * sin(3.0 * ph)
		v += rng.randf_range(-1, 1) * 0.25 * (1.0 - t)
		s[i] = v * env * 0.35
	return _wav(s, false)

static func retract() -> AudioStreamWAV:
	var fwd := ignite()
	var d := fwd.data
	var n := d.size() / 2
	var out := PackedByteArray()
	out.resize(d.size())
	for i in range(n):
		out.encode_s16(i * 2, d.decode_s16((n - 1 - i) * 2))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.data = out
	return w

static func clash() -> AudioStreamWAV:
	var dur := 0.45
	var n := int(SR * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	var lp := 0.0
	for i in range(n):
		var t := float(i) / SR
		lp += (rng.randf_range(-1, 1) - lp) * 0.55
		var v := lp * exp(-t * 12.0) * 1.4
		for k in range(1, 6):
			v += sin(TAU * 140.0 * k * t) / k * exp(-t * 6.0) * 0.35
		v += sin(TAU * 1850.0 * t + sin(TAU * 40.0 * t) * 3.0) * exp(-t * 18.0) * 0.5
		s[i] = v * 0.5
	return _wav(s, false)
