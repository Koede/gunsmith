extends RefCounted
## Barrels for the special calibers (cells, coil slugs, marker pellets, darts, flares) and for submachine guns.
## Mount is the shoulder at x=0; see brl_common.gd.

const B := preload("res://scripts/models/brl_common.gd")
const PULSE := [[0.0, 0.0], [0.15, 1.0], [0.5, 0.6], [1.0, 0.0]]

# Cell: three stacked glass lenses in brass hoops, held off the tube by a four-rod cage.
static func brl_arc_lens(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11, 20, 11, 26, 8, 120, 8, 124, 10, 132, 10, 134, 9], 4.4)
	for i in 4:
		var a := i * PI / 2 + PI / 4
		d.z("steel_bright").cx(118, 262, 2.0, sin(a) * 15, cos(a) * 15, 0.6)
	for x in [146.0, 192.0, 238.0]:
		var r: float = 17.5 - (x - 146.0) * 0.03
		d.z("brass").tube(x - 5, x + 5, r + 1.6, r - 3.0, 0, 0, 1.0)
		d.z("glass").turn([x - 1, 0, x - 3, r * 0.5, x - 0.6, r - 2.6, x + 0.6, r - 2.6, x + 3, r * 0.5, x + 1, 0], 0, 0, 28)
	d.move("charge", "slide", Vector3(1, 0, 0), 70, Vector3.ZERO, PULSE).z("glow_amber").ball(160, 0, 0, 4.4).still()
	d.z("steel_dark").tube(256, 266, 19, 12, 0, 0, 1.6)
	B.sight(d, 74, 8, 26)

# Cell: an open two-prong emitter, copper-wound at the root, that throws its bolt from between the tips.
static func brl_arc_prong(d: Draw) -> void:
	B.root(d)
	d.z("polymer").turn([0, 0, 0, 11.4, 16, 11.4, 22, 17, 66, 17, 74, 13, 78, 13, 78, 0], 0, 0, 32)
	for i in 6:
		d.z("copper").tube(26 + i * 6.6, 31 + i * 6.6, 18.4, 15, 0, 0, 1.4)
	for s in [1.0, -1.0]:
		d.z("steel_bright").solid([70, 3 * s, 1, 96, 11 * s, 6, 214, 11 * s, 8, 236, 4 * s, 2, 240, 8 * s, 2, 218, 17 * s, 6, 92, 17 * s, 6, 70, 10 * s, 1], -4, 4, 1.4)
		d.z("glow_amber").box(100, 206, 10.2 * s - 0.8, 10.2 * s + 0.8, -2.0, 2.0, 0.2)
	d.move("arc", "slide", Vector3(1, 0, 0), 50, Vector3.ZERO, PULSE).z("glow_amber").cx(120, 126, 6.5, 0, 0, 1.6).still()
	B.sight(d, 50, 17.4, 28)

# Coil: a ladder of copper coils strung on two square rails, each with its own lamp.
static func brl_coil_ladder(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11, 18, 11, 22, 7, 300, 7, 302, 6.4], 4.0)
	for s in [1.0, -1.0]:
		d.z("alu").box(14, 296, 13 * s - 2.4, 13 * s + 2.4, -3.4, 3.4, 0.8)
	for i in 6:
		var x := 36.0 + i * 44
		d.z("copper").tube(x, x + 22, 13.4 - i * 0.5, 7.4, 0, 0, 2.2)
		d.z("polymer").sec([-9, -17, 3, 9, -17, 3, 9, 17, 3, -9, 17, 3], x + 23, x + 29, 0.8, [d.circ(0, 0, 7.4, 20)])
		d.z("glow_blue").side2(d.circ(x + 26, 0, 2.0, 10), 8.6, 9.8, 0.2)
	d.z("nickel").tube(292, 306, 9.4, 4.4, 0, 0, 1.4)
	B.sight(d, 280, 15, 27)

# Coil: one long finned shroud over the coils, slotted so the blue glow shows along its flanks.
static func brl_coil_shroud(d: Draw) -> void:
	B.root(d)
	d.z("glow_blue").cx(20, 214, 9.0)
	var wins := []
	for i in 5:
		for a in [0.0, 180.0]:
			wins.append(d.win(48 + i * 36, a, 26, 7, 3))
	d.z("alu").shell([-13, -15, 5, 13, -15, 5, 16, 0, 6, 13, 15, 5, -13, 15, 5, -16, 0, 6], 14, 218, 2.6, wins)
	for i in 9:
		d.z("alu").box(26 + i * 20, 32 + i * 20, 14, 20, -9, 9, 0.8).box(26 + i * 20, 32 + i * 20, -20, -14, -9, 9, 0.8)
	d.z("steel_dark").turn([210, 4, 210, 17, 222, 17, 232, 10, 236, 10, 236, 4, 210, 4], 0, 0, 30)
	d.z("steel_dark").cx(-2, 16, 11.2, 0, 0, 0.6)
	B.sight(d, 206, 15.4, 29)

# Marker: fat smooth tube with a spiral of pressure ports and a bright band per shot size.
static func brl_marker_smoothbore(d: Draw) -> void:
	B.root(d)
	d.z("polymer")
	B.tube(d, [0, 11, 18, 11, 24, 12.4, 176, 12.4, 184, 14.6, 206, 14.6, 210, 13], 8.6, 36)
	for i in 14:
		var a := i * 0.8
		d.z("hole").at(0, 0, 0, rad_to_deg(a)).cy(60 + i * 8.0, 0, 11.4, 12.6, 1.8, 0).home()
	for c in [["paint_red", 34], ["paint_yellow", 40], ["paint_blue", 46]]:
		d.z(c[0]).tube(c[1], float(c[1]) + 4, 12.9, 11.6, 0, 0, 0.3)
	d.z("steel_dark").knurl("x", 0, 0, 186, 204, 15.2, 24, 0.8, 0.8)
	B.sight(d, 170, 12.4, 27)

# Dart: foam jacket laced up the side over a thin bore, with a flared soft nose.
static func brl_dart_sleeve(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11, 16, 11, 20, 7.4, 268, 7.4, 270, 6.6], 5.4)
	d.z("rubber").turn([24, 7, 24, 12, 30, 14.4, 224, 14.4, 236, 16.4, 250, 16.4, 256, 14, 256, 7], 0, 0, 30)
	for i in 9:
		var x := 40.0 + i * 20
		d.z("paint_orange").wire([Vector3(x, -6, 13.6), Vector3(x + 10, 0, 15.2), Vector3(x + 20, 6, 13.6)], 0.9, 3, 6)
		d.wire([Vector3(x, 6, 13.6), Vector3(x + 10, 0, 15.4), Vector3(x + 20, -6, 13.6)], 0.9, 3, 6)
	d.z("nickel").tube(256, 262, 9.4, 7.0, 0, 0, 0.6)
	B.sight(d, 210, 14.4, 27)

# Flare: brass bell mouth on a short wide tube, scorched blue at the lip, with a lanyard ring.
static func brl_flare_bell(d: Draw) -> void:
	B.root(d)
	d.z("brass")
	B.tube(d, [0, 11, 14, 11, 20, 13.4, 74, 13.4, 90, 15, 108, 20, 116, 24, 118, 23], 10.6, 40)
	d.z("paint_blue").tube(109, 112, 21.6, 18.6, 0, 0, 0.2)
	for x in [26, 66]:
		d.z("steel_dark").tube(x, x + 6, 14.6, 13, 0, 0, 0.8)
	d.z("steel_bright").at(46, -17, 0).turn_z([-1.4, 4, -1.4, 6.4, 1.4, 6.4, 1.4, 4, -1.4, 4], 0, 0, 20).home()
	B.sight(d, 58, 13.4, 24)

# Flare: long signal tube wrapped in warning stripes, with a fold-up range leaf for a sight.
static func brl_flare_signal(d: Draw) -> void:
	B.root(d)
	d.z("paint_orange")
	B.tube(d, [0, 11, 14, 11, 18, 13, 206, 13, 212, 14.6, 222, 14.6, 224, 13.8], 10.4, 36)
	for i in 5:
		d.z("mark_white").tube(40 + i * 34, 52 + i * 34, 13.3, 12.6, 0, 0, 0.1)
	d.z("steel_dark").tube(210, 220, 15.4, 13.6, 0, 0, 0.8)
	d.z("steel_dark").box(120, 156, 12.4, 15.6, -6, 6, 0.6)
	for i in 3:
		d.z("nickel").box(124 + i * 11, 126 + i * 11, 15, 22 + i * 2, -5, 5, 0.3)
	B.sight(d, 194, 13, 26)

# --- submachine guns

# Perforated jacket: round holes all the way round a loose steel sleeve, bare muzzle poking out.
static func brl_perforated_jacket(d: Draw) -> void:
	B.root(d)
	d.z("steel_bright")
	B.tube(d, [0, 11, 14, 11, 18, 6.8, 196, 6.8, 205, 6.2], 4.4)
	var wins := []
	for i in 7:
		for k in 6:
			wins.append(d.win(34 + i * 21, k * 60.0 + (30.0 if i % 2 else 0.0), 11, 11))
	d.z("metal").shell(Draw.gon(0, 0, 15.6, 24), 16, 182, 1.8, wins)
	d.z("steel_dark").tube(178, 186, 16.2, 6.6, 0, 0, 1.2).tube(12, 20, 16.2, 10.6, 0, 0, 1.0)
	B.sight(d, 168, 15.6, 27)

# Ring stack: turned cooling rings that shrink toward the nose, wearing a threaded tip.
static func brl_ring_stack(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	var p := [0, 11, 16, 11, 18, 8]
	for i in 16:
		var x := 26.0 + i * 11.0
		var r := 14.6 - i * 0.26
		p.append_array([x, 8, x + 0.6, r, x + 4.6, r, x + 5.2, 8])
	p.append_array([208, 8, 212, 7.0, 214, 7.0])
	B.tube(d, p, 4.4, 28)
	d.z("brass").tube(201, 206, 10.6, 8, 0, 0, 0.6)
	B.nose(d, 230, 4.4, 5.8)
	B.sight(d, 190, 9.8, 26)

# Cage stub: very short, ending in a five-bar basket that hides the flash.
static func brl_cage_stub(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11, 16, 11, 20, 9.2, 84, 9.2, 88, 8.4], 4.4)
	d.z("metal").tube(80, 92, 13.4, 8.6, 0, 0, 1.4).tube(126, 134, 13.4, 10, 0, 0, 1.4)
	for i in 5:
		d.at(0, 0, 0, i * 72.0).z("metal").solid([88, 9.4, 1, 130, 9.4, 1, 130, 13, 1, 88, 13, 1], -2.2, 2.2, 0.6).home()
	d.z("paint_red").tube(26, 30, 10.0, 8.8, 0, 0, 0.3)
	for i in 6:
		d.z("steel_bright").box(38 + i * 6, 41 + i * 6, 8.6, 10.4, -4, 4, 0.3)
	B.sight(d, 72, 9.2, 25)

# Fluted sub: long slim tube with straight flutes, a gas-style collar and a threaded nose.
static func brl_fluted_sub(d: Draw) -> void:
	B.root(d)
	var star := []
	for i in 16:
		var a := i * TAU / 16
		var r := 9.0 if i % 2 else 7.2
		star.append_array([cos(a) * r, sin(a) * r, 0.8])
	d.z("nickel").sec(star, 30, 232, 1.0, [d.circ(0, 0, 4.4, 16)])
	d.z("steel_dark")
	B.tube(d, [0, 11, 18, 11, 24, 9.6, 34, 9.6, 36, 8.6], 4.4)
	d.z("steel_dark").tube(120, 134, 11.4, 8.4, 0, 0, 1.4).tube(228, 244, 10.4, 5.6, 0, 0, 1.2)
	d.z("steel_dark").cx(242, 246, 5.6)
	B.nose(d, 260, 4.4, 5.8)
	B.sight(d, 218, 9, 26)
