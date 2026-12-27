extends RefCounted
## Pistol grips for long guns hang from y=0 and rake back. Inside `_lean` the grip runs along +X (down the hand) and
## +Y is the front strap. Grips marked grip_p are sleeves that go round a pistol's own frame.

const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

static func _top(d: Draw, zone := "polymer") -> void:
	d.z(zone).box(-26, 18, -8, 0, -15, 15, 2.2)
	d.z("steel_dark").screw2(4, -4, 15, 2.4, "hex", 0.6)

static func _lean(d: Draw, rake := 16.0) -> Draw:
	return d.at(-4, -4, 0, 0, 0, -90.0 - rake)

# Plain rounded grip with a stippled panel and a flat base.
static func grp_standard_a_grip(d: Draw) -> void:
	_top(d)
	_lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 3], [26, -1, 0, 19, 14.6, 2.8], [66, 0, 0, 20, 15, 2.8], [104, 1, 0, 21, 15, 2.8], [116, 1, 0, 21.4, 15.4, 3]], 1.6, 6)
	d.skin_checker(0.25, 0.85, 46, 2.6, 0.5)
	d.z("steel_dark").box(116, 119, -19, 21, -13.6, 13.6, 1).home()

# Thick rubber, wrapped in deep diamond blocks.
static func grp_tacky_rubber(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("rubber").loft([[0, 0, 0, 20, 14, 3], [24, -2, 0, 20, 16, 2.6], [60, 1, 0, 23, 18, 2.5], [100, 0, 0, 22, 17, 2.6], [116, 0, 0, 21, 15, 2.8]], 3, 6)
	for r in 6:
		for k in 3:
			d.solid(Draw.gon(28 + r * 14, -11 + k * 11 + (5 if r % 2 else 0), 6.2, 4, 0, 1), -19.4, 19.4, 1.6)
	d.home()

# Nearly upright, narrow and slab-sided, finger shelf under the trigger.
static func grp_steepback(d: Draw) -> void:
	_top(d, "alu")
	_lean(d, 3).z("alu").loft([[0, 0, 0, 20, 13, 4], [30, 0, 0, 18, 12.6, 4], [90, 1, 0, 18, 12.6, 4], [112, 2, 0, 21, 14, 4]], 1.4, 5)
	d.z("rubber").box(14, 100, -21.6, -15, -9, 9, 2.4)
	for i in 8:
		d.z("steel_dark").box(20 + i * 10, 23 + i * 10, 15, 19.6, -10, 10, 0.8)
	d.z("paint_red").box(108, 114, -17, 21, -14.6, 14.6, 1.2).home()

# Walnut with a big palm swell, a thumb scoop and an adjustable palm shelf.
static func grp_palm_swell_match(d: Draw) -> void:
	_top(d, "wood")
	_lean(d, 12).z("wood").loft([[0, 0, 0, 20, 14, 3], [22, -1, 0, 19, 15, 2.6], [52, -2, 0, 23, 22, 2.3], [84, 0, 0, 21, 18, 2.4], [108, 1, 0, 20, 15, 2.6]], 2, 7)
	d.move("shelf", "slide", Vector3(0, 1, 0), 9, Vector3.ZERO, TURN)
	d.z("wood").loft([[104, 4, 0, 26, 22, 2.8], [111, 5, 0, 31, 27, 2.8], [117, 5, 0, 29, 25, 2.8]], 2, 3)
	d.z("brass").screw2(110, 0, 27, 4, "slot", 0.6).still()
	d.z("brass").screw2(54, -4, 21.6, 5, "slot", 0.8).home()

# Four deep scallops down the front, one for each finger.
static func grp_finger_channel(d: Draw) -> void:
	_top(d)
	var pr := [0, -20, 2, 0, 19, 2]
	for i in 4:
		pr.append_array([12 + i * 27, 22, 4, 25 + i * 27, 11, 11])
	pr.append_array([119, 22, 4, 121, -20, 5])
	_lean(d).z("polymer").solid(pr, -15, 15, 5)
	d.z("rubber").side2([10, -13, 5, 14, 9, 6, 108, 9, 6, 110, -13, 5], 14.4, 16.4, 1.2)
	for i in 7:
		d.z("steel_dark").solid(Draw.oblong(20 + i * 13, -20.4, 7, 2, 0), -11, 11, 0.4)
	d.home()

# Slotted metal strip bent into a grip, daylight through it.
static func grp_light_skeleton(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("metal").solid([0, -20, 2, 0, 18, 2, 112, 20, 7, 116, -19, 7], -7.5, 7.5, 2, [[8, -13, 3, 8, 11, 3, 34, 11, 3, 24, -13, 3], [31, -13, 3, 42, 11, 3, 68, 12, 3, 58, -13, 3], [65, -13, 3, 75, 12, 3, 104, 13, 4, 106, -12, 4]])
	d.z("rubber").box(6, 110, -23, -17, -9, 9, 2)
	d.z("paint_blue").side2(Draw.oblong(110, 0, 4, 22), 7.2, 8.2, 0.1).home()

# Little one-finger sleeve for a pocket pistol.
static func grp_pocket_compact(d: Draw) -> void:
	d.at(1, -2, 0, 0, 0, -106).z("rubber").loft([[0, 0, 0, 22, 14.6, 3.2], [16, 0, 0, 22, 15.4, 3], [40, 1, 0, 22.6, 15.8, 3], [54, 1, 0, 23, 15.4, 3]], 2, 5)
	for i in 4:
		d.box(8 + i * 11, 13 + i * 11, 20.6, 24.6, -11, 11, 1.4)
		d.box(8 + i * 11, 12 + i * 11, -24.4, -20, -8, 8, 0.8)
	d.z("steel_dark").solid(Draw.oblong(28, 0, 30, 20), -16.4, 16.4, 0.8)
	d.z("mark_white").solid(Draw.oblong(28, 0, 18, 1.4), -16.7, 16.7, 0)
	d.z("rubber").loft([[52, 14, 24, 8, 12, 2.6], [64, 26, 40, 6, 11, 2.6], [70, 34, 48, 3, 8, 2.4]], 2, 4).home()

# Left thumb ledge sticks out over a blocky target handle.
static func grp_thumb_shelf(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 3.6], [40, 0, 0, 20, 15, 3.4], [88, 0, 0, 21, 16, 3.4], [116, 1, 0, 22, 16, 3.6]], 2, 5)
	d.home()
	d.z("alu").plan([-34, -12, 3, 22, -12, 3, 18, -29, 6, -24, -33, 9, -38, -24, 6], -21, -15, 1.4)
	d.z("rubber").plan([-28, -15, 3, 15, -15, 3, 12, -26, 5, -22, -29, 7, -32, -22, 4], -15.4, -13.6, 0.6)
	_lean(d).z("steel_dark")
	for i in 6:
		d.side2(Draw.oblong(40 + i * 12, -1, 26, 3.4, 78), 15.2, 17.2, 0.8)
	d.home()

# Mirror-image grip with a coloured lever on both sides.
static func grp_ambi_switch_grip(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 3], [30, 0, 0, 18, 14, 2.8], [80, 0, 0, 20, 15, 2.8], [114, 0, 0, 20, 15, 3]], 2, 5)
	d.z("metal").side2(Draw.oblong(30, 0, 40, 22), 13, 16.6, 1)
	d.move("switch", "rotate", Vector3(0, 0, 1), 70, _pt(22, 0), TURN)
	d.z("paint_yellow").side2([14, -7, 5, 30, -7, 5, 46, -3, 2.5, 46, 3, 2.5, 30, 7, 5, 14, 7, 5], 16.8, 20, 0.9).z("steel_dark").screw2(22, 0, 20, 3, "slot", 0.5).still()
	for i in 5:
		d.z("rubber").box(60 + i * 11, 65 + i * 11, -17, 17, -16.4, 16.4, 1)
	d.home()

## Point (s, f) of the leaned grip in part space, for a hinge.
static func _pt(s: float, f: float, rake := 16.0) -> Vector3:
	var a := deg_to_rad(-90.0 - rake)
	return Vector3(-4 + cos(a) * s - sin(a) * f, -4 + sin(a) * s + cos(a) * f, 0)

# Foam tube over a thin core, rolled ends.
static func grp_quiet_foam_grip(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("steel_dark").loft([[0, 0, 0, 12, 10, 2.4], [118, 0, 0, 12, 10, 2.4]], 1, 2)
	d.z("fabric").loft([[10, 0, 0, 17, 14, 2], [16, 0, 0, 22, 18, 2], [60, 0, 0, 22.6, 18.6, 2], [104, 0, 0, 22, 18, 2], [110, 0, 0, 17, 14, 2]], 4, 6, 32)
	for x in [34.0, 86.0]:
		d.z("rubber").loft([[x, 0, 0, 22.8, 18.8, 2], [x + 4, 0, 0, 22.8, 18.8, 2]], 0.4, 1, 32)
	d.z("steel_dark").loft([[112, 0, 0, 16, 13, 2.2], [119, 0, 0, 15, 12, 2.2]], 1, 2).home()

# Sleeve whose back sweeps up into a tall tail over the web of the hand.
static func grp_beavertail_backstrap(d: Draw) -> void:
	d.z("polymer").solid([-18, 0, 3, -38, 9, 4, -56, 15, 3, -60, 10, 3, -42, -5, 14, -38, -30, 20, -54, -84, 6, -36, -88, 5, -18, -36, 10], -14.6, 14.6, 4.4)
	d.at(1, -4, 0, 0, 0, -106).z("rubber").loft([[8, 1, 0, 22, 14.6, 3.2], [40, 1, 0, 22.6, 15.6, 3], [80, 1, 0, 23, 15.6, 3], [86, 1, 0, 22, 14.6, 3]], 2, 4)
	d.skin_checker(0.1, 0.9, 40, 2.6, 0.6)
	d.home()
	for i in 6:
		d.z("steel_dark").solid(Draw.oblong(-41.6 - i * 1.9, -34 - i * 8, 6, 2, -20), -11, 11, 0.4)

# Split shell with a big thumb dial that pushes the backstrap out.
static func grp_dial_backstrap(d: Draw) -> void:
	_top(d)
	_lean(d).z("polymer").loft([[0, 3, 0, 17, 14, 3], [40, 4, 0, 16, 14.6, 3], [90, 4, 0, 17, 15, 3], [116, 4, 0, 18, 15, 3]], 2, 5)
	d.move("strap", "slide", Vector3(sin(deg_to_rad(-106)), 0.27, 0), 7, Vector3.ZERO, TURN)
	d.z("rubber").solid([8, -14, 2, 112, -14, 2, 112, -22, 6, 60, -25, 60, 8, -20, 6], -12, 12, 4).still()
	d.z("brass").knurl("z", 60, -9, -18, 18, 10, 26, 1.2, 1)
	for i in 5:
		d.z("mark_white").side2(Draw.oblong(44 + i * 8, 7, 5, 1.2, 90), 14.8, 15.6, 0)
	d.home()

# Straight blocky handle covered in sharp raised studs.
static func grp_abrasive_stipple(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("steel_dark").solid([0, -19, 3, 0, 18, 3, 108, 21, 5, 118, -10, 4, 112, -20, 5], -14, 14, 3.4)
	d.z("nickel")
	for r in 11:
		for k in 4:
			var u := 10.0 + r * 9
			var v := -12.0 + k * 8 + (4 if r % 2 else 0)
			d.solid(Draw.gon(u, v, 2.6, 5), -16.4, 16.4, 1.4)
		d.box(8 + r * 9, 11 + r * 9, 18, 21.6, -9, 9, 1).box(8 + r * 9, 11 + r * 9, -21.6, -17, -9, 9, 1)
	d.home()

# Hollow frame that shows a row of heavy brass slugs, thick steel foot.
static func grp_counterweight_grip(d: Draw) -> void:
	_top(d, "metal")
	_lean(d).z("metal").solid([0, -20, 3, 0, 19, 3, 108, 21, 5, 108, -20, 5], -14, 14, 3, [[14, -11, 6, 14, 11, 6, 96, 12, 6, 96, -11, 6]])
	for i in 4:
		d.z("brass").cz(24 + i * 20.4, 0, -12, 12, 9.6, 1.4).z("steel_dark").screw2(24 + i * 20.4, 0, 12, 3.4, "hex", 0.4)
	d.z("metal").loft([[106, 1, 0, 23, 17, 3.4], [112, 1, 0, 26, 20, 3.2], [124, 1, 0, 25, 19, 3.2]], 2, 3)
	d.z("rubber").box(10, 102, 18, 22.6, -9, 9, 1.8).home()
