extends RefCounted
## Furniture for pump guns and knobs for bolt guns.
## Pump parts: x=0 is the rear face, the tube magazine (12.5 mm radius) runs along the X axis, the barrel is 27 mm above it.
## Knobs: the origin is the end of the bolt handle and the knob hangs down local -Y.

const PUMP := [[0.0, 0.0], [0.2, 0.0], [0.42, 1.0], [0.52, 1.0], [0.8, 0.0], [1.0, 0.0]]
const PULL := [[0.0, 0.0], [0.3, 0.0], [0.46, 1.0], [0.56, 1.0], [0.74, 0.0], [1.0, 0.0]]

## Steel tube the furniture is fixed to, with its end nuts. Everything after it moves with the action, up to still().
static func _tube(d: Draw, x1: float) -> void:
	d.move("pump", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)
	d.z("steel_dark").tube(0, x1, 15.4, 12.7, 0, 0, 0.6).tube(-1, 4, 17, 12.7, 0, 0, 0.6).tube(x1 - 4, x1 + 1, 17, 12.7, 0, 0, 0.6)

# Ringed corn-row wood, fattest in the middle, with a slim steel rib on top.
static func hg_pump_slide_forend(d: Draw) -> void:
	_tube(d, 138)
	var p := [6, 14, 6, 17]
	for i in 12:
		var x := 10.0 + i * 10.0
		var r := 20.0 + 3.4 * sin(PI * (i + 0.5) / 12.0)
		p.append_array([x, r - 1.6, x + 2.6, r + 1.0, x + 6.6, r + 1.0, x + 9.0, r - 1.6])
	p.append_array([132, 17, 132, 14, 6, 14])
	d.z("wood").turn(p, 0, 0, 36).still()
	d.slot("rail_cover_1", 46, 0, 24, 90).slot("rail_cover_2", 92, 0, 24, 90).slot("rail_cover_3", 46, 0, -24, -90).slot("rail_cover_4", 92, 0, -24, -90)

# Turned handle standing straight down from a short clamp.
static func chg_pump_cycle_handle(d: Draw) -> void:
	_tube(d, 92)
	d.z("metal").tube(26, 66, 19, 15, 0, 0, 1.4).box(32, 60, -24, -14, -9, 9, 2)
	d.z("wood").at(46, 0, 0).turn_y([-104, 0, -104, 11, -100, 14.5, -92, 14, -86, 11.4, -72, 14.6, -52, 13.4, -38, 11.2, -31, 14.6, -24, 14.6, -22, 12, -22, 0], 0, 0, 30).home()
	d.z("brass").at(46, 0, 0).turn_y([-108, 0, -108, 5, -104, 7, -103, 0], 0, 0, 20).home().still()

# Pale turned pump cut into rows of square kernels.
static func hg_corncob_pump(d: Draw) -> void:
	_tube(d, 122)
	d.z("ivory").tube(6, 116, 18.6, 15, 0, 0, 1.6)
	for i in 9:
		var r := 22.6 if i > 0 and i < 8 else 21.0
		d.z("ivory").knurl("x", 0, 0, 9.4 + i * 11.6, 17.8 + i * 11.6, r, 18, 2.6, 0.9)
	d.still()

# Square block with deep finger steps and a rail under its nose.
static func hg_brick_pump(d: Draw) -> void:
	_tube(d, 126)
	d.z("polymer").sec([-20, -21, 5, 20, -21, 5, 22, 0, 4, 17, 14, 4, -17, 14, 4, -22, 0, 4], 6, 120, 2.4, [d.circ(0, 0, 15, 24)])
	for i in 5:
		d.z("rubber").box2(14 + i * 14, 22 + i * 14, -15, 9, 20.4, 23.4, 1.2)
	d.z("paint_orange").box2(88, 114, -3, 2, 21.4, 22.6, 0.3)
	d.z("metal").at(0, 0, 0, 180).box(70, 118, 19, 23, -9, 9, 1).rail(70, 118, 22.4).home().still()
	d.slot("rail_under", 94, -27.6, 0, 180)

# Alloy half shell on three ribs, open underneath so the tube shows.
static func hg_half_shell_pump(d: Draw) -> void:
	_tube(d, 132)
	for x in [8.0, 62.0, 116.0]:
		d.z("alu").tube(x, x + 9, 21, 15, 0, 0, 1)
	for a in [195.0, 225.0, 255.0, 285.0, 315.0, 345.0]:
		d.z("alu").cx(6, 128, 3.0, sin(deg_to_rad(a)) * 21.4, cos(deg_to_rad(a)) * 21.4, 1.2)
	d.z("paint_red").tube(66, 67.6, 21.6, 20, 0, 0, 0.2).still()

# Short soft pump with a webbing strap that keeps the hand on it.
static func hg_strap_pump(d: Draw) -> void:
	_tube(d, 104)
	d.z("rubber").loft([[6, 0, 0, 18, 18, 2.4], [30, -1, 0, 22, 21.5, 2.6], [76, -1, 0, 22, 21.5, 2.6], [98, 0, 0, 18, 18, 2.4]], 3, 4)
	for i in 6:
		d.at(24 + i * 11.0, -1).z("rubber").turn([-2.4, 20.6, 0, 23.4, 2.4, 20.6], 0, 0, 28, 10).home()
	d.z("fabric").strap([14, -18, 18, -40, 52, -50, 86, -40, 90, -18], 25, 2.4, 6)
	d.z("steel_dark").box(9, 20, -23, -17, -14.5, 14.5, 1).box(84, 95, -23, -17, -14.5, 14.5, 1).still()

# ---------------------------------------------------------------- bolt knobs

static func _turned(d: Draw, zone: String, prof: Array, segs := 28) -> void:
	d.move("handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL)
	d.z("steel_bright").turn_y([-6, 0, -6, 4.6, 1.5, 4.6, 2.5, 3.8, 2.5, 0], 0, 0, 18)
	d.z(zone).turn_y(prof, 0, 0, segs)

# Hollow carbon ball in a brass hoop.
static func chg_bolt_knob_match(d: Draw) -> void:
	_turned(d, "carbon", [-23, 0, -23, 3, -21, 7, -17, 9.6, -13, 10, -9, 8.6, -5.4, 5.4, -4, 0])
	d.z("brass").turn_y([-15.6, 9, -15.6, 10.6, -12.4, 10.6, -12.4, 9, -15.6, 9], 0, 0, 28).still()

# Long polished drop, thin at the neck.
static func chg_teardrop_knob(d: Draw) -> void:
	_turned(d, "nickel", [-34, 0, -33.4, 4, -31, 7.4, -27, 9, -22, 8.4, -15, 6, -8, 4.4, -3, 4.2, -3, 0])
	d.still()

# Flat dished paddle for a whole palm.
static func chg_spoon_knob(d: Draw) -> void:
	_turned(d, "steel_bright", [-9, 0, -9, 4.2, -3, 4.6, -3, 0])
	d.z("steel_bright").solid([-5, -7, 2, 5, -7, 2, 11, -18, 5, 11, -34, 8, 0, -42, 8, -11, -34, 8, -11, -18, 5], -2.6, 2.6, 1.6, [], [[[-6, -18, 4, 6, -18, 4, 6, -32, 5, 0, -36, 5, -6, -32, 5], 1.2, "steel_dark"]], [[[-6, -18, 4, 6, -18, 4, 6, -32, 5, 0, -36, 5, -6, -32, 5], 1.2, "steel_dark"]]).still()

# Big ring for a gloved finger.
static func chg_ring_knob(d: Draw) -> void:
	_turned(d, "metal", [-8, 0, -8, 5.4, -3, 5.4, -3, 0])
	d.z("metal").at(0, -21, 0).turn_z([-3, 10.4, -3, 14, -1.4, 15.4, 1.4, 15.4, 3, 14, 3, 10.4, 1.4, 9.2, -1.4, 9.2, -3, 10.4], 0, 0, 34).home().still()

# Walnut acorn with a checkered brass cap.
static func chg_acorn_knob(d: Draw) -> void:
	_turned(d, "wood", [-27, 0, -26, 2.2, -23, 6.4, -18, 9.4, -12, 10, -12, 0])
	d.z("brass").knurl("y", 0, 0, -12.4, -5.4, 11, 22, 1.0, 1.0)
	d.turn_y([-6, 0, -6, 9, -3, 5, -3, 0], 0, 0, 24).still()

# Fluted cone, thin end up, the sort that slaps open.
static func chg_cone_knob(d: Draw) -> void:
	_turned(d, "steel_dark", [-32, 0, -32, 9.4, -30, 10.6, -26, 10.6, -5, 5.4, -3, 4.6, -3, 0])
	for i in 4:
		d.z("paint_orange" if i == 0 else "alu").turn_y([-27.6 + i * 5.2, 8, -27.6 + i * 5.2, 11.2 - i * 1.2, -25.4 + i * 5.2, 10.8 - i * 1.2, -25.4 + i * 5.2, 8, -27.6 + i * 5.2, 8], 0, 0, 28)
	d.still()
