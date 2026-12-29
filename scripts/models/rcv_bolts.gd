extends RefCounted
## Bolt-action receivers, each with its own grip because the class has no grip slot. The bolt handle moves with the action.
## See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const LIFT := [[0.0, 0.0], [0.2, 0.0], [0.32, 1.0], [0.74, 1.0], [0.86, 0.0], [1.0, 0.0]]
const PULL := [[0.0, 0.0], [0.3, 0.0], [0.46, 1.0], [0.56, 1.0], [0.74, 0.0], [1.0, 0.0]]

## Turned bolt body seen in the port, with a bent handle and knob.
static func _bolt(d: Draw, x: float, r: float, knob: float, reach := 34.0, drop := -30.0, zone := "steel_bright") -> void:
	d.z(zone).move("bolt_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL)
	d.cx(x - 26, x + 78, r, 0, 0, 1.0)
	d.wire([Vector3(x, 0, r - 2), Vector3(x, -3, r + 9), Vector3(x - 4, drop * 0.55, r + reach * 0.7), Vector3(x - 9, drop, r + reach)], 3.6, 5, 12)
	_knob(d, x - 9, drop, r + reach, -36)
	d.ball(x - 10, drop - 3, r + reach + 2, knob).still()

## Where a knob part screws onto the handle: local -Y points on along the handle. What is drawn next, up to still(), is the
## receiver's own knob, which a knob part replaces.
static func _knob(d: Draw, x: float, y: float, zz: float, rx: float) -> void:
	d.still().slot("charging_handle", x, y, zz, rx)
	d.move("own_charging_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL)

# Aluminium chassis sniper: long flat-top action, skeleton spine, tall upright grip.
static func rcv_longwatch_sniper(d: Draw) -> void:
	var sec := [-14, -15, 3, 14, -15, 3, 18, -4, 5, 17, 14, 5, 10, 20, 2, -10, 20, 2, -17, 14, 5, -18, -4, 5]
	d.z("metal").sec(sec, -96, 6, 1.2).sec(sec, -232, -166, 1.2)
	d.sec([-14, -15, 3, 14, -15, 3, 17, -6, 3, 8, -9, 2, -8, -9, 2, -17, 4, 3, -18, -4, 5], -168, -94, 0)
	d.sec([-17.5, -6, 2, -11, -6, 2, -11, 20, 1, -17, 14, 5], -168, -94, 0)
	_bolt(d, -196, 10.5, 8.5, 32, -34)
	d.z("alu").rail(-230, 6, 20, 21, 5.8)
	d.box(-96, 4, 14, 21, -9, 9, 0.6).box(-230, -168, 14, 21, -9, 9, 0.6)
	# chassis
	d.z("alu").solid([-236, -13, 2, 58, -13, 2, 58, -34, 6, 20, -44, 6, 0, -48, 2, -2, -80, 2, -62, -80, 2, -62, -50, 4, -112, -46, 6, -124, -56, 4, -160, -56, 6, -176, -38, 12, -236, -32, 6], -17, 17, 2.0,
		[[8, -36, 3, 24, -34, 3, 50, -28, 3, 50, -20, 3, 8, -20, 3], [-226, -28, 2, -186, -32, 3, -170, -24, 3, -226, -20, 2]],
		[[[-54, -74, 3, -10, -74, 3, -8, -50, 3, -54, -48, 3], 1.0, ""]], [[[-54, -74, 3, -10, -74, 3, -8, -50, 3, -54, -48, 3], 1.0, ""]])
	d.box(-66, 2, -85, -79, -20, 20, 1.6)
	C.guard(d, -64, -58, -122, -54, -84, 12, 4.4)
	d.z("polymer").loft([[-140, -50, -98, 21, 15, 3.4], [-146, -78, -97, 18, 15.5, 2.8], [-150, -112, -96, 20, 16, 2.8], [-153, -138, -96, 24, 17, 3.2]], 3, 4)
	d.z("rubber")
	for i in 6:
		d.at(-145.5 - i * 1.2, -72 - i * 9.5, 0, 0, 0, -96).loft([[-1.6, 0, 0, 19.4, 16.6, 2.8], [1.6, 0, 0, 19.4, 16.6, 2.8]], 0.8, 1).home()
	d.z("steel_dark").screw2(38, -17, 17, 2.6).screw2(-118, -30, 17, 3.0).screw2(-228, -17, 17, 2.6).screw2(-4, -38, 17, 3.0)
	d.strap([-64, -60, -69, -70, -66, -82, -71, -90], 12, 3.0, 4)
	d.text("LONGWATCH", -32, -64, 16, -1, 4.0).text("LONG ACTION", -60, 2, 17.9, -1, 3.4)
	d.z("metal").tube(4, 15.5, 19, 12)
	C.tail(d, -248, 18.8)
	C.slots(d, {"hw": 17.0, "rear": -248, "top": 25.8, "mag": [-32, -84], "trg": [-94, -36], "saf": [-172, -4], "port": [-131, 6], "port_z": 14, "bolt": -40, "aux": [-206, -35], "rear_x": -214, "cut_x": -80, "rel": [-86, -20]})
	C.rail3(d, -200, -20, 25.8)
	d.slot("aux_2", 40, -36)

## Stock and socket numbers shared by the bolt guns below; each still sets its own.
static func _s(d: Draw, o: Dictionary) -> void:
	var p := {"hw": 17.0, "rear": -240.0, "top": 26.0, "mag": [-32, -70], "trg": [-94, -34], "saf": [-170, -6], "port": [-131, 6], "port_z": 14, "bolt": -40, "aux": [-20, -40], "rear_x": -210, "cut_x": -80, "rel": [-86, -20]}
	p.merge(o, true)
	C.slots(d, p)

## Two rings of the action with the loading cut between them.
static func _action(d: Draw, r: float, x0: float, xa: float, xb: float, x1: float, segs := 28) -> void:
	d.cx(x0, xa, r, 0, 0, 1.4).cx(xb, x1, r, 0, 0, 1.4)
	d.sec([-r * 0.98, -r * 0.9, 4, r * 0.98, -r * 0.9, 4, r * 0.98, -r * 0.25, 1, r * 0.62, -r * 0.28, 1, 0, -r * 0.62, 6, -r * 0.62, -r * 0.28, 1, -r * 0.98, -r * 0.2, 1], xa - 1, xb + 1, 0)

# Scout: hollowed ridge along the top, honeycomb stock sides, sling loops, light and short.
static func rcv_hollow_ridge_scout(d: Draw) -> void:
	d.z("metal")
	_action(d, 15.5, -214, -166, -96, 6)
	_bolt(d, -192, 9.5, 7.0, 28, -30)
	d.z("alu").solid([-206, 14, 2, 86, 14, 2, 86, 24, 3, -206, 24, 3], -9, 9, 1.2, [Draw.oblong(-186, 18, 26, 5), Draw.oblong(-78, 18, 26, 5), Draw.oblong(-42, 18, 26, 5), Draw.oblong(-6, 18, 26, 5), Draw.oblong(30, 18, 26, 5), Draw.oblong(64, 18, 24, 5)]).rail(-204, 84, 23.6, 19, 5.2)
	var cells := []
	for r in 2:
		for i in 6:
			cells.append(Draw.gon(-62 + i * 15 + r * 7.5, -30 + r * 12, 6, 6, 30))
	d.z("polymer").solid([-222, -10, 3, 40, -10, 3, 44, -26, 8, 24, -38, 6, 0, -40, 3, -4, -66, 2, -60, -66, 2, -62, -42, 4, -116, -38, 6, -132, -34, 6, -190, -30, 8, -222, -34, 6], -16.5, 16.5, 4.0, [], cells, cells, 3.0)
	d.loft([[-146, -28, -108, 24, 14, 2.6], [-158, -58, -112, 18, 15, 2.4], [-172, -92, -114, 19, 15.5, 2.4], [-182, -118, -108, 24, 16, 2.8]], 3, 4).skin_checker(0.35, 0.8, 40, 3.0, 0.7)
	d.strap([-62, -46, -66, -66, -80, -74, -108, -74, -126, -64, -136, -42], 11, 3.6, 5)
	d.z("steel_dark").at(30, -36, 0).wire([Vector3(0, 0, -9), Vector3(0, -9, -9), Vector3(0, -13, 0), Vector3(0, -9, 9), Vector3(0, 0, 9)], 1.8, 4).home()
	d.at(-210, -32, 0).wire([Vector3(0, 0, -9), Vector3(0, -9, -9), Vector3(0, -13, 0), Vector3(0, -9, 9), Vector3(0, 0, 9)], 1.8, 4).home()
	d.z("metal").tube(4, 15.5, 16.5, 11.5)
	C.tail(d, -234, 17)
	_s(d, {"rear": -234, "top": 29.2, "mag": [-32, -66], "trg": [-94, -36], "saf": [-176, -14], "aux": [10, -40]})
	C.rail3(d, -150, 60, 29.2)

# Anvil: a solid block with a horn at the nose and a stepped heel, slab grip, four-lug bolt with a T handle.
static func rcv_titan_anvil(d: Draw) -> void:
	d.z("metal").solid([-240, -16, 2, 0, -16, 2, 0, 28, 3, -84, 28, 3, -84, 22, 2, -178, 22, 2, -178, 30, 3, -240, 30, 3], -25, 25, 3.0, [], [[[-172, -7, 2, -90, -7, 2, -90, 24, 1, -172, 24, 1], 18.0, "hole"]], [[[-232, -8, 3, -8, -8, 3, -8, 14, 3, -232, 14, 3], 1.6, ""]], 1.6)
	d.z("steel_bright").move("bolt_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL).cx(-206, -96, 12, 4, 10, 1.4)
	for a in 4:
		d.at(0, 4, 10, a * 90 + 45).box(-112, -98, 10, 15, -4, 4, 1).home()
	d.cz(-196, 4, 18, 58, 6, 1)
	_knob(d, -196, 4, 58, -90)
	d.at(-196, 4, 58).cy(0, 0, -20, 20, 7, 2).home().still()
	# horn
	d.z("metal").loft([[-2, 0, 0, 24, 24, 3.4], [24, 1, 0, 22, 22, 2.6], [58, 5, 6, 15, 17, 2.2], [70, 6, 6, 12.4, 13, 2.0]], 1, 4)
	d.z("hole").cx(69, 71, 10, 7, 0, 0)
	d.z("steel_dark").box(-86, -10, 27, 31, -13, 13, 1).box(-236, -182, 29, 33, -13, 13, 1)
	# waist and foot
	d.z("metal").solid([-240, -15, 1, 0, -15, 1, -10, -26, 10, -10, -40, 4, 0, -46, 2, 0, -76, 3, -68, -76, 3, -70, -48, 3, -120, -44, 4, -132, -30, 10, -210, -28, 8, -240, -38, 3], -21, 21, 3.0)
	d.solid([-76, -80, 2, 8, -80, 2, 8, -70, 2, -76, -70, 2], -26, 26, 2.4)
	d.strap([-72, -52, -74, -74, -82, -84, -124, -84, -134, -74, -138, -40], 17, 6, 3)
	d.z("rubber").solid([-134, -28, 4, -178, -28, 4, -206, -130, 5, -160, -134, 5], -17, 17, 6, [], [], [], 1)
	for i in 6:
		d.at(-150 - i * 4.2, -48 - i * 14, 0, 0, 0, -15).box(-25, 25, -3, 3, -19, 19, 2.4).home()
	d.text("TITAN", -120, -4, 23.4, -1, 14)
	d.z("steel_dark").screw2(-16, -34, 21, 5, "hex", 2).screw2(-106, -30, 21, 5, "hex", 2)
	C.tail(d, -252, 21)
	_s(d, {"hw": 21, "fu": 40, "hg": 62, "rear": -252, "top": 32, "mag": [-34, -80], "trg": [-98, -36], "saf": [-196, -20], "port_z": 25, "port": [-131, 8], "aux": [-226, -36], "rear_x": -208, "cut_x": -48})

# Sporter: one flowing walnut stock with hand checkering, slim blued action, gold deer-leaf inlay.
static func rcv_willow_hunter(d: Draw) -> void:
	d.z("metal")
	_action(d, 14.5, -212, -164, -98, 6)
	_bolt(d, -188, 9.0, 7.6, 24, -32)
	d.z("wood").loft([[-238, -18, 6, 21, 15, 2.3], [-206, -20, 2, 18, 15, 2.4], [-160, -20, 0, 14, 15.5, 2.5], [-100, -21, 0, 14.5, 17, 2.6], [-40, -22, 0, 17, 17.5, 2.6], [20, -19, 0, 15, 16.5, 2.4], [64, -16, 0, 12, 14.5, 2.3]], 3, 6)
	d.loft([[-188, -20, -128, 20, 14.5, 2.3], [-206, -46, -124, 18, 14.5, 2.2], [-226, -74, -118, 19, 14.5, 2.2], [-236, -94, -110, 21, 15, 2.4]], 4, 5).skin_checker(0.25, 0.8, 42, 2.2)
	d.z("steel_dark").at(-239, -99, 0, 0, 0, -20).solid([-19, -3, 2, 19, -3, 2, 19, 2, 1, -19, 2, 1], -13, 13, 1.4).home()
	d.strap([-66, -36, -68, -52, -82, -62, -106, -62, -122, -52, -130, -38], 9, 2.8, 5)
	d.solid([-66, -40, 3, 0, -40, 3, 0, -68, 2, -62, -68, 2], -15, 15, 1.6)
	d.z("brass")
	for s in [1.0, -1.0]:
		for q in [[-26, -20, 24], [-10, -17, -20], [-42, -22, 158]]:
			var za: float = 17.0 * s
			d.at(q[0], q[1], 0, 0, 0, q[2]).solid([-9, 0, 0, -3, 3.6, 6, 5, 2.6, 6, 9, 0, 0, 5, -2.6, 6, -3, -3.6, 6], minf(za, za + 1.4 * s), maxf(za, za + 1.4 * s), 0.3).home()
	d.z("steel_dark").rail(-150, -20, 14.4, 16, 5.0).box(-206, -176, 12, 18, -6, 6, 1).box(-150, -20, 10, 15, -6, 6, 0.6)
	d.z("metal").tube(4, 15.5, 15.5, 11)
	C.tail(d, -250, 17, -16)
	_s(d, {"rear": -250, "top": 19.6, "mag": [-31, -68], "trg": [-94, -36], "saf": [-176, -12], "rear_x": -190, "cut_x": -34, "aux": [40, -30], "stock": [-250, -16, 4]})
	d.slot("rail_top", -88, 19.6)

# Obelisk: square tapered shaft with stepped courses, gold capstone at the rear, carved bands, monolithic grip.
static func rcv_obelisk_heavy_rifle(d: Draw) -> void:
	d.z("metal").solid([-262, -26, 1, 30, -20, 1, 30, 20, 1, -262, 30, 1], -23, 23, 2.0, [], [[[-176, -10, 1, -92, -10, 1, -92, 16, 1, -176, 16, 1], 16.0, "hole"]] + [[Draw.oblong(-40, 0, 70, 3), 1.2, "brass"], [Draw.oblong(-40, 8, 70, 3), 1.2, "brass"], [Draw.oblong(-40, -8, 70, 3), 1.2, "brass"]], [[Draw.oblong(-40, 0, 70, 3), 1.2, "brass"], [Draw.oblong(-40, 8, 70, 3), 1.2, "brass"], [Draw.oblong(-40, -8, 70, 3), 1.2, "brass"], [[-250, -18, 1, -92, -14, 1, -92, 16, 1, -250, 22, 1], 1.4, ""]], 1.4)
	for x in [-258, -206, -84, 6]:
		var g: float = remap(x, -262, 30, 0, 1)
		d.solid([x, lerpf(-29, -23, g), 1, x + 14, lerpf(-29, -23, g), 1, x + 14, lerpf(33, 23, g), 1, x, lerpf(33, 23, g), 1], -26, 26, 1.6)
	# capstone
	d.z("brass").solid([-262, -20, 0.5, -262, 24, 0.5, -286, 6, 0.5, -286, -2, 0.5], -20, 20, 4.0)
	d.z("steel_bright").move("bolt_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL).cx(-204, -98, 11, 3, 9, 1.2).box(-196, -184, -2, 8, 18, 40, 1.4)
	_knob(d, -190, 3, 40, -90)
	d.z("brass").solid([-202, -10, 1, -178, -10, 1, -184, 14, 1, -196, 14, 1], 40, 54, 2.0).still()
	d.z("metal").solid([-256, -25, 0, 26, -20, 0, 26, -44, 2, 2, -50, 2, 2, -82, 2, -68, -82, 2, -70, -50, 2, -128, -46, 3, -140, -34, 3, -256, -34, 2], -21, 21, 2.0)
	d.solid([-76, -88, 1, 10, -88, 1, 10, -78, 1, -76, -78, 1], -25, 25, 1.6)
	d.solid([-136, -30, 2, -186, -30, 2, -200, -128, 2, -158, -128, 2], -17, 17, 4.0)
	d.z("steel_dark")
	for i in 5:
		d.at(-162 - i * 2.4, -52 - i * 15, 0, 0, 0, 0).solid([-24, -3, 1, 24, -3, 1, 24, 3, 1, -24, 3, 1], -18.4, 18.4, 1.2).home()
	d.z("metal").strap([-72, -54, -72, -86, -140, -86, -144, -40], 16, 5, 1)
	d.z("steel_dark").solid([-90, 24, 1, 20, 20, 1, 20, 28, 1, -90, 32, 1], -11, 11, 1.4)
	d.z("metal").tube(30, 44, 20, 12)
	d.z("steel_dark").tube(-300, -284, 17.4, 13)
	_s(d, {"hw": 21, "fu": 30, "hg": 44, "rear": -300, "top": 33, "mag": [-33, -88], "trg": [-100, -36], "saf": [-206, -24], "port": [-134, 3], "port_z": 23, "aux": [14, -46], "rear_x": -210, "cut_x": -78})
	d.slot("aux_2", -240, -34).slot("module", -190, 2, -24.5, -90)
	d.slot("optic_cut", -78, 33)

# Two-piece: front and rear halves meet at a stepped joint, clamped by orange cam levers with captive pins on chains.
static func rcv_split_frame_packer(d: Draw) -> void:
	d.z("alu").solid([-228, -14, 3, -90, -14, 1, -90, 4, 1, -98, 4, 1, -98, 20, 1, -218, 20, 4, -228, 12, 4], -17, 17, 2.2, [], [[[-164, -6, 2, -100, -6, 2, -100, 22, 1, -164, 22, 1], 12.0, "hole"]], [[[-216, -7, 3, -104, -7, 3, -104, 13, 3, -210, 13, 3], 1.4, ""]], 1.4)
	d.z("polymer").solid([-86, -14, 1, 24, -14, 3, 24, 14, 5, 14, 20, 3, -94, 20, 1, -94, 8, 1, -86, 8, 1], -17, 17, 2.2, [], [[[-78, -7, 3, 14, -7, 3, 14, 12, 3, -78, 12, 3], 1.4, ""]], [[[-78, -7, 3, 14, -7, 3, 14, 12, 3, -78, 12, 3], 1.4, ""]], 1.4)
	d.z("steel_bright").box(-96, -84, -12, 6, -14, 14, 0.5)
	_bolt(d, -194, 9.5, 7.4, 28, -30)
	for y in [-6, 12]:
		d.z("paint_orange").at(-88, y, 17, 0, 0, 0).solid([-12, -3, 2, 14, -3, 1, 14, 3, 1, -12, 4, 3], 0.6, 5, 1.0).home().z("steel_dark").cz(-98, y, -19, 19.6, 4.4, 1)
		d.z("paint_orange").at(-88, y, -17).solid([-12, -3, 2, 14, -3, 1, 14, 3, 1, -12, 4, 3], -5, -0.6, 1.0).home()
	d.z("alu").rail(-216, -100, 20, 19, 5.2).rail(-92, 16, 20, 19, 5.2)
	d.z("polymer").solid([-84, -13, 0, 24, -13, 0, 24, -28, 8, 4, -40, 4, 0, -70, 2, -60, -70, 2, -62, -42, 4, -78, -40, 3, -84, -30, 2], -16, 16, 2.6)
	d.z("alu").solid([-228, -13, 0, -92, -13, 0, -92, -30, 2, -98, -40, 3, -126, -40, 4, -140, -32, 5, -214, -28, 5, -228, -22, 2], -16, 16, 2.6)
	d.z("alu").loft([[-148, -30, -102, 22, 14, 3.4], [-156, -62, -106, 18, 15, 3.0], [-166, -96, -106, 19, 15.5, 3.0], [-172, -120, -102, 22, 16, 3.4]], 3, 3)
	for i in 5:
		d.z("rubber").at(-157 - i * 3.0, -56 - i * 12, 0, 0, 0, -14).box(-20, 20, -3, 3, -16.8, 16.8, 2.6).home()
	d.z("alu").strap([-98, -38, -99, -62, -110, -70, -132, -66, -142, -40], 10, 3.4, 4).strap([-64, -44, -66, -66, -96, -70, -102, -68], 10, 3.4, 3)
	# pin on a chain
	d.z("steel_bright").wire([Vector3(-104, -22, 17), Vector3(-96, -34, 20), Vector3(-82, -34, 20), Vector3(-74, -22, 17)], 1.3, 6)
	d.z("paint_orange").cz(-104, -20, 15, 21, 4, 1).cz(-74, -20, 15, 21, 4, 1)
	d.text("FRONT", -36, 0, 15.6, -1, 6.0).text("REAR", -160, 0, 15.6, -1, 6.0)
	C.collar(d, 24, 35, 17)
	C.tail(d, -240, 17.5)
	_s(d, {"fu": 24, "hg": 35, "rear": -240, "top": 25.6, "mag": [-30, -70], "trg": [-84, -34], "saf": [-184, -20], "port_z": 17, "aux": [12, -34], "rear_x": -202, "cut_x": -76})
	C.rail3(d, -176, 0, 25.6)

# Target rifle: laminated blue and orange stock, palm shelf grip with a thumb rest, cheek riser on wheels, ledger ticks.
static func rcv_ledger_target(d: Draw) -> void:
	d.z("nickel")
	_action(d, 16, -224, -168, -94, 6)
	_bolt(d, -198, 10, 8.4, 30, -28)
	d.z("steel_dark").rail(-220, 4, 17.6, 20, 5.4).box(-94, 4, 12, 18, -8, 8, 0.6).box(-222, -170, 12, 18, -8, 8, 0.6)
	var stock := [-236, -12, 3, 60, -12, 3, 60, -40, 3, 10, -44, 3, 4, -72, 2, -62, -72, 2, -64, -46, 4, -118, -42, 6, -130, -34, 8, -236, -30, 4]
	var zs := [-18.0, -9.0, -6.0, 6.0, 9.0, 18.0]
	for k in 5:
		d.z(["paint_blue", "wood", "paint_blue", "wood", "paint_blue"][k])
		d.solid(stock, zs[k], zs[k + 1], 0.0)
	for k in 5:
		d.z(["paint_blue", "wood", "paint_blue", "wood", "paint_blue"][k])
		d.solid([-140, -30, 4, -178, -30, 4, -188, -60, 8, -196, -104, 6, -196, -118, 4, -138, -118, 5, -134, -106, 6, -156, -100, 8, -154, -60, 8], zs[k] * 0.86, zs[k + 1] * 0.86, 0.0)
	d.z("wood").loft([[-146, -110, 0, 5, 24, 3.0], [-190, -108, 0, 5, 24, 3.0]], 2, 2)
	d.z("mark_white")
	for i in 23:
		d.box(-54 + i * 5, -53.4 + i * 5, -40, -40 + (9.0 if i % 5 == 0 else 5.0), -18.5, -17.9, 0).box(-54 + i * 5, -53.4 + i * 5, -40, -40 + (9.0 if i % 5 == 0 else 5.0), 17.9, 18.5, 0)
	d.z("alu").strap([-66, -48, -68, -70, -80, -80, -112, -80, -126, -68, -134, -40], 10, 3.4, 5)
	# cheek riser posts and wheels
	d.z("alu").solid([-244, 18, 2, -226, 18, 2, -226, 26, 3, -244, 26, 3], -12, 12, 1.4).cy(-236, 0, -14, 20, 4, 0.6)
	d.z("paint_orange").knurl("y", -236, 0, -4, 4, 9, 18, 0.8, 1.2)
	d.z("metal").tube(4, 15.5, 17.4, 11.5)
	C.tail(d, -250, 17.5)
	_s(d, {"hw": 18, "rear": -250, "top": 23.2, "mag": [-29, -72], "trg": [-96, -36], "saf": [-182, -22], "port_z": 15, "aux": [40, -40], "rear_x": -196})
	C.rail3(d, -182, -20, 23.2)
	d.slot("cheek", -236, 26)

# Frontier shorty: stubby action, rawhide-laced wrist, brass tacks in a star, big ring lever-bent bolt.
static func rcv_frontier_short_bolt(d: Draw) -> void:
	d.z("metal")
	_action(d, 15, -186, -140, -82, 6)
	d.z("steel_bright").move("bolt_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL).cx(-180, -84, 9, 0, 0, 1)
	d.wire([Vector3(-164, 0, 8), Vector3(-164, -2, 24), Vector3(-166, -12, 34)], 3.6, 5)
	_knob(d, -166, -12, 34, -20)
	d.at(-167, -22, 36, 0, 0, 0)
	var ring := []
	for i in 13:
		var a := TAU * i / 12.0
		ring.append(Vector3(cos(a) * 8.5, sin(a) * 8.5, 0))
	d.wire(ring, 2.6, 2, 7).home().still()
	d.z("wood").loft([[-200, -18, 6, 18, 14, 2.2], [-170, -19, 2, 14, 14.5, 2.3], [-90, -20, 0, 14, 17, 2.4], [-30, -21, 0, 17, 17.5, 2.4], [26, -18, 0, 14, 15.5, 2.3]], 3, 4)
	d.loft([[-160, -22, -138, 20, 14, 2.2], [-182, -46, -130, 17, 14.5, 2.2], [-202, -72, -126, 17, 14.5, 2.2], [-214, -92, -118, 20, 15, 2.3]], 3, 4)
	d.z("leather").loft([[-172, -36, -132, 18.6, 15.8, 2.2], [-198, -68, -127, 18.4, 15.8, 2.2]], 1, 3)
	d.z("fabric")
	for i in 6:
		d.at(-173 - i * 4.6, -39 - i * 5.8, 0, 0, 0, -128).box(-1.2, 1.2, -7, 7, 15.2, 16.6, 0.4).box(-1.2, 1.2, -7, 7, -16.6, -15.2, 0.4).home()
	d.z("brass")
	for i in 5:
		var a := TAU * i / 5.0 + PI / 2
		d.screw2(-22 + cos(a) * 9, -21 + sin(a) * 9, 17.2, 2.2, "plain", 1.2, "brass")
	d.screw2(-22, -21, 17.4, 2.2, "plain", 1.2, "brass")
	for i in 6:
		d.screw2(-74 + i * 5, -12, 16.0, 1.4, "plain", 1.0, "brass")
	d.z("metal").solid([-58, -36, 3, -2, -36, 3, -2, -64, 2, -56, -64, 2], -15, 15, 1.6)
	d.z("brass").strap([-60, -40, -62, -56, -74, -64, -96, -64, -112, -54, -122, -38], 10, 3.0, 5)
	d.z("steel_dark").solid([20, -32, 2, 34, -30, 4, 34, -8, 4, 20, -6, 2], -16.4, 16.4, 3)
	d.tube(4, 15.5, 15.6, 11)
	C.tail(d, -212, 16.5, -14)
	_s(d, {"hw": 16, "rear": -212, "top": 15, "mag": [-28, -64], "trg": [-86, -34], "saf": [-150, -12], "port": [-111, 6], "port_z": 14, "aux": [-6, -38], "rear_x": -164, "cut_x": -40, "rel": [-76, -20], "stock": [-212, -14, 4], "bolt": -20})
	d.slot("bayonet", 24, -32)

# Hush bolt: fat rubber-skinned action, soft round bolt knob, felt-lined port, wave pattern that fades to nothing.
static func rcv_hush_bolt(d: Draw) -> void:
	d.z("rubber").turn([-220, 0, -220, 16, -212, 21, -170, 22.4, -168, 22.4, -168, 19, -96, 19, -96, 22.4, -6, 22.4, 8, 18, 12, 16, 12, 0], 0, 0, 36)
	d.z("fabric").solid([-164, -3, 6, -100, -3, 6, -100, 13, 6, -164, 13, 6], 10, 21, 1.2, [[-158, 0.6, 4, -106, 0.6, 4, -106, 9.4, 4, -158, 9.4, 4]])
	d.z("steel_dark").cx(-162, -102, 6, 5, 12, 0.6)
	d.move("bolt_handle", "slide", Vector3(-1, 0, 0), 62, Vector3.ZERO, PULL).z("steel_dark").wire([Vector3(-196, 0, 18), Vector3(-196, -3, 28), Vector3(-200, -14, 40), Vector3(-204, -26, 46)], 3.8, 5, 12)
	_knob(d, -204, -26, 46, -36)
	d.z("rubber").ball(-206, -32, 48, 10).still()
	d.z("glow_green").turn([-222, 0, -222, 7, -220, 7], 0, 0, 20)
	for s in [1.0, -1.0]:
		for k in 5:
			var pts := []
			for i in 13:
				var x := -84.0 + k * 15 + 0.0
				var t := -0.7 + i * 0.117
				pts.append(Vector3(x + cos(t) * 5.0, sin(t) * (16.0 - k * 2.6), s * sqrt(maxf(22.8 * 22.8 - pow(sin(t) * (16.0 - k * 2.6), 2), 1.0))))
			d.z("glow_green").wire(pts, 0.9 - k * 0.12, 1, 5)
	d.z("polymer").solid([-218, -12, 2, 40, -12, 2, 44, -26, 9, 24, -40, 8, 2, -44, 3, -2, -68, 3, -60, -68, 3, -62, -44, 6, -118, -40, 6, -134, -32, 8, -218, -28, 8], -18, 18, 6.0)
	d.loft([[-148, -26, -106, 23, 15, 2.8], [-158, -58, -110, 19, 16, 2.6], [-170, -92, -110, 20, 16.5, 2.6], [-178, -118, -104, 24, 17, 3.0]], 4, 5)
	d.z("rubber").loft([[-160, -62, -110, 20, 17.2, 2.8], [-172, -98, -109, 21, 17.6, 2.8]], 3, 3)
	d.z("polymer").strap([-63, -48, -66, -66, -80, -76, -110, -76, -126, -64, -136, -40], 14, 4.6, 5)
	d.z("alu").box(-206, -172, 20, 25, -8, 8, 1.6).box(-90, -10, 20, 25, -8, 8, 1.6)
	d.text("HUSH", 8, -29, 18, -1, 6.0)
	C.tail(d, -232, 17)
	_s(d, {"hw": 18, "rear": -232, "top": 25, "mag": [-31, -68], "trg": [-94, -36], "saf": [-176, -21], "port": [-132, 5], "port_z": 21, "aux": [20, -40], "rear_x": -190, "cut_x": -50})

# Heirloom: silver side plates with scrollwork, octagon action, cocking ring at the tail, straight walnut wrist, barrel band.
static func rcv_heirloom_bolt(d: Draw) -> void:
	d.z("metal").sec(Draw.gon(0, 0, 17, 8, 22.5), -212, -164, 1.0).sec(Draw.gon(0, 0, 17, 8, 22.5), -92, 8, 1.0)
	d.sec([-15.6, -6, 0, -6.5, -15.6, 0, 6.5, -15.6, 0, 15.6, -6, 0, 11, -5, 0, 0, -10, 6, -11, -5, 0], -165, -91, 0)
	_bolt(d, -190, 9.4, 7.0, 24, -34, "nickel")
	d.z("brass").move("cocking_piece", "slide", Vector3(-1, 0, 0), 14, Vector3.ZERO, PULL).cx(-234, -214, 6, 0, 0, 1)
	var ring := []
	for i in 15:
		var a := TAU * i / 14.0
		ring.append(Vector3(-243 + cos(a) * 9, 2 + sin(a) * 9, 0))
	d.wire(ring, 2.2, 2, 7).still()
	d.z("wood").loft([[-236, -20, 8, 18, 13.5, 2.1], [-196, -23, 4, 14, 14, 2.2], [-150, -24, 0, 13, 15, 2.3], [-60, -24, 0, 17, 18, 2.4], [10, -21, 0, 16, 17.5, 2.3], [90, -17, 0, 13, 15, 2.2]], 3, 5)
	d.loft([[-176, -26, -152, 15, 13, 2.1], [-206, -44, -150, 14, 13.5, 2.1], [-232, -62, -144, 17, 14.5, 2.1], [-242, -70, -140, 13, 12, 2.1]], 4, 5).skin_checker(0.25, 0.8, 34, 2.0)
	d.z("nickel").side2([-156, -32, 6, -60, -36, 8, -44, -24, 6, -60, -13, 6, -156, -14, 6], 14, 18.8, 1.0)
	d.z("brass")
	for s in [1.0, -1.0]:
		for q in [[-134, -23, 1.0], [-110, -24, -1.0], [-84, -24.5, 1.0]]:
			var pts := []
			for k in 20:
				pts.append(Vector3(q[0] + cos(k * 0.6) * (0.8 + k * 0.42), q[1] + q[2] * sin(k * 0.6) * (0.8 + k * 0.36), 18.9 * s))
			d.wire(pts, 0.6, 2, 5)
	d.solid([-66, -40, 3, 0, -40, 3, 0, -66, 2, -62, -66, 2], -15, 15, 1.4)
	d.strap([-68, -42, -70, -56, -84, -66, -106, -66, -124, -52, -146, -44, -168, -46, -178, -54], 9, 2.8, 6)
	d.loft([[62, -14, 0, 18, 17, 2.6], [70, -14, 0, 18, 17, 2.6]], 1.5, 1)
	d.z("nickel").loft([[86, -17, 0, 14, 16, 2.2], [98, -16, 0, 8, 10, 2.2]], 4, 2)
	d.z("nickel").tube(6, 15.5, 15.6, 11)
	C.tail(d, -248, 16, -18)
	_s(d, {"hw": 17, "rear": -248, "top": 15.8, "mag": [-31, -66], "trg": [-96, -38], "saf": [-172, -20], "aux": [40, -34], "rear_x": -190, "cut_x": -50, "stock": [-248, -18, 6]})
	d.slot("bayonet", 80, -30)

# Swap-barrel gun: split collar at the nose with a big lever, two colour-coded index marks, spare lug carried in the stock.
static func rcv_twin_barrel_bolt(d: Draw) -> void:
	d.z("alu").sec([-13, -14, 2, 13, -14, 2, 17, -4, 3, 17, 12, 3, 10, 18, 2, -10, 18, 2, -17, 12, 3, -17, -4, 3], -220, -166, 1.4).sec([-13, -14, 2, 13, -14, 2, 17, -4, 3, 17, 12, 3, 10, 18, 2, -10, 18, 2, -17, 12, 3, -17, -4, 3], -96, -34, 1.4)
	d.sec([-13, -14, 2, 13, -14, 2, 17, -5, 3, 8, -8, 2, -8, -8, 2, -17, -5, 3], -167, -95, 0)
	_bolt(d, -194, 10, 7.8, 28, -32)
	# clamp collar
	d.z("steel_dark").solid([-34, -18, 3, 12, -18, 3, 12, 20, 3, -34, 20, 3], -21, 21, 3.0)
	d.z("hole").side2([-32, -0.8, 0, 10, -0.8, 0, 10, 0.8, 0, -32, 0.8, 0], 20.6, 21.2, 0)
	d.z("steel_bright").cz(-24, -9, -22, 24, 4, 1).cz(2, -9, -22, 24, 4, 1)
	d.z("paint_orange").move("barrel_lever", "rotate", Vector3(0, 0, 1), 0.01, Vector3(-11, 10, 0), PULL).solid([-18, 4, 5, -4, 4, 5, -4, 17, 5, -52, 13, 3, -52, 7, 2, -18, 8, 2], 21, 27, 1.6).still()
	d.z("paint_blue").side2(Draw.gon(-28, 14, 2.6, 8), 20.4, 21.6, 0.2).z("paint_red").side2(Draw.gon(6, 14, 2.6, 8), 20.4, 21.6, 0.2)
	d.z("alu").rail(-216, -36, 18, 20, 5.4)
	d.z("polymer").solid([-230, -12, 2, 60, -12, 2, 60, -34, 9, 20, -42, 5, 0, -44, 3, -3, -70, 2, -60, -70, 2, -62, -44, 5, -118, -40, 6, -132, -32, 8, -230, -30, 6], -18, 18, 3.6, [], [], [[[-52, -36, 3, 40, -32, 3, 40, -18, 3, -52, -18, 3], 5.0, "steel_dark"]], 5.0)
	# spare bolt head and wrench in the stock pocket
	d.z("steel_bright").cx(-46, -14, 5.6, -27, -15.5, 1).cx(-14, -6, 4.0, -27, -15.5, 0.6).z("brass").cx(4, 32, 2.6, -25, -15.5, 0.6).z("steel_bright").solid(Draw.gon(8, -25, 5, 6), -17, -14, 0.5)
	d.z("polymer").loft([[-146, -28, -102, 23, 15, 3.2], [-154, -60, -105, 18.5, 15.5, 2.8], [-164, -94, -105, 19, 16, 2.8], [-172, -120, -101, 23, 16.5, 3.2]], 3, 4).skin_checker(0.3, 0.85, 45, 3.4, 0.8)
	d.strap([-63, -48, -66, -68, -80, -78, -110, -78, -126, -66, -135, -40], 12, 4, 5)
	d.text("I", -28, 4, 21, -1, 6).text("F", 6, 4, 21, -1, 6)
	d.z("metal").tube(10, 20, 18, 12)
	C.tail(d, -242, 18)
	_s(d, {"hw": 18, "fu": 12, "hg": 20, "rear": -242, "top": 23.6, "mag": [-31, -70], "trg": [-94, -36], "saf": [-178, -22], "port_z": 17, "aux": [40, -36], "rear_x": -200, "cut_x": -100})
	C.rail3(d, -188, -54, 23.6)
