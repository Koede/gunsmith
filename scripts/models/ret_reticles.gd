extends RefCounted
## Sight pictures. Each is a thin etched disc in the YZ plane with radius 10, seen from the shooter's side (-X).
## Coordinates here are [across, up]; dark lines are etched, glowing ones are lit.

const T := 0.35

static func _rim(d: Draw, zone := "steel_dark") -> void:
	d.z(zone).tube(-0.9, 0.9, 10, 9.1, 0, 0, 0.2)

static func _bar(d: Draw, u0: float, u1: float, v0: float, v1: float) -> void:
	d.box(-T, T, v0, v1, u0, u1, 0.05)

## Line from a to b, w wide.
static func _line(d: Draw, a: Vector2, b: Vector2, w: float) -> void:
	var m := (a + b) * 0.5
	d.sec(Draw.oblong(m.x, m.y, a.distance_to(b) + w * 0.5, w, rad_to_deg((b - a).angle())), -T, T, 0.05)

static func _dot(d: Draw, u: float, v: float, r: float) -> void:
	d.sec(d.circ(u, v, r, 14), -T, T, 0.05)

static func _arc(d: Draw, r: float, w: float, a0: float, a1: float, u := 0.0, v := 0.0) -> void:
	var n := maxi(4, int(absf(a1 - a0) / 12))
	var o := []
	for i in n + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / n))
		o.append_array([u + cos(a) * (r + w * 0.5), v + sin(a) * (r + w * 0.5), 0])
	for i in n + 1:
		var a := deg_to_rad(lerpf(a1, a0, float(i) / n))
		o.append_array([u + cos(a) * (r - w * 0.5), v + sin(a) * (r - w * 0.5), 0])
	d.sec(o, -T, T, 0.03)

static func ret_plain_crosshair(d: Draw) -> void:
	_rim(d)
	d.z("mark_white")
	_bar(d, -9.2, 9.2, -0.17, 0.17)
	_bar(d, -0.17, 0.17, -9.2, 9.2)

static func ret_duplex(d: Draw) -> void:
	_rim(d, "nickel")
	d.z("mark_white")
	for s in [1.0, -1.0]:
		_bar(d, minf(4 * s, 9.2 * s), maxf(4 * s, 9.2 * s), -0.6, 0.6)
		_bar(d, -0.6, 0.6, minf(4 * s, 9.2 * s), maxf(4 * s, 9.2 * s))
	_bar(d, -4, 4, -0.12, 0.12)
	_bar(d, -0.12, 0.12, -4, 4)

static func ret_drop_ladder(d: Draw) -> void:
	_rim(d, "brass")
	d.z("glow_red")
	_line(d, Vector2(-2, 2), Vector2(0, 4), 0.5)
	_line(d, Vector2(2, 2), Vector2(0, 4), 0.5)
	d.z("mark_white")
	_bar(d, -0.14, 0.14, -9.2, 1.6)
	for i in 5:
		var w := 3.6 - i * 0.55
		_bar(d, -w, w, -0.2 - i * 1.9, 0.12 - i * 1.9)

static func ret_dot_ladder(d: Draw) -> void:
	_rim(d)
	d.z("glow_green")
	_dot(d, 0, 0, 0.55)
	d.z("mark_white")
	for i in range(1, 5):
		for s in [1.0, -1.0]:
			_dot(d, i * 1.8 * s, 0, 0.38)
			_dot(d, 0, i * 1.8 * s, 0.38)
	for s in [1.0, -1.0]:
		_bar(d, minf(8 * s, 9.2 * s), maxf(8 * s, 9.2 * s), -0.4, 0.4)

static func ret_holdover_tree(d: Draw) -> void:
	_rim(d)
	d.z("mark_white")
	_bar(d, -9.2, 9.2, 1.9, 2.1)
	_bar(d, -0.1, 0.1, -9.2, 9.2)
	for r in 6:
		var n := r + 1
		for k in range(-n, n + 1):
			if k != 0:
				_dot(d, k * 1.05, 0.6 - r * 1.4, 0.2)
		_bar(d, -0.7, 0.7, 0.5 - r * 1.4, 0.7 - r * 1.4)
	for k in range(-7, 8):
		_bar(d, k * 1.1 - 0.07, k * 1.1 + 0.07, 1.4, 2.6)

static func ret_ring_dot(d: Draw) -> void:
	_rim(d)
	d.z("glow_red")
	_arc(d, 5.6, 0.7, 0, 360)
	_dot(d, 0, 0, 0.8)
	for i in 4:
		var v := Vector2.from_angle(i * PI / 2)
		_line(d, v * 6, v * 7.4, 0.7)

static func ret_chevron(d: Draw) -> void:
	_rim(d)
	d.z("glow_red").sec([0, 2.4, 0, 3.4, -2.6, 0, 2.2, -2.6, 0, 0, 0.6, 0, -2.2, -2.6, 0, -3.4, -2.6, 0], -T, T, 0.05)
	d.z("mark_white")
	_bar(d, -9.2, -5.4, -0.2, 0.2)
	_bar(d, 5.4, 9.2, -0.2, 0.2)
	_bar(d, -0.2, 0.2, -9.2, -4.6)

static func ret_horseshoe(d: Draw) -> void:
	_rim(d, "copper")
	d.z("glow_amber")
	_arc(d, 5, 1.7, -40, 220)
	_dot(d, 0, 0, 0.7)

static func ret_lead_segments(d: Draw) -> void:
	_rim(d)
	d.z("glow_green")
	_dot(d, 0, 0, 0.7)
	for s in [0.0, 180.0]:
		_arc(d, 3.4, 0.6, s - 38, s + 38)
		_arc(d, 5.6, 0.6, s - 28, s + 28)
		_arc(d, 7.8, 0.6, s - 20, s + 20)

static func ret_hairline_cross(d: Draw) -> void:
	_rim(d, "steel_bright")
	d.z("glow_blue")
	_bar(d, -9.2, 9.2, -0.06, 0.06)
	_bar(d, -0.06, 0.06, -9.2, 9.2)
	for i in range(1, 9):
		for s in [1.0, -1.0]:
			_bar(d, i * s - 0.04, i * s + 0.04, -0.4, 0.4)

static func ret_pin_dot(d: Draw) -> void:
	_rim(d)
	d.z("glow_red")
	_dot(d, 0, 0, 1.0)
	d.z("steel_dark")
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90).box(-0.3, 0.3, 8.2, 9.2, -0.4, 0.4, 0.1).home()

static func ret_post_tip(d: Draw) -> void:
	_rim(d, "brass")
	d.z("mark_white").sec([-1.3, -9.1, 0, 1.3, -9.1, 0, 1.3, -2, 0, 0, 0.4, 0, -1.3, -2, 0], -T, T, 0.05)
	_bar(d, -9.2, -3.4, -0.5, 0.5)
	_bar(d, 3.4, 9.2, -0.5, 0.5)

static func ret_heat_overlay(d: Draw) -> void:
	_rim(d)
	var z := ["glow_blue", "glow_violet", "glow_red", "glow_amber"]
	for i in 4:
		for q in 4:
			d.z(z[i])
			_arc(d, 8.0 - i * 1.6, 0.9, q * 90 + 14 + i * 5, q * 90 + 76 - i * 5)
	d.z("mark_white")
	for i in 4:
		var v := Vector2.from_angle(i * PI / 2)
		_line(d, v * 1.4, v * 9, 0.22)

static func ret_bracket_box(d: Draw) -> void:
	_rim(d)
	d.z("glow_amber")
	for u in [1.0, -1.0]:
		for v in [1.0, -1.0]:
			_bar(d, minf(4.6 * u, 6.2 * u) - (2.2 if u > 0 else 0.0), maxf(4.6 * u, 6.2 * u) + (2.2 if u < 0 else 0.0), minf(5.0 * v, 5.6 * v), maxf(5.0 * v, 5.6 * v))
			_bar(d, minf(5.6 * u, 6.2 * u), maxf(5.6 * u, 6.2 * u), minf(2.6 * v, 5.6 * v), maxf(2.6 * v, 5.6 * v))
	d.z("mark_white")
	_bar(d, -1.2, 1.2, -0.14, 0.14)
	_bar(d, -0.14, 0.14, -1.2, 1.2)
	for i in 3:
		_bar(d, -5.6, -4.6 + i * 0.4, -2.0 + i * 2 - 0.1, -2.0 + i * 2 + 0.1)

static func ret_wind_grid(d: Draw) -> void:
	_rim(d, "alu")
	d.z("mark_white")
	_bar(d, -0.1, 0.1, -9.2, 9.2)
	for r in 3:
		for k in range(1, 5):
			for s in [1.0, -1.0]:
				_dot(d, k * 1.9 * s, 2.6 - r * 2.6, 0.42 - r * 0.07)
	d.z("glow_blue")
	for s in [1.0, -1.0]:
		_line(d, Vector2(6.4 * s, -6), Vector2(3 * s, -6), 0.4)
		_line(d, Vector2(6.4 * s, -6), Vector2(5 * s, -5), 0.4)
		_line(d, Vector2(6.4 * s, -6), Vector2(5 * s, -7), 0.4)
	_dot(d, 0, 0, 0.6)

static func ret_tri_family_marks(d: Draw) -> void:
	_rim(d)
	d.z("mark_white")
	_dot(d, 0, 0, 0.5)
	var z := ["glow_red", "glow_green", "glow_blue"]
	for i in 3:
		var a := deg_to_rad(-150.0 + i * 60)
		var v := Vector2(cos(a), sin(a))
		var n := Vector2(-v.y, v.x)
		d.z(z[i])
		_line(d, v * 1.4, v * 8.6, 0.24)
		for k in 4:
			_line(d, v * (2.6 + k * 1.7) - n * (1.3 - k * 0.2), v * (2.6 + k * 1.7) + n * (1.3 - k * 0.2), 0.3)

static func ret_reticle_swap_kit(d: Draw) -> void:
	_rim(d, "nickel")
	d.z("glow_red")
	_dot(d, 0, 0, 0.8)
	_arc(d, 4.4, 0.5, 0, 360)
	# the two spare discs fan out behind the one in use
	d.z("steel_dark").cx(-3.4, 2.4, 1.2, -10.4, 0, 0.3)
	for i in 2:
		var s := 1.0 if i else -1.0
		d.at(-1.4 - i * 1.3, -10.4, 0, 26 * s).z("copper" if i else "brass").tube(-0.4, 0.4, 9.6, 8.6, 10.4, 0, 0.1)
		d.z("glow_green" if i else "glow_blue")
		if i:
			d.box(-0.3, 0.3, 10.2, 10.6, -8.6, 8.6, 0.05).box(-0.3, 0.3, 1.8, 19, -0.2, 0.2, 0.05)
		else:
			d.sec([0, 13, 0, 3.4, 8, 0, 2.2, 8, 0, 0, 11, 0, -2.2, 8, 0, -3.4, 8, 0], -0.3, 0.3, 0.05)
		d.home()
