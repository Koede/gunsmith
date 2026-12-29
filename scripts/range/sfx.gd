class_name Sfx
extends Node
## The range's sounds, made from noise and sine waves. tools/bake_range.gd writes them to content/base/range
## once, because working them out takes a phone too long.

const RATE := 22050
const NAMES := ["bang", "cough", "ring", "click", "rack", "mag", "case", "thud", "card", "clank", "glass", "splat", "boom", "whistle", "pop"]
const DIR := "res://content/base/range/"

var _players: Array = []
var _next := 0
var _cache := {}

func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

## Everything in memory before the first shot, so that no sound comes late.
func warm() -> void:
	for n in NAMES:
		if not _cache.has(n):
			_cache[n] = load(DIR + n + ".res") if ResourceLoader.exists(DIR + n + ".res") else make(n)

func play(name: String, volume_db := 0.0, pitch := 1.0) -> void:
	if not _cache.has(name):
		_cache[name] = load(DIR + name + ".res") if ResourceLoader.exists(DIR + name + ".res") else make(name)
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _cache[name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()

## A shot: louder and deeper for a big round, a short cough with a suppressor.
func shot(noise: float, damage: float, suppressed: bool) -> void:
	play("cough" if suppressed else "bang", clampf(-22.0 + noise * 0.24, -20.0, 0.0), clampf(1.35 - damage * 0.005, 0.6, 1.3) * randf_range(0.96, 1.04))

static func make(name: String) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name)
	var secs: float = {"bang": 0.7, "cough": 0.22, "ring": 1.4, "click": 0.05, "rack": 0.22, "mag": 0.16, "case": 0.25, "thud": 0.12, "card": 0.3, "clank": 0.35, "glass": 0.6, "splat": 0.35, "boom": 1.6, "whistle": 0.65, "pop": 0.08}.get(name, 0.1)
	var n := int(secs * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var low := 0.0
	var low2 := 0.0
	for i in n:
		var t := float(i) / RATE
		var w := rng.randf_range(-1.0, 1.0)
		var v := 0.0
		match name:
			"bang":
				low = lerpf(low, w, 0.35)
				low2 = lerpf(low2, w, 0.05)
				v = w * exp(-t * 90.0) + low * 0.9 * exp(-t * 26.0) + low2 * 2.2 * exp(-t * 7.0) + sin(TAU * 62.0 * t) * 0.7 * exp(-t * 16.0)
			"cough":
				low = lerpf(low, w, 0.22)
				v = low * 1.3 * exp(-t * 34.0) + sin(TAU * 110.0 * t) * 0.35 * exp(-t * 30.0)
			"ring":
				for k in [[1870.0, 0.5, 3.0], [2950.0, 0.3, 4.5], [4430.0, 0.22, 7.0], [812.0, 0.25, 9.0]]:
					v += sin(TAU * k[0] * t) * k[1] * exp(-t * k[2])
				v += w * 0.5 * exp(-t * 200.0)
			"click":
				v = w * exp(-t * 260.0) * 0.8 + sin(TAU * 2400.0 * t) * 0.3 * exp(-t * 180.0)
			"rack":
				for at in [0.0, 0.11]:
					if t >= at:
						v += (w * 0.7 + sin(TAU * 1300.0 * t) * 0.3) * exp(-(t - at) * 75.0)
			"mag":
				low = lerpf(low, w, 0.4)
				v = low * exp(-t * 48.0) + sin(TAU * 340.0 * t) * 0.4 * exp(-t * 50.0)
			"case":
				for at in [0.0, 0.09, 0.15]:
					if t >= at:
						v += sin(TAU * (5200.0 + at * 4000.0) * t) * 0.35 * exp(-(t - at) * 60.0)
			"thud":
				low = lerpf(low, w, 0.15)
				v = low * 1.6 * exp(-t * 45.0)
			"clank":
				for k in [[1240.0, 0.4, 22.0], [2210.0, 0.25, 26.0], [3890.0, 0.2, 34.0]]:
					v += sin(TAU * k[0] * t) * k[1] * exp(-t * k[2])
				v += w * 0.6 * exp(-t * 120.0)
			"glass":
				v = w * 0.7 * exp(-t * 55.0)
				for k in [[0.0, 3100.0], [0.03, 4700.0], [0.07, 3900.0], [0.12, 5600.0], [0.19, 4300.0], [0.27, 6100.0]]:
					if t >= k[0]:
						v += sin(TAU * k[1] * t) * 0.3 * exp(-(t - k[0]) * 32.0)
			"splat":
				low = lerpf(low, w, 0.08)
				v = low * 2.6 * exp(-t * 20.0) * (0.7 + 0.3 * sin(TAU * 31.0 * t))
			"boom":
				low = lerpf(low, w, 0.12)
				low2 = lerpf(low2, w, 0.02)
				v = w * 0.6 * exp(-t * 60.0) + low * 1.5 * exp(-t * 9.0) + low2 * 4.5 * exp(-t * 3.2) + sin(TAU * 44.0 * t) * 0.6 * exp(-t * 5.0)
			"whistle":                       # up and down again, a little unsteady
				var f := 1500.0 + 900.0 * sin(PI * minf(t / 0.55, 1.0)) + 25.0 * sin(TAU * 28.0 * t)
				low += TAU * f / RATE
				v = (sin(low) * 0.4 + w * 0.05) * smoothstep(0.0, 0.05, t) * smoothstep(0.62, 0.5, t)
			"pop":
				low += TAU * (420.0 + 2600.0 * t * 12.0) / RATE
				v = sin(low) * exp(-t * 55.0) * 0.9 + w * 0.25 * exp(-t * 220.0)
			"card":
				v = sin(TAU * (660.0 if t < 0.12 else 880.0) * t) * 0.35 * exp(-fmod(t, 0.12) * 12.0)
		data.encode_s16(i * 2, int(clampf(v * 0.8, -1.0, 1.0) * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s
