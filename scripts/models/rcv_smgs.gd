extends RefCounted
## Submachine gun receivers. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const COCK := [[0.0, 0.0], [0.08, 0.0], [0.35, 1.0], [0.45, 1.0], [0.8, 0.0], [1.0, 0.0]]

# Stamped tube gun: pressed ribs, a side cocking knob in a long slot, welded seams.
static func rcv_nettle_rush(d: Draw) -> void:
	d.z("metal").shell(d.circ(0, 0, 20.5, 32), -186, 6, 1.6, [d.win(-112, 20, 58, 15, 4), d.win(-84, 140, 118, 6)])
	d.z("steel_dark").cx(-184, 4, 18.4, 0, 0, 0)
	for x in [-178, -172, -38, -30, -22, -14]:
		d.z("metal").turn([x - 2.0, 20.0, x - 0.8, 21.6, x + 0.8, 21.6, x + 2.0, 20.0], 0, 0, 32)
	d.z("steel_bright").move("bolt_knob", "slide", Vector3(-1, 0, 0), 84, Vector3.ZERO, COCK)
	d.at(-34, 0, 0, -50).cy(0, 0, 16, 26, 3.4).z("steel_dark").knurl("y", 0, 0, 26, 38, 6.0, 14, 0.7, 1.2).home()
	d.z("steel_bright").at(-112, 0, 0, 70).box(-20, 24, 18.5, 19.6, -6, 6, 0.4).home().still()
	d.z("alu").box(-176, 0, 18, 25, -8, 8, 1.2).rail(-176, 0, 24.6, 19, 5.4)
	# nettle leaves painted on the tube
	for k in 3:
		d.at(-70 + k * 12.0, 0, 0, 62 - k * 6.0, 0, 0).z("paint_green").plan([-7, 0, 0, -2, -3.6, 0, 0, -2.6, 0, 3, -3, 0, 8, 0, 0, 3, 3, 0, 0, 2.6, 0, -2, 3.6, 0], 20.2, 21.2, 0.1).home()
	# folded sheet lower with pressed panels
	var lower := [-182, -14, 2, 2, -14, 2, 2, -40, 5, -6, -46, 3, -10, -92, 2, -45, -92, 2, -43, -46, 5, -86, -46, 3, -92, -58, 3, -122, -58, 4, -138, -44, 8, -182, -38, 8]
	d.z("metal").body(lower, 30, 2.0, [[[-176, -34, 3, -140, -38, 3, -130, -22, 3, -176, -22, 3], 0.8, ""], [[-39, -84, 3, -15, -84, 3, -12, -52, 3, -39, -52, 3], 0.8, ""]])
	d.box(-47, -8, -96, -90, -17, 17, 1.4)
	for i in 6:
		d.box2(-172 + i * 6.4, -169.6 + i * 6.4, -34, -25, 13.6, 15.4, 0.5)
	C.guard(d, -45, -60, -101, -57, -86, 10, 2.6)
	d.z("steel_dark").screw2(-66, -30, 15, 2.6, "pin", 0.5).screw2(-150, -30, 14.2, 2.6, "slot", 0.4).screw2(-14, -26, 15, 2.6, "slot", 0.5)
	d.strap([-48, -62, -52, -74, -50, -88, -54, -96], 9, 2.4, 4)
	d.text("NETTLE", -34, -36, 15, -1, 5.0).text("RUSH 9", -34, -42.6, 15, -1, 3.6)
	d.z("metal").tube(4, 15.5, 18, 12)
	d.z("steel_dark").knurl("x", 0, 0, -196, -184, 21, 28, 0.8, 1.0)
	C.slots(d, {"hw": 15.0, "rear": -196, "top": 30, "mag": [-27.5, -96.0], "trg": [-68, -30], "saf": [-96, -28], "port": [-112, 7], "port_z": 20, "rel": [-60, -20], "chg": [-186, 16], "cut_x": -88, "aux": [-160, -42], "rear_x": -164})
	C.rail3(d, -150, -26, 30)

# Slim folding slab: limestone-like strata lines, a big rear hinge knuckle, magazine well that reads as a folding leg.
static func rcv_karst_folding(d: Draw) -> void:
	var port := [-124, 0, 3, -76, 0, 3, -76, 14, 3, -124, 14, 3]
	var strata := []
	for i in 4:
		strata.append([-166, -18 + i * 5.2, 0.8, -8 - i * 6, -18 + i * 5.2, 0.8, -8 - i * 6, -16.4 + i * 5.2, 0.8, -166, -16.4 + i * 5.2, 0.8])
	d.z("alu").solid([-178, -26, 5, -8, -26, 4, 4, -18, 4, 4, 12, 8, -8, 20, 6, -166, 20, 6, -178, 12, 5], -14.5, 14.5, 2.6, [], [[port, 5.0, "hole"]] + strata.slice(0, 3), strata, 1.0)
	C.breech(d, -123, -77, 14.5, 7, 6)
	d.z("alu").box(-150, -40, 19, 22, -8, 8, 1.0)
	d.z("polymer").solid([-60, -22, 4, -14, -22, 4, -10, -34, 6, -12, -92, 2, -46, -92, 2, -50, -40, 8, -64, -34, 6], -16.5, 16.5, 2.4, [], [[Draw.oblong(-30, -66, 40, 16, 90), 1.2, ""]], [[Draw.oblong(-30, -66, 40, 16, 90), 1.2, ""]])
	d.z("steel_dark").cz(-34, -34, -18.2, 18.2, 9, 1.4).z("steel_bright").cz(-34, -34, -19, 19, 4.4, 0.8)
	d.z("steel_dark").box2(-50, -8, -95, -88, 12, 18, 1)
	d.z("polymer").solid([-172, -22, 2, -56, -22, 2, -58, -32, 3, -86, -36, 3, -90, -54, 3, -116, -54, 4, -128, -36, 6, -172, -30, 4], -13.5, 13.5, 2)
	C.guard(d.z("steel_dark"), -48, -44, -98, -52, -80, 9, 2.8)
	# rear hinge
	d.z("steel_dark").cy(-184, 0, -22, -8, 8.5, 1.2).cy(-184, 0, 8, 19, 8.5, 1.2).z("alu").cy(-184, 0, -7.4, 7.4, 8.5, 1.2).box(-200, -182, -7.4, 7.4, -10, 10, 1.4)
	d.z("steel_bright").cy(-184, 0, -24, 21, 3.2, 0.6)
	d.z("paint_orange").at(-168, -6, -14).cz(0, 0, -3, 1, 4, 0.6).home()
	d.z("steel_bright").move("side_tab", "slide", Vector3(-1, 0, 0), 60, Vector3.ZERO, COCK).box(-62, -50, 16, 19.4, -20, -8, 1).still()
	d.text("KARST", -124, -30, 13.5, -1, 4.6)
	d.z("steel_dark").tube(4, 15.5, 15, 11.5)
	C.slots(d, {"hw": 14, "rear": -200, "top": 22, "mag": [-29, -94], "trg": [-70, -26], "saf": [-96, -26], "port": [-100, 7], "port_z": 14.5, "rel": [-60, -16], "chg": [-180, 14], "cut_x": -84, "aux": [-150, -32], "rear_x": -146, "grip": [-103, -53]})

# Chess rook: battlements along the top and round the nose, thick slab sides, huge squared guard.
static func rcv_rook_brawler(d: Draw) -> void:
	var port := [-136, 0, 2, -78, 0, 2, -78, 16, 2, -136, 16, 2]
	d.z("metal").solid([-196, -30, 3, 6, -30, 3, 6, 26, 3, -196, 26, 3], -22, 22, 4.5, [], [[port, 9.0, "hole"], [[-66, -22, 3, -6, -22, 3, -6, 16, 3, -66, 16, 3], 1.6, ""]], [[[-66, -22, 3, -6, -22, 3, -6, 16, 3, -66, 16, 3], 1.6, ""], [[-186, -22, 3, -80, -22, 3, -80, 16, 3, -186, 16, 3], 1.6, ""]])
	C.breech(d, -135, -79, 22, 8, 10)
	# rook crest on both flanks
	for s in [1.0, -1.0]:
		d.z("ivory").patch([-46, -16, 0, -26, -16, 0, -26, -12, 0, -29, -9, 0, -30, 2, 0, -27, 4, 0, -27, 11, 0, -31, 11, 0, -31, 7.5, 0, -34, 7.5, 0, -34, 11, 0, -38, 11, 0, -38, 7.5, 0, -41, 7.5, 0, -41, 11, 0, -45, 11, 0, -45, 4, 0, -42, 2, 0, -43, -9, 0, -46, -12, 0], 20.4, s, 0.5)
	for i in 8:
		d.z("metal").box2(-192 + i * 25.4, -178 + i * 25.4, 24, 34, 10, 21, 1.4)
	d.z("alu").box(-194, 4, 24, 29, -9, 9, 1).rail(-194, 4, 28.6)
	for a in 6:
		d.z("metal").at(6, 0, 0, a * 60).box(0, 12, 14, 20, -5.4, 5.4, 1).home()
	d.z("metal").tube(4, 10, 20, 12)
	d.solid([-196, -28, 1, 4, -28, 1, 4, -50, 6, -4, -102, 3, -52, -102, 3, -54, -52, 6, -90, -50, 3, -92, -58, 3, -124, -58, 4, -140, -46, 6, -196, -46, 4], -18, 18, 3, [], [[[-46, -94, 3, -12, -94, 3, -8, -58, 3, -46, -58, 3], 1.4, ""]], [[[-46, -94, 3, -12, -94, 3, -8, -58, 3, -46, -58, 3], 1.4, ""]])
	d.solid([-56, -108, 2, 0, -108, 2, 0, -98, 2, -56, -98, 2], -21, 21, 3)
	d.strap([-52, -56, -54, -92, -60, -98, -96, -98, -102, -92, -104, -56], 16, 6, 3)
	d.z("steel_dark").screw2(-14, -40, 18, 4, "hex", 1.4).screw2(-180, -38, 18, 4, "hex", 1.4).screw2(-72, -40, 18, 2.6, "pin", 0.6)
	d.z("steel_bright").move("bolt_block", "slide", Vector3(-1, 0, 0), 64, Vector3.ZERO, COCK).box(-74, -56, 18, 24, -34, -18, 1.4).still()
	d.text("BRAWLER", -134, -6, 20.4, -1, 9.0)
	C.tail(d, -209, 20)
	C.slots(d, {"hw": 18, "rear": -209, "top": 34.2, "mag": [-28, -106], "trg": [-74, -38], "saf": [-108, -36], "port": [-107, 8], "port_z": 22, "rel": [-64, -22], "chg": [-196, 20], "cut_x": -96, "aux": [-166, -46], "rear_x": -176, "grip": [-108, -57]})
	C.rail3(d, -168, -22, 34.2)

# Smooth one-piece shell with a sunk needle window, thumb swoop and a top-mounted clear shroud line.
static func rcv_silken_pdw(d: Draw) -> void:
	d.z("polymer").loft([[-186, 2, 0, 15, 14, 2.4], [-168, 1, 0, 22, 18, 2.6], [-110, 0, 0, 25, 19.5, 2.8], [-50, -1, 0, 26, 19.5, 2.8], [-10, -3, 0, 22, 18, 2.6], [8, -2, 0, 16, 16, 2.2]], 4, 6)
	d.z("hole").solid(Draw.oblong(-104, 6, 56, 13), 8, 19.7, 0.4)
	d.z("steel_bright").cx(-130, -88, 5.4, 6, 14.6, 0.8).cx(-88, -78, 3.6, 6, 14.6, 0.8)
	# window bezel
	d.z("alu").solid(Draw.oblong(-104, 6, 64, 21), 16, 20.6, 0.8, [Draw.oblong(-104, 6, 55, 12.4)])
	# needle row strip on the left
	d.z("alu").solid(Draw.oblong(-92, 4, 110, 15), -20.6, -16, 0.8, [], [], [[Draw.oblong(-92, 4, 103, 9), 1.0, "hole"]])
	for i in 11:
		d.z("brass").box(-139 + i * 9, -137 + i * 9, 0.6, 7.4, -20.6, -19.2, 0.3).z("steel_bright").box(-138.6 + i * 9, -137.4 + i * 9, 5.6, 8.0, -20.5, -19.3, 0.2)
	d.z("polymer").loft([[-26, -14, -95, 20, 15, 3.0], [-29, -50, -92, 21, 15, 3.4], [-29, -90, -90, 22, 16.5, 3.8]], 3, 4)
	d.loft([[-100, -14, -92, 20, 13, 2.6], [-102, -34, -96, 17, 13, 2.8], [-104, -54, -98, 17, 14, 3.4]], 3, 3)
	# one flowing guard
	d.strap([-40, -52, -52, -80, -78, -88, -104, -80, -118, -56], 13, 4.4, 6)
	d.z("rubber").solid([-168, -12, 4, -120, -17, 6, -112, -22, 2, -168, -20, 3], -18.6, 18.6, 1.6)
	d.z("alu").rail(-156, -18, 24.4, 17, 5.2, 9).box(-158, -16, 20, 25, -7, 7, 1)
	d.z("glow_blue").box2(-60, -36, -12, -10.6, 18.4, 19.8, 0.3)
	d.z("steel_bright").move("slide_cover", "slide", Vector3(-1, 0, 0), 40, Vector3.ZERO, COCK).box2(-34, -20, 12, 20, 14.0, 17.6, 1.2).still()
	d.z("alu").tube(4, 15.5, 16, 11.5)
	C.tail(d, -194, 16)
	C.slots(d, {"hw": 14, "rear": -194, "top": 29.4, "mag": [-29, -92], "trg": [-72, -28], "saf": [-116, -20], "port": [-104, 6], "port_z": 20, "rel": [-54, -4], "chg": [-182, 17], "cut_x": -88, "aux": [-142, -21], "rear_x": -142, "grip": [-105, -54]})
	C.rail3(d, -136, -36, 29.4)

# Two decks: a heavy counter-mass tube rides above the bore, joined by three ladder bridges you can see through.
static func rcv_stacker_frame(d: Draw) -> void:
	d.z("metal").shell(d.circ(0, 0, 18, 28), -180, 6, 2, [d.win(-104, 0, 52, 15, 3)])
	d.z("steel_dark").cx(-178, 4, 15.6, 0, 0, 0)
	d.z("steel_bright").box(-128, -80, -5.6, 5.6, 14, 16.8, 0.6)
	d.z("steel_dark").cx(-190, 26, 15, 40, 0, 2.6).z("alu").turn([24, 0, 24, 13.4, 30, 11, 32, 8, 32, 0], 40, 0, 26)
	for x in [-176, -152, -8, 12]:
		d.z("nickel").tube(x - 3, x + 3, 16, 14.8, 40)
	d.z("alu")
	for x in [-168, -92, -14]:
		d.solid([x - 12, 12, 2, x + 12, 12, 2, x + 7, 30, 2, x - 7, 30, 2], -9, 9, 1.6)
	d.box(-172, -4, 53, 57, -9, 9, 1).rail(-172, -4, 56.6)
	d.move("mass", "slide", Vector3(-1, 0, 0), 40, Vector3.ZERO, COCK).z("paint_red").box2(-60, -50, 36, 44, 14.0, 18, 1).still()
	d.z("alu").body([-182, -12, 1, 2, -12, 1, 4, -36, 5, -6, -46, 3, -10, -94, 2, -46, -94, 2, -46, -46, 6, -86, -46, 3, -92, -57, 2, -122, -57, 4, -136, -42, 6, -182, -36, 4], 30, 1.8, [[[-172, -31, 3, -142, -35, 3, -132, -20, 3, -172, -20, 3], 1.0, ""]])
	for i in 4:
		d.box2(-42 + i * 0.6, -13 - i * 0.6, -88 + i * 9, -84 + i * 9, 14, 16.4, 0.8)
	C.guard(d.z("alu"), -46, -58, -100, -56, -86, 10, 3)
	d.z("steel_dark").screw2(-14, -24, 15, 3, "torx").screw2(-168, -26, 13.8, 3, "torx").screw2(-70, -30, 15, 2.4, "pin", 0.4)
	d.z("steel_dark").tube(4, 15.5, 17, 11.5)
	C.tail(d, -194, 18)
	C.slots(d, {"hw": 15, "rear": -194, "top": 62.2, "mag": [-28, -94], "trg": [-68, -30], "saf": [-96, -28], "port": [-104, 0], "port_z": 18, "rel": [-60, -20], "chg": [-184, 14], "cut_x": -92, "aux": [-160, -40], "rear_x": -158})
	C.rail3(d, -150, -28, 62.2)

# Open frame: welded rod cage round a bare bolt and its big spring, crude folded magazine box, bolt-on tin guard.
static func rcv_dune_rattler(d: Draw) -> void:
	d.z("metal")
	for yy in [17, -17]:
		for zz in [13, -13]:
			d.wire([Vector3(-182, yy, zz), Vector3(4, yy, zz)], 3.0, 1, 8)
	for x in [-182, -134, -64, 0]:
		d.sec([-18, -21, 3, 18, -21, 3, 18, 21, 3, -18, 21, 3], x - 3, x + 3, 0.6, [d.circ(0, 0, 11.5, 18)])
	for zz in [14, -14]:
		d.wire([Vector3(-61, 17, zz), Vector3(-3, -17, zz)], 2.4, 1, 7)
	d.z("steel_dark").move("bolt_mass", "slide", Vector3(-1, 0, 0), 42, Vector3.ZERO, COCK).cx(-128, -70, 11, 0, 0, 1.4).z("steel_bright").at(-96, 0, 0, -90).cy(0, 0, 8, 26, 3.2, 0.6).home().z("rubber").at(-96, 0, 0, -90).cy(0, 0, 22, 34, 5, 1.4).home().still()
	d.z("steel_bright").coil(-178, -130, 9, 1.4, 8)
	d.z("metal").box(-184, 4, 20, 24, -8, 8, 0.8)
	d.z("paint_yellow").body([-130, -19, 1, 2, -19, 1, 2, -30, 2, -10, -34, 3, -12, -92, 1, -46, -92, 1, -46, -36, 4, -86, -36, 2, -92, -56, 2, -118, -56, 3, -130, -36, 3], 28, 1.0, [[[-40, -86, 2, -18, -86, 2, -18, -42, 2, -40, -42, 2], 1.0, "metal"]])
	d.z("metal").box2(-48, -10, -96, -89, 12, 16, 0.8)
	d.z("steel_dark").strap([-46, -52, -48, -82, -98, -84, -106, -56], 14, 2.0, 1)
	d.screw2(-4, -25, 14, 3.4, "slot", 1.2).screw2(-60, -27, 14, 3.4, "slot", 1.2).screw2(-122, -27, 14, 3.4, "slot", 1.2)
	# frayed wire wrap on the front cage
	d.z("copper")
	for i in 6:
		d.at(-52 + i * 4.4, 17, 13).turn([-2, 3, 0, 5, 2, 3], 0, 0, 10).home()
	d.z("metal").tube(0, 15.5, 16, 11.5)
	C.tail(d, -196, 17)
	C.slots(d, {"hw": 14, "rear": -196, "top": 24, "mag": [-29, -94], "trg": [-68, -28], "saf": [-104, -27], "port": [-98, 0], "port_z": 14, "rel": [-60, -24], "chg": [-186, 15], "cut_x": -100, "aux": [-160, -22], "rear_x": -152, "grip": [-100, -55]})

# Quiet gun: fat round-shouldered housing in ribbed rubber, baffle rings seen through slits, sealed port gasket.
static func rcv_hush_low_sig(d: Draw) -> void:
	d.z("rubber").turn([-186, 0, -186, 17, -180, 22, -160, 25, -146, 25.6, -146, 24, -142, 24, -142, 25.6, -40, 25.6, -40, 24, -36, 24, -36, 25.6, -10, 25, 4, 21, 14, 18, 14, 0], 0, 0, 36)
	# baffle slits
	d.z("hole")
	for a in [38, 142]:
		for i in 5:
			d.at(-24 - 0, 0, 0, -a + 90).box(-108 + i * 18, -98 + i * 18, 24.6, 25.8, -7, 7, 0.4).home()
	d.z("copper")
	for a in [38, 142]:
		for i in 5:
			d.at(-24, 0, 0, -a + 90).box(-104.4 + i * 18, -101.6 + i * 18, 24.8, 26.2, -6, 6, 0.3).home()
	d.z("alu").solid(Draw.oblong(-98, 0, 66, 22), 20, 26.4, 1.2, [], [[Draw.oblong(-98, 0, 56, 12), 3.0, "hole"]])
	d.z("steel_bright").box(-122, -80, -4, 4, 23.6, 25.0, 0.6)
	d.z("alu").box(-160, -20, 22, 30, -9, 9, 2)
	d.z("polymer").solid([-178, -16, 2, 0, -16, 2, 0, -36, 8, -8, -46, 4, -11, -92, 3, -46, -92, 3, -47, -46, 8, -84, -46, 4, -90, -57, 3, -122, -57, 5, -140, -42, 10, -178, -36, 10], -16, 16, 4.0)
	d.z("fabric").box2(-44, -13, -84, -52, 15, 16.8, 1.0)
	C.guard(d.z("polymer"), -47, -58, -100, -56, -88, 13, 5)
	d.z("steel_dark").move("mute_dial", "rotate", Vector3(1, 0, 0), 60, Vector3.ZERO, COCK).knurl("x", 0, 0, -196, -186, 19, 30, 0.8, 1.4).still()
	d.z("glow_green").box(-3, -1, 24.0, 25.0, -5, 5, 0.2)
	d.text("HUSH", -150, -33, 16, -1, 5.0).text("SUBSONIC ONLY", -120, -26, 16, 1, 3.0)
	C.slots(d, {"hw": 16, "rear": -196, "top": 30, "mag": [-28, -92], "trg": [-68, -30], "saf": [-96, -30], "port": [-98, 0], "port_z": 26, "rel": [-58, -26], "chg": [-182, 20], "cut_x": -86, "aux": [-160, -37], "rear_x": -148})

# Drum gun: the frame itself bulges into a round drum housing with a spoked side plate and a hand crank.
static func rcv_tumbler_drum_smg(d: Draw) -> void:
	d.z("metal").solid([-194, -20, 3, 4, -20, 3, 4, 14, 6, -8, 22, 6, -194, 22, 6], -18, 18, 3.0, [], [[[-140, 2, 2, -88, 2, 2, -88, 16, 2, -140, 16, 2], 6.0, "hole"]] + Draw.grooves(-184, -148, 4, -10, 14, 4, 0, 2), Draw.grooves(-184, -92, 9, -10, 14, 4, 0, 2), 1.6)
	C.breech(d, -139, -89, 18, 9, 7)
	d.z("wood").box2(-80, -2, 0, 14, 17, 21, 2)
	# drum housing across the gun
	d.z("steel_dark").at(-30, -44, 0).turn_z([-25, 0, -25, 34, -21, 38, 21, 38, 25, 34, 25, 0], 0, 0, 40).home()
	d.z("nickel").at(-30, -44, 0).turn_z([-26.4, 0, -26.4, 9, -25, 10, 25, 10, 26.4, 9, 26.4, 0], 0, 0, 24).home()
	for i in 8:
		var a := deg_to_rad(i * 45.0 + 22.5)
		d.z("metal").screw2(-30 + cos(a) * 28, -44 + sin(a) * 28, 25, 2.6, "slot", 1.0)
		d.z("brass").side2(Draw.oblong(-30 + cos(a + 0.39) * 20, -44 + sin(a + 0.39) * 20, 15, 4.6, i * 45.0 + 45.0), 24.4, 25.9, 0.4)
	d.z("steel_bright").move("crank", "rotate", Vector3(0, 0, 1), 360, Vector3(-30, -44, 0), COCK).solid(Draw.oblong(-30, -54, 30, 8, 90), 26, 29, 0.8).z("wood").cz(-30, -66, 28, 42, 4.6, 1.4).still()
	d.z("metal").solid([-52, -74, 3, -8, -74, 3, -10, -98, 2, -50, -98, 2], -17, 17, 2)
	d.solid([-190, -19, 1, -60, -19, 1, -64, -42, 4, -88, -46, 3, -92, -57, 3, -122, -57, 4, -140, -42, 6, -190, -38, 4], -15, 15, 2, [], [[[-182, -33, 3, -146, -36, 3, -136, -25, 3, -182, -25, 3], 1.0, ""]], [[[-182, -33, 3, -146, -36, 3, -136, -25, 3, -182, -25, 3], 1.0, ""]])
	C.guard(d, -60, -58, -100, -56, -88, 11, 3.4)
	d.z("metal").tube(4, 15.5, 17, 11.5).box(-190, 0, 21, 24, -7, 7, 0.8)
	C.tail(d, -207, 18)
	C.slots(d, {"hw": 15, "rear": -207, "top": 24, "mag": [-30, -98], "trg": [-78, -31], "saf": [-108, -29], "port": [-114, 9], "port_z": 18, "rel": [-76, -8], "chg": [-196, 15], "cut_x": -84, "aux": [-168, -38], "rear_x": -160})

# One-hand machine pistol: very short, magazine right ahead of the grip, dished sides, lanyard ring, twin flip marks.
static func rcv_whisk_skirmisher(d: Draw) -> void:
	d.z("alu").solid([-142, -20, 4, 0, -20, 3, 6, -12, 3, 6, 10, 6, -4, 19, 5, -126, 19, 8, -142, 10, 6], -15.5, 15.5, 3.2, [], [[[-108, 0, 4, -66, 0, 4, -62, 13, 4, -104, 13, 4], 5.0, "hole"], [[-56, -14, 4, -10, -14, 4, -4, -6, 3, -10, 10, 5, -48, 10, 5], 1.6, ""]], [[[-130, -14, 5, -10, -14, 4, -4, -6, 3, -10, 10, 5, -118, 10, 6], 1.6, ""]])
	C.breech(d, -105, -66, 15.5, 6.4, 5.8)
	for i in 3:
		d.z("paint_blue").side2(Draw.oblong(-40 + i * 9, -2, 17, 4, 70, 0.4), 13.4, 14.6, 0.2)
	d.z("steel_dark").screw2(-4, -14, 15.5, 2.4, "torx").screw2(-134, -10, 14.4, 2.4, "torx")
	d.z("polymer").solid([-140, -17, 1, 0, -17, 2, 0, -32, 6, -8, -38, 3, -10, -88, 3, -44, -88, 3, -46, -40, 6, -76, -38, 3, -82, -54, 3, -112, -54, 4, -126, -32, 6, -140, -30, 5], -14.5, 14.5, 2.6, [], [[Draw.oblong(-27, -62, 40, 14, 90), 1.2, ""]], [[Draw.oblong(-27, -62, 40, 14, 90), 1.2, ""]])
	d.z("rubber")
	for i in 4:
		d.box2(-34, -20, -78 + i * 9, -75 + i * 9, 13, 14.8, 0.6)
	d.strap([-45, -46, -47, -66, -56, -76, -76, -76, -86, -68, -89, -53], 11, 4, 4)
	d.z("steel_bright").move("top_knob", "slide", Vector3(-1, 0, 0), 40, Vector3.ZERO, COCK).cy(-44, 0, 18, 26, 4, 0.8).z("steel_dark").turn_y([25, 0, 25, 6, 27, 8, 30, 8, 32, 6, 32, 0], -44, 0, 20).still()
	d.z("steel_bright").wire([Vector3(-140, -26, 0), Vector3(-150, -28, 0), Vector3(-153, -36, 0), Vector3(-146, -41, 0), Vector3(-138, -36, 0), Vector3(-138, -28, 0)], 1.8, 5)
	d.z("alu").tube(2, 15.5, 14.5, 11)
	d.z("steel_dark").cx(-150, -140, 14, 0, 0, 1.2)
	C.slots(d, {"hw": 14.5, "rear": -150, "top": 19, "mag": [-27, -88], "trg": [-64, -27], "saf": [-88, -26], "port": [-86, 6], "port_z": 15.5, "rel": [-54, -22], "chg": [-138, 12], "cut_x": -92, "aux": [-128, -30], "rear_x": -126, "grip": [-94, -53], "bolt": -10})
	d.slot("bolt", -10, 0, 0, 0, 0, 0, Vector3(0.8, 0.85, 0.85))
