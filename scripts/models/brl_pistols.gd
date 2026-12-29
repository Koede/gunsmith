extends RefCounted
## Handgun barrels. On slide pistols they sit inside the slide, on revolvers they stand in the open, so tops stay at the 14.5 mm
## sight line and the front sight socket is half size.

const B := preload("res://scripts/models/brl_common.gd")

static func _tail(d: Draw, r := 8.6) -> void:
	d.z("steel_bright").cx(-18, 0.5, r, 0, 0, 0.6).box(-16, -2, 3, r + 1.4, -r + 1.5, r - 1.5, 0.8)

static func _sight(d: Draw, x: float, y := 14.5) -> void:
	d.slot("sight_front", x, y, 0, 0, 0, 0, Vector3.ONE * 0.5)

# Stub with a blast-coned mouth and two finger grooves.
static func brl_pocket_stub(d: Draw) -> void:
	_tail(d)
	d.z("metal")
	B.tube(d, [0, 8.6, 14, 8.6, 15, 7.6, 18, 7.6, 19, 8.6, 24, 8.6, 25, 7.6, 28, 7.6, 29, 8.6, 36, 8.6, 52, 11.4, 55, 11.4, 56, 10.2], 4.6)
	d.z("paint_orange").tube(50.4, 52.4, 11.8, 10.6)
	d.z("steel_dark").solid([30, 7, 1, 50, 9, 1, 50, 14.5, 1, 40, 14.5, 1], -3, 3, 0.6)
	_sight(d, 45)

# Plain service barrel: hood flats, polished waist, crowned lip.
static func brl_duty_standard(d: Draw) -> void:
	_tail(d)
	d.z("steel_bright")
	B.tube(d, [0, 8.4, 30, 8.4, 34, 7.2, 92, 7.2, 96, 8.0, 108, 8.0, 110, 7.0], 4.4)
	d.z("metal").solid([0, -8, 1, 22, -8, 1, 16, -14, 3, 6, -14, 3], -4.4, 4.4, 1.0)
	d.z("hole").cz(11, -10.6, -4.6, 4.6, 1.6, 0)
	d.z("steel_dark").box(92, 104, 7, 14.5, -2.6, 2.6, 0.6)
	_sight(d, 98)

# Bull barrel: full-width slab with flats milled down each flank and a deep target crown.
static func brl_match_bull(d: Draw) -> void:
	_tail(d)
	d.z("nickel").sec([-9, -9, 5, 9, -9, 5, 9, 9, 5, -9, 9, 5], 0, 126, 1.0, [d.circ(0, 0, 4.4, 20)])
	d.z("steel_dark").tube(125, 130, 8.6, 6.0).box2(20, 112, -1.2, 1.2, 8.4, 9.3, 0.3)
	d.z("brass").tube(118, 120, 9.9, 8.8)
	for i in 6:
		d.z("steel_dark").box(34 + i * 13, 40 + i * 13, 8.6, 9.6, -4, 4, 0.3)
	d.z("steel_dark").solid([108, 8, 1, 124, 8, 1, 124, 14.5, 1, 113, 14.5, 1], -3, 3, 0.6)
	_sight(d, 118)

# Long slide tube: three stepped diameters and a fine sight ramp the length of the overhang.
static func brl_longslide(d: Draw) -> void:
	_tail(d)
	d.z("metal")
	B.tube(d, [0, 8.4, 46, 8.4, 48, 7.8, 92, 7.8, 94, 7.0, 146, 7.0, 150, 6.2], 4.4)
	d.z("steel_dark").solid([100, 6, 1, 148, 6, 1, 148, 14.5, 1, 136, 14.5, 1, 104, 9, 1], -2.4, 2.4, 0.5, [Draw.oblong(122, 8.8, 12, 2.6, 8)])
	for x in [48, 94]:
		d.z("brass").tube(x - 1, x + 1, 8.6, 7.4)
	_sight(d, 142)

# Threaded nose with a knurled protector ring and a black wear band.
static func brl_threaded_tactical(d: Draw) -> void:
	_tail(d)
	d.z("steel_dark")
	B.tube(d, [0, 8.4, 40, 8.4, 43, 7.4, 98, 7.4], 4.4)
	d.z("metal").knurl("x", 0, 0, 88, 97, 9.0, 26, 0.6, 0.8)
	B.nose(d, 115, 4.4, 5.6)
	d.z("steel_dark").box(74, 87, 6.4, 14.5, -2.6, 2.6, 0.6)
	_sight(d, 81)

# Built-in compensator: a boxy nose with three stacked chimneys cut through its top.
static func brl_compensated_integral(d: Draw) -> void:
	_tail(d)
	d.z("steel_bright")
	B.tube(d, [0, 8.4, 24, 8.4, 27, 7.2, 70, 7.2], 4.4)
	d.z("metal").solid([66, -10, 3, 100, -10, 3, 100, 9, 3, 66, 9, 2], -10, 10, 1.6, [], Draw.grooves(72, 96, 3, -5, 5, 5, 0, 2), Draw.grooves(72, 96, 3, -5, 5, 5, 0, 2), 3.0, "hole")
	d.z("hole").cx(99.6, 100.3, 5, 0, 0, 0)
	for i in 3:
		d.box(71 + i * 9, 76 + i * 9, 8, 9.2, -6, 6, 0)
	d.z("paint_red").box(66.6, 68.4, -10.3, 9.3, -10.3, 10.3, 0.2)
	d.z("steel_dark").box(68, 71, 8.6, 14.5, -3, 3, 0.4).box(94, 100, 8.6, 14.5, -3, 3, 0.4)
	_sight(d, 97)

# Fat short revolver tube with a rounded ejector shroud.
static func brl_snubwheel(d: Draw) -> void:
	_tail(d, 8)
	d.z("metal")
	B.tube(d, [0, 9.4, 46, 9.4, 49, 8.6, 50, 7.6], 4.8)
	d.loft([[-0.5, -11, 0, 8, 7.6, 2.4], [30, -11, 0, 8, 7.4, 2.4], [44, -9.5, 0, 6, 6.4, 2.2]], 2, 3)
	d.z("steel_bright").cx(42, 47, 2.6, -11, 0, 0.8)
	d.z("metal").solid([14, 8, 2, 48, 8, 1, 46, 14.5, 1.4, 36, 14.5, 1, 22, 10, 4], -3, 3, 0.8)
	_sight(d, 41)

# Long hunting tube: tapered octagon, scope flats with cross slots, sling stud, bead ramp.
static func brl_hunter_revolver_long(d: Draw) -> void:
	_tail(d, 8)
	d.z("metal").sec(Draw.gon(0, 0, 11, 8, 22.5), 0, 96, 1.0, [d.circ(0, 0, 4.8, 18)])
	B.tube(d, [95, 9.0, 100, 9.6, 104, 9.0, 178, 8.0, 184, 8.8, 185, 8.8], 4.8)
	d.box(2, 94, 9, 13, -7, 7, 0.8)
	for i in 7:
		d.z("steel_dark").box(8 + i * 12.4, 13 + i * 12.4, 12.8, 14.4, -7.4, 7.4, 0.5)
	d.z("wood").loft([[4, -13, 0, 7, 8, 2.4], [70, -13, 0, 7, 8, 2.4], [94, -11, 0, 5, 6, 2.2]], 2.4, 4)
	d.z("steel_dark").at(120, -8.4, 0).wire([Vector3(-5, 0, 0), Vector3(-5, -6, 0), Vector3(5, -6, 0), Vector3(5, 0, 0)], 1.2, 5).home()
	d.solid([150, 7, 1, 180, 7, 1, 180, 14.5, 1, 170, 14.5, 1], -2.4, 2.4, 0.5)
	B.nose(d, 200, 4.8, 6.0)
	_sight(d, 174)

# Ventilated rib: a bridge of six windows above a slim tube, half-length lug below.
static func brl_vent_rib_revolver(d: Draw) -> void:
	_tail(d, 8)
	d.z("nickel")
	B.tube(d, [0, 8.8, 126, 8.0, 129, 7.6, 130, 6.8], 4.6)
	var w := []
	for i in 6:
		w.append(Draw.oblong(13 + i * 19, 9.6, 14, 3.8))
	d.solid([0, 6, 0, 128, 6, 0, 128, 13, 1, 0, 13, 1], -2.6, 2.6, 0.5, w)
	for i in 24:
		d.z("steel_dark").box(4 + i * 5, 6.6 + i * 5, 12.8, 14.0, -2.6, 2.6, 0.2)
	d.z("nickel").loft([[0, -11, 0, 7, 7, 2.4], [52, -11, 0, 7, 7, 2.4], [66, -8, 0, 4, 5, 2.2]], 1.6, 4)
	d.z("steel_bright").cx(60, 82, 1.8, -10.6, 0, 0.6)
	d.z("paint_red").box(118, 126, 12.8, 14.5, -2, 2, 0.4)
	_sight(d, 122)

# Magpie barrels: a bore wide enough for a shell with shallow rifling for the slug, black tube under a white rib.
static func _magpie(d: Draw, long: float) -> void:
	_tail(d, 10.4)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 8, 11.2, 11, 10.2, long - 12, 9.8, long - 9, 11.0, long - 1, 11.0, long, 10.2], 6.9)
	d.z("nickel").solid([0, 7, 1, long - 4, 7, 1, long - 7, 14.5, 1, 0, 14.5, 1], -3.2, 3.2, 0.6)
	d.z("steel_dark").solid([2, -7, 1, long * 0.62, -7, 1, long * 0.56, -17, 5, 8, -19, 5, 2, -17, 2], -5, 5, 1.6)
	d.z("nickel").side2(Draw.oblong(long * 0.28, -12.6, long * 0.36, 3.2), 4.6, 5.6, 0.2)
	for i in 6:
		var a := i * TAU / 6.0
		d.z("steel_bright").box(long - 6, long - 0.4, sin(a) * 6.6 - 0.5, sin(a) * 6.6 + 0.5, cos(a) * 6.6 - 0.5, cos(a) * 6.6 + 0.5, 0.1)

static func brl_magpie_short(d: Draw) -> void:
	_magpie(d, 82)
	d.z("paint_orange").box(68, 74, 14.2, 16, -1.8, 1.8, 0.4)
	_sight(d, 71)

# The long one carries a wooden forend and a brass bead band.
static func brl_magpie_long(d: Draw) -> void:
	_magpie(d, 230)
	d.z("wood").solid([18, -6, 2, 128, -6, 3, 122, -20, 6, 26, -24, 8], -11, 11, 5.0)
	d.z("nickel").cx(14, 19, 13.0, -6, 0, 0.8)
	d.z("brass").tube(196, 200, 11.4, 9.6)
	_sight(d, 216)

# Full-length weighted lug: a slab-sided keel with drilled lightening dots and a flat nose.
static func brl_underlug_heavy(d: Draw) -> void:
	_tail(d, 8)
	d.z("metal").solid([0, -20, 4, 96, -20, 6, 100, -12, 2, 100, 7, 4, 96, 12, 3, 0, 12, 3], -8.6, 8.6, 3.0, [], [[Draw.oblong(50, -12, 80, 7), 1.4, "steel_dark"]], [[Draw.oblong(50, -12, 80, 7), 1.4, "steel_dark"]])
	d.z("brass")
	for i in 5:
		d.side2(d.circ(18 + i * 16, -12, 2.4), 6.8, 8.4, 0.3)
	d.z("steel_bright").tube(98, 101.4, 6.6, 4.6)
	d.z("hole").cx(99, 100.4, 4.8, 0, 0, 0).cx(99, 100.2, 2.4, -12, 0, 0)
	d.z("steel_dark").solid([70, 11, 0, 98, 11, 0, 97, 14.5, 1, 88, 14.5, 1], -2.6, 2.6, 0.5)
	_sight(d, 92)

# Hand-cannon: cannon-moulded tube with raised bands and a flared mouth ring.
static func brl_hand_cannon_bore(d: Draw) -> void:
	_tail(d, 8.6)
	d.z("steel_dark")
	B.tube(d, [0, 12, 18, 12, 20, 13.4, 24, 13.4, 26, 12, 76, 11.2, 78, 12.6, 83, 12.6, 85, 11.2, 140, 10.2, 143, 10.4, 154, 12.4, 160, 13.6, 172, 13.6, 178, 12.4, 180, 11], 6.4, 36)
	d.z("brass").tube(21, 23, 14.0, 13).tube(79.4, 81.6, 13.2, 12).tube(163, 169, 14.2, 13)
	d.z("brass").side2(d.circ(50, 0, 5), 10.8, 12.6, 0.5)
	d.z("steel_dark").solid([152, 10, 1, 174, 12, 1, 172, 16, 1, 162, 16, 1], -3, 3, 0.6)
	_sight(d, 167, 16)

# Pistol-round carbine tube: thin barrel in a slotted cooling jacket for half its length.
static func brl_pistol_caliber_carbine_tube(d: Draw) -> void:
	_tail(d, 8.6)
	d.z("steel_dark")
	B.tube(d, [0, 9, 20, 9, 24, 7.4, 370, 7.0, 383, 7.0], 4.4)
	var ws := []
	for i in 9:
		for a in [0, 90, 180, 270]:
			ws.append(d.win(40 + i * 19, a + (45 if i % 2 else 0), 13, 6))
	d.z("metal").shell(d.circ(0, 0, 13, 28), 22, 214, 1.6, ws)
	d.tube(210, 220, 13.6, 7.2).tube(16, 26, 11.4, 7.6)
	B.sight(d, 340, 7.2, 22)
	B.nose(d, 400, 4.4, 5.8)
