extends RefCounted
## Rifle and carbine barrels. See brl_common.gd.

const B := preload("res://scripts/models/brl_common.gd")

static func _gas(d: Draw, x: float, y: float) -> void:
	d.slot("gas", x, y)

# Palm-long stub ending in a flared fire cup with four teeth.
static func brl_stubfire_tube(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 20, 11.2, 22, 12.6, 60, 12.6, 64, 10.4, 120, 10.0, 163, 10.0])
	for i in 5:
		d.z("steel_dark").tube(27 + i * 7, 31 + i * 7, 13.2, 12)
	d.z("paint_orange").tube(154, 159, 10.8, 9.6)
	d.z("steel_dark").solid([70, 8, 1, 92, 8, 1, 90, 15, 2, 72, 15, 2], -7, 7, 1.0)
	_gas(d, 81, 15)
	B.sight(d, 134, 10, 24)
	B.nose(d, 180)

# Short street barrel: crosshatched black sleeve and a slash-cut heat band.
static func brl_alleycat_short(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 24, 11.2, 28, 10, 120, 9.6, 243, 9.2])
	d.z("metal")
	for i in 6:
		d.at(0, 0, 0, i * 60.0).solid([40, 9.6, 0, 118, 9.6, 0, 112, 12, 1, 46, 12, 1], -2.4, 2.4, 0.6).home()
	d.tube(38, 44, 12.2, 9).tube(114, 121, 12.2, 9)
	d.z("paint_red").box2(206, 226, -0.9, 0.9, 8.6, 9.8, 0.2)
	d.z("steel_dark").solid([126, 8, 1, 152, 8, 1, 148, 15, 1, 130, 15, 1], -7, 7, 1.2)
	_gas(d, 139, 15)
	B.sight(d, 188, 9.4, 24)
	B.nose(d, 260)

# All-rounder: clean stepped taper, clamp-on gas block with two cross screws, one wear groove.
static func brl_rover_carbine(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 18, 11.2, 20, 12.4, 90, 12.4, 100, 10.6, 190, 10.6, 192, 9.2, 206, 9.2, 208, 10.6, 313, 10.0])
	d.z("steel_dark").solid([152, -13, 2, 184, -13, 2, 184, 15, 2, 152, 15, 2], -10, 10, 1.6)
	d.screw2(160, -10, 10, 2.0, "hex", 0.8).screw2(176, -10, 10, 2.0, "hex", 0.8)
	d.z("hole").box(151.6, 184.4, -14, -9, -0.8, 0.8, 0)
	_gas(d, 168, 15)
	B.sight(d, 262, 10.2, 24)
	B.nose(d, 330)

# Smooth cycler: long lazy swells like a wave, polished, with a thin gas cradle.
static func brl_glidecycle_mid_gas(d: Draw) -> void:
	B.root(d)
	var prof := [0, 11.2, 16, 11.2]
	for i in 31:
		prof.append_array([18 + i * 11.8, 10.4 + 1.5 * cos(i * 0.62)])
	prof.append_array([383, 9.4])
	d.z("nickel")
	B.tube(d, prof, 3.0, 36)
	d.z("steel_dark").loft([[196, 2, 0, 13, 11, 2.6], [212, 3, 0, 14, 11.6, 2.8], [228, 2, 0, 13, 11, 2.6]], 2.4, 4)
	d.box(202, 222, 14, 17, -6, 6, 0.8)
	_gas(d, 212, 17)
	B.sight(d, 324, 10.4, 24, "nickel", 6)
	B.nose(d, 400)

# Service length: slim, straight, with a pinned front band, bayonet-style collar ring and stamped inspection rings.
static func brl_longwalk_service(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 40, 11.2, 48, 9.6, 300, 9.0, 302, 8.0, 420, 7.8, 470, 7.6, 474, 9.2, 500, 9.2, 506, 8.4, 508, 7.0])
	for i in 4:
		d.z("steel_bright").tube(60 + i * 5, 61.6 + i * 5, 9.9, 9)
	d.z("steel_dark").solid([286, -11, 3, 322, -11, 3, 316, 15, 2, 292, 15, 2], -9, 9, 1.6).screw2(296, -7, 9, 1.8, "pin", 0.6).screw2(312, -7, 9, 1.8, "pin", 0.6)
	d.tube(474, 482, 11, 8.6)
	_gas(d, 304, 15)
	B.sight(d, 446, 7.8, 24)

# Marksman tube: hexagonal heavy section, free-floating, with a long scooped waist before the muzzle.
static func brl_overwatch_tube(d: Draw) -> void:
	B.root(d)
	d.z("metal").sec(Draw.gon(0, 0, 13.4, 6, 30, 1.2), 17, 390, 1.6, [d.circ(0, 0, 3.2, 14)]).cx(0, 18, 11.2, 0, 0, 0.4)
	B.tube(d, [388, 11.4, 392, 11.4, 420, 9.0, 480, 9.0, 512, 11.8, 542, 11.8, 543, 9])
	for a in [0, 60, 120, 180, 240, 300]:
		d.z("steel_dark").at(0, 0, 0, a).box(60, 340, 11.2, 11.9, -2.2, 2.2, 0.3).home()
	d.z("brass").tube(384, 387, 13.8, 11)
	B.sight(d, 498, 11, 25)
	B.nose(d, 560, 3.2, 7.2)

# Reach barrel: triangular tension truss of three rods round a slim tube, with spacer plates.
static func brl_cannonade_long(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 30, 11.2, 36, 8.6, 560, 8.0, 562, 11, 593, 11], 3.4)
	d.z("nickel")
	for a in 3:
		var ang := deg_to_rad(a * 120.0 + 30)
		d.cx(34, 566, 2.0, sin(ang) * 14, cos(ang) * 14, 0.4)
	for i in 6:
		d.z("metal").sec(Draw.gon(0, 0, 21, 3, 90, 5), 30 + i * 106, 35 + i * 106, 0.8, [d.circ(0, 0, 8.4, 20)])
	d.z("paint_yellow").tube(576, 582, 11.6, 10.6)
	B.sight(d, 544, 8.2, 25)
	B.nose(d, 610, 3.4)

# Take-down: a big knuckle joint with a lever and index marks a third of the way along.
static func brl_switchback_takedown(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 96, 11.2])
	B.tube(d, [128, 9.8, 393, 9.2])
	d.z("steel_dark").solid([88, -13, 3, 114, -13, 1, 114, 13, 1, 88, 13, 3], -11, 11, 1.6).solid([114, -11, 1, 136, -11, 3, 136, 11, 3, 114, 11, 1], -9, 9, 1.6)
	d.z("steel_bright").cz(112, -9, -13, 13, 5, 1.0)
	d.z("paint_orange").solid([106, 4, 3, 112, 4, 3, 112, 14, 2, 134, 15, 2, 134, 19, 2, 108, 19, 4], -4, 4, 1.0)
	d.z("mark_white").box2(110, 113.4, 2, 3, 10.6, 11.3, 0).box2(114.6, 118, 2, 3, 8.6, 9.3, 0)
	for i in 10:
		d.z("steel_dark").tube(160 + i * 9, 164 + i * 9, 10.6, 9)
	B.sight(d, 338, 9.4, 24)
	B.nose(d, 410)

# Dirt-proof piston barrel: boxy finned gas tower, rough blasted tube, drain slots.
static func brl_cinderblock_piston(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 60, 11.2, 66, 10.2, 383, 9.8], 3.0, 24)
	d.z("metal").solid([180, -15, 1, 226, -15, 1, 226, 18, 1, 180, 18, 1], -12, 12, 1.0, [], [Draw.oblong(203, -9, 34, 4), Draw.oblong(203, 0, 34, 4), Draw.oblong(203, 9, 34, 4)], [Draw.oblong(203, -9, 34, 4), Draw.oblong(203, 0, 34, 4), Draw.oblong(203, 9, 34, 4)], 2.4, "hole")
	d.box(176, 182, -16.5, 19, -13.4, 13.4, 0.8).box(224, 230, -16.5, 19, -13.4, 13.4, 0.8)
	for x in [100, 130, 270, 290]:
		d.sec([-11, -11, 1, 11, -11, 1, 11, 11, 1, -11, 11, 1], x, x + 9, 0.8, [d.circ(0, 0, 9.6, 18)])
	_gas(d, 203, 19)
	B.sight(d, 340, 9.8, 24, "metal", 12)
	d.z("steel_bright").tube(383, 398, 8.2, 3.2)

# Hot rod: heat-tinted bands from straw to blue, deep spiral scorch grooves and a gulping mouth.
static func brl_scorcher_overbore(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 20, 11.2, 24, 12.8, 170, 12.2, 182, 10.6, 543, 10.6], 4.6)
	var tint := ["brass", "copper", "paint_red", "glow_violet", "paint_blue"]
	for i in 5:
		d.z(tint[i]).tube(420 + i * 22, 440 + i * 22, 10.9, 10.2, 0, 0, 0.2)
	d.z("steel_dark")
	for k in 3:
		var pts := []
		for i in 40:
			var a := i * 0.34 + k * TAU / 3
			pts.append(Vector3(30 + i * 3.4, sin(a) * 12.5, cos(a) * 12.5))
		d.wire(pts, 1.5, 1, 6)
	B.sight(d, 392, 10.6, 24)
	B.nose(d, 560, 4.6, 7.4)

# Quiet tube: rubber damping rings, matte wrap, bell collar ready for a can.
static func brl_hush_tube(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 20, 11.2, 24, 9.8, 330, 9.4, 338, 12.4, 353, 12.4])
	d.z("rubber")
	for i in 12:
		var x := 40.0 + i * 20
		d.turn([x, 9.4, x + 1, 12.2, x + 6, 13.0, x + 11, 12.2, x + 12, 9.4], 0, 0, 28)
	d.z("glow_green").tube(345, 347, 12.7, 12)
	B.sight(d, 306, 9.6, 24, "rubber")
	B.nose(d, 370)

# Folding-gun short barrel: flats left and right, a pivot saddle under the shoulder and a square stop collar.
static func brl_foldline_short(d: Draw) -> void:
	B.root(d)
	d.z("metal").cx(0, 20, 11.2, 0, 0, 0.6).sec([-7, -11, 4, 7, -11, 4, 7, 11, 4, -7, 11, 4], 19, 262, 1.2, [d.circ(0, 0, 3, 14)])
	d.z("steel_dark").solid([24, -22, 5, 48, -22, 5, 52, -9, 1, 20, -9, 1], -6, 6, 1.2, [d.circ(36, -16, 3.4)]).sec([-12, -12, 2, 12, -12, 2, 12, 12, 2, -12, 12, 2], 100, 108, 1.0, [[-6.6, -10.6, 3, 6.6, -10.6, 3, 6.6, 10.6, 3, -6.6, 10.6, 3]])
	d.z("mark_white").box2(116, 230, -0.6, 0.6, 6.8, 7.3, 0)
	d.z("steel_dark").solid([128, 10, 1, 156, 10, 1, 152, 16, 1, 132, 16, 1], -6.4, 6.4, 1)
	_gas(d, 142, 16)
	d.z("steel_dark").solid([196, 9, 1, 222, 9, 1, 218, 24, 1, 200, 24, 1], -4, 4, 0.8).box(200, 218, 21.6, 24, -7, 7, 0.6)
	d.slot("sight_front", 209, 24)
	B.nose(d, 280)

# Match tube: bead-blasted heavy profile with twelve long hand-cut flutes and a polished crown ring.
static func brl_marksman_match_tube(d: Draw) -> void:
	B.root(d)
	d.z("nickel")
	B.tube(d, [0, 11.2, 20, 11.2, 24, 13.4, 110, 13.4, 114, 12.0, 460, 11.6, 464, 13.0, 583, 12.6], 3.2, 40)
	d.z("steel_dark")
	for i in 8:
		d.at(0, 0, 0, i * 45.0).solid(Draw.oblong(287, 11.7, 330, 2.2), -1.5, 1.5, 0.4).home()
	d.z("brass").tube(110, 114, 13.8, 12).tube(460, 464, 13.6, 12)
	d.z("steel_dark").tube(566, 583, 13.4, 12)
	B.sight(d, 530, 12.8, 25, "nickel", 6)
	B.nose(d, 600, 3.2, 7.2)

# Tunable gas: a round tower with a notched dial, big L and H marks, slim tube fore and aft.
static func brl_tunable_gas_tube(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 80, 11.0, 90, 9.6, 380, 9.2, 384, 10.4, 406, 10.4, 410, 8.4])
	d.z("steel_dark").solid([204, -14, 4, 244, -14, 4, 244, 16, 3, 204, 16, 3], -11, 11, 2.0)
	d.z("brass").at(224, 0, 11)
	var notch := []
	for i in 24:
		var a := TAU * i / 24.0
		notch.append_array([cos(a) * (10.5 if i % 2 else 9.2), sin(a) * (10.5 if i % 2 else 9.2), 0])
	d.solid(notch, -1, 5, 0.6).z("steel_dark").solid(Draw.oblong(0, 0, 16, 3, 35), 4.6, 6.2, 0.4).home()
	d.text("L", 214, 8, 11, 1, 5.0).text("H", 235, 8, 11, 1, 5.0)
	_gas(d, 224, 16)
	B.sight(d, 344, 9.4, 24)

# Lancer: reinforced spear-like muzzle block, long keel fin and a lug under the nose.
static func brl_lancer_tube(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 100, 11.0, 112, 9.2, 470, 8.6, 480, 12.4, 540, 12.4, 556, 9, 560, 7])
	d.z("steel_dark").solid([470, -9, 2, 548, -9, 2, 548, -14, 1, 520, -22, 2, 494, -22, 2, 470, -12, 2], -4.4, 4.4, 1.0).box(488, 528, -21, -17, -7.4, 7.4, 0.8)
	d.slot("bayonet", 508, -22)
	for i in 4:
		d.z("nickel").at(0, 0, 0, i * 90.0 + 45).solid([482, 11, 0, 538, 11, 0, 526, 16, 1, 496, 16, 1], -1.6, 1.6, 0.4).home()
	d.z("steel_dark").solid([330, -11, 3, 362, -11, 3, 362, 15, 2, 330, 15, 2], -9, 9, 1.6)
	_gas(d, 346, 15)
	d.z("paint_red").tube(466, 470, 9.6, 8.4)
	B.sight(d, 442, 8.8, 25)

# Perforated heat sleeve round a finned core.
static func brl_shrouded_heat_sink(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 20, 11.2, 22, 8.6, 440, 8.4, 450, 7.4])
	for i in 20:
		d.z("copper").tube(34 + i * 15, 37 + i * 15, 12.6, 8.2, 0, 0, 0.2)
	var ws := []
	for i in 10:
		for a in 4:
			ws.append(d.win(48 + i * 29, a * 90 + (45 if i % 2 else 0), 18, 9, 4))
	d.z("metal").shell(d.circ(0, 0, 16, 36), 24, 334, 1.5, ws)
	d.tube(18, 28, 16.8, 9).tube(330, 342, 16.8, 8)
	B.sight(d, 396, 8.6, 24)

# Barrel and forend in one: long octagonal shroud with palm swells, vents and an accessory rail beneath.
static func brl_handguard_integrated_barrel(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 30, 11.2, 32, 8.8, 390, 8.4, 400, 7.2])
	var ws := []
	for i in 6:
		for a in [35, 145]:
			ws.append(d.win(80 + i * 38, a, 26, 7))
	d.z("alu").shell([-13, -26, 5, 13, -26, 5, 22, -14, 4, 22, 8, 4, 12, 22, 3, -12, 22, 3, -22, 8, 4, -22, -14, 4], 18, 320, 2.4, ws)
	d.z("polymer")
	for i in 8:
		d.box2(120 + i * 12, 127 + i * 12, -14, 4, 21.4, 24, 1.0)
	d.z("alu").at(0, -26, 0, 180).rail(200, 306, 0, 20, 5.4).home()
	d.slot("rail_under", 253, -31.4, 0, 180)
	d.z("steel_dark").sec([-12, -25, 5, 12, -25, 5, 21, -14, 4, 21, 7, 4, 11, 21, 3, -11, 21, 3, -21, 7, 4, -21, -14, 4], 316, 322, 1.4, [d.circ(0, 0, 9, 20)])
	d.z("alu").rail(260, 312, 21.6, 18, 5.0)
	d.slot("sight_front", 296, 26.6)

# Integral can with a small port: smooth fat suppressor from mid-length, one glowing vent slot on top.
static func brl_ported_integral_can(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 92, 11.2])
	d.z("metal")
	B.tube(d, [88, 12, 94, 18, 100, 20, 284, 20, 292, 18.6, 296, 14, 300, 13], 4.4, 40)
	for i in 7:
		d.z("steel_dark").tube(112 + i * 5, 114.4 + i * 5, 20.5, 19.4)
	d.z("hole").box(236, 262, 18.8, 20.2, -3, 3, 0).z("copper").box(239, 259, 18.6, 20.5, -1.4, 1.4, 0.2)
	d.z("steel_dark").solid([196, 19, 1, 224, 19, 1, 220, 25, 1, 200, 25, 1], -6, 6, 1)
	d.slot("sight_front", 210, 25)

# Can that wraps back over the barrel: huge outer sleeve starting right at the receiver, quilted rubber cover.
static func brl_wrap_around_integral_can(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark").cx(0, 20, 11.2, 0, 0, 0.4)
	d.z("metal")
	B.tube(d, [17, 14, 24, 19.6, 40, 21.6, 318, 21.6, 332, 20, 344, 15, 350, 14], 4.4, 40)
	d.z("rubber")
	for i in 7:
		for a in 10:
			d.at(0, 0, 0, a * 36.0 + (18 if i % 2 else 0)).solid([60 + i * 28, 20.8, 0, 84 + i * 28, 20.8, 0, 81 + i * 28, 23, 0, 63 + i * 28, 23, 0], -5.4, 5.4, 0.8).home()
	d.z("steel_dark").tube(50, 55, 22.6, 20).tube(256, 261, 22.6, 20)
	d.z("glow_green").tube(330, 331.4, 20.6, 19.4)
	d.z("steel_dark").solid([276, 20, 1, 306, 20, 1, 302, 27, 1, 280, 27, 1], -6, 6, 1)
	d.slot("sight_front", 291, 27)

# Side-ported tube: rows of raked holes with chamfered lips, brighter where the gas has cleaned the metal.
static func brl_vented_ported_barrel(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark").cx(0, 412, 6, 0, 0, 0.4)
	var ws := []
	for i in 9:
		for a in [50, 90, 130]:
			ws.append(d.win(318 + i * 9.4, a, 6.4, 4.4, 2, 30))
	d.z("metal").cx(0, 20, 11.2, 0, 0, 0.4).cx(19, 304, 12, 0, 0, 1).shell(d.circ(0, 0, 12, 30), 303, 408, 4, ws)
	for i in 3:
		d.z("nickel").tube(302 + i * 3.4, 304 + i * 3.4, 12.5, 11)
	d.z("steel_bright")
	B.tube(d, [406, 12, 414, 12, 418, 10, 420, 8])
	for i in 5:
		d.z("steel_dark").box2(60 + i * 40, 90 + i * 40, -1.2, 1.2, 11.2, 12.5, 0.3)
	B.sight(d, 276, 12, 24)

# Thin plinker: a pencil tube with a cheerful painted ring stack.
static func brl_plinker_thin(d: Draw) -> void:
	B.root(d, 9, 4)
	d.z("metal")
	B.tube(d, [0, 9, 26, 9, 34, 6.2, 432, 5.6, 433, 5.6], 2.0, 24)
	for q in [[60, "paint_yellow"], [68, "paint_red"], [76, "paint_blue"]]:
		d.z(q[1]).tube(q[0], q[0] + 6, 7.0, 5.6)
	d.z("steel_dark")
	for x in [180, 290]:
		d.tube(x, x + 9, 7.4, 5.4)
	B.sight(d, 392, 5.8, 22, "steel_dark", 5)
	B.nose(d, 450, 2.0, 5.0)

# Rimfire bull: constant fat cylinder in blue with drilled lightening holes near the breech and a recessed crown.
static func brl_target_bull_rimfire(d: Draw) -> void:
	B.root(d, 9, 4)
	d.z("steel_dark").cx(0, 20, 9.6, 0, 0, 0.4)
	d.z("paint_blue")
	B.tube(d, [18, 12, 20, 12.6, 440, 12.6, 442, 12], 2.2, 36)
	d.z("nickel").tube(440, 484, 12.6, 5)
	for i in 6:
		for a in [0, 90, 180, 270]:
			d.z("steel_dark").at(0, 0, 0, a).cy(60 + i * 22, 0, 11.4, 12.9, 5.4 - i * 0.6, 0.2).home()
	d.text("BULL 22", 300, -2.4, 12.6, -1, 5.0).text("BULL 22", 300, -2.4, 12.6, 1, 5.0)
	B.sight(d, 412, 12.4, 23)
	B.nose(d, 500, 2.2, 5.0)

# Thick-wall magnum: tapering in four hard steps, heavy ringed breech.
static func brl_thickwall_magnum(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 16, 11.2, 18, 17, 74, 17, 78, 15.4, 220, 15.4, 224, 13.8, 380, 13.8, 384, 12.4, 540, 12.2, 543, 11], 4.0, 40)
	for i in 5:
		d.z("metal").tube(24 + i * 10, 30 + i * 10, 18.2, 16)
	for x in [76, 222, 382]:
		d.z("nickel").tube(x - 1.4, x + 1.4, 15.9 - (x - 76) * 0.0108, 11)
	d.text("MAGNUM", 150, -3, 15.4, -1, 6.4).text("MAGNUM", 150, -3, 15.4, 1, 6.4)
	B.sight(d, 500, 12.4, 25)
	B.nose(d, 560, 4.0, 7.6)

# Colossus: fluted trunk like a stone column with capital rings at both ends.
static func brl_colossus_tube(d: Draw) -> void:
	B.root(d)
	d.z("metal").cx(0, 18, 11.2, 0, 0, 0.4)
	var fl := []
	for i in 28:
		var a := TAU * i / 28.0
		fl.append_array([cos(a) * (19.0 if i % 2 == 0 else 16.6), sin(a) * (19.0 if i % 2 == 0 else 16.6), 0.8])
	d.sec(fl, 60, 590, 1.0, [d.circ(0, 0, 7.4, 20)])
	d.z("steel_dark").turn([16, 0, 16, 16, 20, 21, 34, 21, 38, 18.6, 46, 18.6, 50, 22, 60, 22, 64, 19, 64, 0], 0, 0, 40)
	d.turn([586, 0, 586, 19, 590, 22, 600, 22, 604, 18.6, 612, 18.6, 616, 21, 630, 21, 634, 15, 716, 13.6, 723, 13.6, 723, 6, 720, 5.4, 700, 5.4, 700, 0], 0, 0, 40)
	d.z("brass").tube(39, 45, 19.4, 18).tube(605, 611, 19.4, 18)
	d.z("steel_dark").solid([650, 12, 1, 684, 12, 1, 678, 28, 1, 656, 28, 1], -6, 6, 1.0)
	d.slot("sight_front", 667, 28)
	B.nose(d, 740, 5.4, 9.6)

# Big-bore lever barrel: full octagon, browned finish, silver muzzle cap and a dovetailed barrel band.
static func brl_lever_bigbore(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark").cx(0, 18, 11.2, 0, 0, 0.4)
	d.z("copper").sec(Draw.gon(0, 0, 14, 8, 22.5), 17, 536, 1.2, [d.circ(0, 0, 5.4, 18)])
	d.z("nickel").sec(Draw.gon(0, 0, 15.2, 8, 22.5), 528, 543, 1.6, [d.circ(0, 0, 5.4, 18)]).sec(Draw.gon(0, 0, 15.2, 8, 22.5), 20, 32, 1.4, [d.circ(0, 0, 9, 18)])
	d.z("steel_dark").solid([398, -14, 2, 414, -14, 2, 414, -28, 6, 398, -28, 6], -8, 8, 1.6, [d.circ(406, -22, 3)])
	d.text("DRY GULCH .50", 200, -2.8, 13, -1, 5.6, "nickel")
	d.z("nickel").solid([486, 12, 1, 516, 12, 1, 512, 22, 1, 502, 22, 1], -3, 3, 0.6).box(498, 514, 20, 22, -6, 6, 0.6)
	d.slot("sight_front", 506, 22)
	B.nose(d, 560, 5.4, 8.0)

# Experimental: exposed measuring coil, mismatched sleeves held by clamps, dice pips on a cube collar.
static func brl_gambler_experimental_bore(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 120, 11.2, 124, 9, 260, 9, 264, 12, 330, 12, 336, 8.6, 543, 8.6], 4.2)
	d.z("ivory").solid([150, -16, 4, 182, -16, 4, 182, 16, 4, 150, 16, 4], -16, 16, 4)
	d.z("steel_dark")
	for q in [[158, 8], [174, -8], [166, 0], [158, -8], [174, 8]]:
		d.screw(q[0], q[1], 16, 1, 2.6, "plain", 0.4)
	for q in [[158, 8], [174, -8], [166, 0]]:
		d.screw(q[0], q[1], 16, -1, 2.6, "plain", 0.4)
	for q in [[158, 8], [174, -8]]:
		d.cy(q[0], q[1], 15.6, 16.4, 2.6, 0.2)
	d.z("copper").coil(196, 254, 11, 1.6, 9)
	for x in [122, 262, 332]:
		d.z("steel_bright").tube(x - 5, x + 5, 13.6, 8).box(x - 4, x + 4, -19, -11, -3, 3, 0.8)
	d.z("paint_red").tube(290, 296, 12.6, 11.4).z("glow_green").tube(304, 307, 12.4, 11.4)
	B.sight(d, 480, 8.8, 24)
	B.nose(d, 560, 4.2)

# Needle: tapers to almost nothing, with a pointed collar and hair-fine rings.
static func brl_needlefire_fine_bore(d: Draw) -> void:
	B.root(d)
	d.z("nickel")
	B.tube(d, [0, 11.2, 20, 11.2, 60, 13.4, 90, 11, 180, 8.4, 320, 7.0, 503, 6.6], 1.6, 36)
	for i in 12:
		d.z("steel_dark").tube(200 + i * i * 1.6, 201.4 + i * i * 1.6, 8.9 - i * 0.12, 6)
	d.z("glow_blue").tube(58, 62, 13.8, 12.6)
	for i in 3:
		d.z("steel_dark").at(0, 0, 0, i * 120.0 + 90).solid([64, 11, 0, 150, 8, 0, 64, 17, 1], -1.4, 1.4, 0.3).home()
	B.sight(d, 462, 6.8, 24, "nickel", 5)
	B.nose(d, 520, 1.8, 5.8)

# Thermal bore: cracked-lava jacket, glowing seams under dark plates, heat cage at the mouth.
static func brl_cinder_thermal_bore(d: Draw) -> void:
	B.root(d)
	d.z("steel_dark")
	B.tube(d, [0, 11.2, 22, 11.2, 24, 9.0, 543, 9.0], 4.0)
	d.z("glow_amber").cx(26, 330, 11.2, 0, 0, 1)
	d.z("steel_dark")
	for i in 8:
		for a in 6:
			var x := 28.0 + i * 38 + (19 if a % 2 else 0)
			if x > 310:
				continue
			d.at(0, 0, 0, a * 60.0).solid([x, 10, 0, x + 34, 10, 0, x + 32, 13.6, 0, x + 4, 13.6, 0], -5.8, 5.8, 1.0).home()
	d.z("metal").tube(20, 28, 14.2, 9).tube(326, 336, 14.2, 9)
	for a in 6:
		d.at(0, 0, 0, a * 60.0).box(470, 528, 11, 14, -1.8, 1.8, 0.6).home()
	d.tube(466, 472, 14.4, 8).tube(526, 532, 14.4, 8).z("glow_amber").cx(473, 525, 9.6, 0, 0, 0)
	B.sight(d, 420, 9, 24)
	B.nose(d, 560, 4.0)

# Pressure relief: three spring-loaded blow-off valves standing along the top, red caps, burst-disc collar.
static func brl_pressure_relief_bore(d: Draw) -> void:
	B.root(d)
	d.z("metal")
	B.tube(d, [0, 11.2, 20, 11.2, 22, 13, 360, 12, 366, 10, 543, 9.6], 3.6)
	for i in 3:
		var x := 380.0 + i * 24
		for s in [1.0, -1.0]:
			d.z("brass").at(x, 0, 0, 90 * s).cy(0, 0, 8, 14, 5, 0.8).z("steel_bright").turn_y([14, 3, 15, 4.4, 16, 3, 17, 4.4, 18, 3, 19, 4.4, 20, 3, 20, 0, 14, 0], 0, 0, 14).z("paint_red").cy(0, 0, 20, 23, 5, 1).home()
	d.z("steel_dark").turn([356, 0, 356, 15, 360, 16.4, 370, 16.4, 374, 15, 374, 0], 0, 0, 32)
	for a in 8:
		d.z("steel_bright").at(0, 0, 0, a * 45.0).cy(365, 0, 15, 17.4, 2, 0.4).home()
	for i in 4:
		d.z("paint_yellow").tube(60 + i * 60, 64 + i * 60, 13.3, 12)
	B.sight(d, 490, 9.8, 24)
	B.nose(d, 560, 3.6, 7.2)

# Two bores and a sleeve: over-under tubes in a sliding collar with a lettered window.
static func brl_dual_caliber_swap(d: Draw) -> void:
	B.root(d)
	d.z("metal").cx(0, 24, 11.2, 0, 0, 0.6)
	B.tube(d, [22, 9.0, 440, 8.4, 450, 7.6], 3.0)
	d.z("steel_dark").tube(30, 446, 7.2, 4.2, -17)
	d.z("alu").sec([-13, -27, 7, 13, -27, 7, 13, 13, 7, -13, 13, 7], 120, 210, 2.0)
	d.z("steel_dark").box2(134, 196, -20, 6, 12.4, 13.6, 0.6)
	d.text("R", 150, -13, 13.6, -1, 10).text("B", 182, -13, 13.6, -1, 10, "paint_orange").text("R", 150, -13, 13.6, 1, 10).text("B", 182, -13, 13.6, 1, 10, "paint_orange")
	for x in [60, 300, 420]:
		d.z("nickel").sec([-9.6, -25, 8, 9.6, -25, 8, 9.6, 10, 8, -9.6, 10, 8], x, x + 12, 1.0)
	d.z("paint_orange").tube(438, 442, 8.0, 6, -17)
	B.sight(d, 380, 8.8, 24)

# Insert liner: a bright inner tube standing proud of a cutaway battle barrel, with a pull ring and bayonet slots.
static func brl_subcaliber_insert_liner(d: Draw) -> void:
	B.root(d)
	d.z("metal").cx(0, 20, 11.2, 0, 0, 0.4).shell(d.circ(0, 0, 13.4, 32), 19, 452, 3.0, [d.win(110, 0, 110, 9, 4), d.win(110, 180, 110, 9, 4), d.win(260, 60, 110, 9, 4), d.win(260, 240, 110, 9, 4)])
	d.z("nickel")
	B.tube(d, [10, 8.4, 470, 8.4, 474, 10.4, 484, 10.4, 488, 7.4, 500, 7.0], 1.8)
	for i in 14:
		d.z("brass").tube(62 + i * 7.4, 64 + i * 7.4, 9.0, 8)
	d.z("steel_dark").tube(446, 456, 14.4, 9)
	d.z("paint_orange").wire([Vector3(478, 9, 0), Vector3(484, 18, 0), Vector3(496, 20, 0), Vector3(500, 12, 0), Vector3(490, 7, 0)], 1.6, 6)
	B.sight(d, 410, 13.2, 25)
