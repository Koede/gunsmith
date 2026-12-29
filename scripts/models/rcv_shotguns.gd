extends RefCounted
## Shotgun receivers. Origin is the front face of the receiver on the bore line. A tube magazine is the feed part and lies
## under the barrel from (0, -27) forward; the pump that rides on it belongs to the receiver and moves with the action.

const C := preload("res://scripts/models/rcv_common.gd")
const PUMP := [[0.0, 0.0], [0.2, 0.0], [0.42, 1.0], [0.52, 1.0], [0.8, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, o: Dictionary) -> void:
	C.slots(d, o)
	var f: Array = o.get("feed", [0.0, -27.0])
	d.unit("feed", f[0], f[1], 0, f[2] if f.size() > 2 else 0.0)
	if d.b.anchors.has("slot_pump"):
		d.b.anchors["slot_handguard"] = d.b.anchors["slot_pump"]

## The receiver's own pump furniture, up to still(): a pump part in the handguard slot replaces it. Parts start at the rear
## face of the pump, round the tube magazine.
static func _own_pump(d: Draw, x: float, y := -28.0) -> void:
	d.still().slot("pump", x, y)
	d.move("own_handguard", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)

## Two action bars from the pump back into the receiver.
static func _bars(d: Draw, x0: float, x1: float, y := -16.0, zz := 13.5) -> void:
	d.z("steel_bright").box2(x0, x1, y - 3.5, y + 3.5, zz, zz + 1.8, 0.4)

# The farm classic: rounded steel receiver, fat grooved wood pump, crossbolt behind the guard.
static func rcv_barrow_pump(d: Draw) -> void:
	var port := [-104, 1, 3, -36, 1, 3, -36, 17, 3, -104, 17, 3]
	d.z("metal").solid([2, -43, 3, 2, 14, 7, -12, 21, 12, -150, 22, 30, -182, 14, 14, -196, 4, 6, -196, -26, 6, -160, -43, 6], -19, 19, 5.0, [],
		[[port, 8.0, "hole"], [[-186, -24, 3, -120, -34, 3, -120, -8, 3, -186, -2, 3], 0.5, ""]], [[[-186, -24, 3, -20, -34, 3, -20, 8, 3, -150, 10, 3, -186, -2, 3], 0.5, ""]])
	d.text("BARROW", -86, -10, 18.5, -1, 8.0).text("FIELD PUMP", -86, -18, 18.5, -1, 4.0)
	C.breech(d, -103, -37, 19, 9, 9)
	d.z("steel_dark").plan([-92, -11, 4, -24, -11, 4, -24, 11, 4, -92, 11, 4], -43.4, -42.8, 0)
	d.z("metal").move("lifter", "rotate", Vector3(0, 0, 1), 12, Vector3(-92, -42, 0), PUMP).plan([-88, -8, 3, -30, -8, 3, -30, 8, 3, -88, 8, 3], -43.8, -42, 0.3).still()
	# guard plate and guard
	d.z("metal").body([-98, -42, 1, -98, -48, 3, -176, -48, 3, -176, -40, 1], 15, 1.0)
	d.strap([-100, -46, -102, -62, -112, -74, -130, -77, -148, -72, -158, -58, -160, -46], 12, 4.0, 5)
	d.z("steel_bright").cz(-106, -45, -10.5, 10.5, 3.2, 0.6)
	# wrist: a pistol-grip wood piece the stock carries on from
	d.z("wood").loft([[-164, -30, -100, 17, 14, 3.0], [-176, -58, -108, 16, 15, 2.6], [-190, -88, -112, 17, 16, 2.6], [-198, -112, -112, 19, 15, 2.6]], 4, 4)
	d.checker([-160, -50, 0, -182, -50, 0, -200, -92, 0, -180, -96, 0], 15.0, 1, 2.8).checker([-160, -50, 0, -182, -50, 0, -200, -92, 0, -180, -96, 0], 15.0, -1, 2.8)
	d.z("wood").loft([[-184, -6, 180, 21, 17, 3.0], [-206, -2, 180, 21, 19, 2.4]], 1, 3)
	d.z("steel_dark").screw(-190, -101, 15, 1, 3, "slot").screw(-190, -101, 15, -1, 3, "slot")
	d.z("metal").tube(0, 14, 17, 11.5).tube(0, 10, 15.5, 12.4, -27)
	# pump
	d.move("pump", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)
	_bars(d, 4, 104)
	_own_pump(d, 94, -27)
	d.z("wood").loft([[96, -27, 0, 20, 20, 2.6], [120, -28, 0, 22, 23, 2.4], [205, -28, 0, 22, 23, 2.4], [232, -27, 0, 19, 20, 2.4]], 4, 3)
	d.z("wood")
	for i in 11:
		d.at(112 + i * 10.4, -28).turn([-2.6, 21.6, 0, 24.0, 2.6, 21.6], 0, 0, 28, 10).home()
	d.z("steel_dark").tube(92, 97, 17, 12.6, -27).tube(231, 236, 17, 12.6, -27)
	d.still()
	_slots(d, {"hw": 18.5, "rear": -206, "top": 22, "fu": 0, "trg": [-122, -40], "saf": [-150, -30], "port": [-70, 9], "port_z": 19, "rear_x": -140, "cut_x": -80, "aux": [-10, -43], "bolt": -34, "stock": [-206, -2, 3]})

# Self-loader: humped back, gas forend shell with long vents, big bolt handle, black synthetic grip.
static func rcv_hammerfall_auto(d: Draw) -> void:
	d.z("alu").solid([4, -44, 4, 4, 18, 5, -8, 23, 6, -120, 24, 10, -160, 30, 14, -192, 18, 10, -204, 4, 6, -204, -22, 8, -170, -44, 8], -19.5, 19.5, 4.0, [],
		[[[-108, 0, 3, -30, 0, 3, -30, 17, 3, -108, 17, 3], 8.0, "hole"], [[-100, -34, 4, -20, -34, 4, -14, -14, 4, -100, -14, 4], 1.4, ""]] + Draw.grooves(-184, -130, 4, 2, 14, 6, 8, 2), [[[-130, -30, 6, -14, -30, 6, -14, 10, 6, -116, 10, 6], 1.2, ""]] + Draw.grooves(-184, -140, 3, 2, 14, 6, 8, 2), 1.4)
	C.breech(d, -107, -31, 19.5, 8.5, 9.5)
	d.z("steel_bright").move("bolt_handle", "slide", Vector3(-1, 0, 0), 60, Vector3.ZERO, PUMP).box(-52, -40, 5, 11, 15, 30, 1).cz(-46, 8, 28, 40, 5.4, 1.4).still()
	d.text("HAMMERFALL", -66, -12, 18.4, -1, 6.4)
	d.z("polymer").body([-96, -42, 1, -102, -50, 3, -172, -50, 3, -176, -40, 2], 17, 1.4)
	d.strap([-98, -48, -100, -64, -108, -78, -126, -83, -150, -80, -160, -70, -164, -50], 14, 4.6, 4)
	d.loft([[-168, -30, -104, 19, 14, 3.4], [-178, -62, -106, 17, 15, 3.0], [-188, -94, -106, 18, 15, 3.0], [-196, -122, -104, 21, 15.5, 3.4]], 3, 4).skin_checker(0.2, 0.75, 45, 2.8)
	d.loft([[-190, -4, 180, 23, 19, 3.4], [-212, 0, 180, 21, 19, 2.6]], 1, 2)
	# gas forend
	d.z("polymer").shell([-19, -44, 9, 19, -44, 9, 23, -26, 8, 20, 6, 5, 13, 11, 4, -13, 11, 4, -20, 6, 5, -23, -26, 8], 4, 214, 2.4, [d.win(60, 15, 44, 7), d.win(112, 15, 44, 7), d.win(164, 15, 44, 7), d.win(60, 165, 44, 7), d.win(112, 165, 44, 7), d.win(164, 165, 44, 7)], 0, 0)
	d.z("rubber")
	for i in 9:
		d.box2(66 + i * 12, 72 + i * 12, -38, -20, 21.2, 23.6, 0.8)
	d.z("steel_dark").tube(210, 220, 21, 12.6, -17).knurl("x", -27, 0, 214, 226, 15.5, 20, 1.0, 1.4)
	d.z("steel_dark").screw2(-150, -20, 19.5, 3, "hex").screw2(-24, -38, 19.0, 2.4, "hex")
	_slots(d, {"hw": 19, "rear": -212, "top": 25, "fu": 2, "trg": [-122, -40], "saf": [-168, -26], "port": [-70, 9], "port_z": 19.5, "rear_x": -154, "cut_x": -72, "aux": [-10, -44], "bolt": -34, "stock": [-212, 0, 3]})
	d.slot("sight_rear", -112, 25)

# Side-by-side: two bores across the gun, scalloped action bars, engraved scroll, splinter wood fore-end, straight wrist.
static func rcv_twin_gorge(d: Draw) -> void:
	d.z("nickel").solid([2, -30, 5, 2, 13, 4, -40, 13, 6, -62, 6, 8, -96, 0, 6, -130, -14, 6, -130, -30, 4, -90, -34, 10, -40, -34, 8], -29, 29, 7.0, [], [[[-70, -26, 8, -8, -24, 6, -8, 4, 6, -44, 4, 10, -70, -8, 6], 0.7, ""]], [[[-70, -26, 8, -8, -24, 6, -8, 4, 6, -44, 4, 10, -70, -8, 6], 0.7, ""]])
	d.z("brass")
	for s in [1.0, -1.0]:
		for c in [[-22, -10, 0.45], [-46, -14, -0.4]]:
			var scroll := []
			for k in 18:
				scroll.append(Vector3(c[0] + cos(k * 0.7) * (1.0 + k * absf(c[2])), c[1] + sin(k * 0.7 * signf(c[2])) * (1.0 + k * absf(c[2])), 28.6 * s))
			d.wire(scroll, 0.6, 2, 5)
	d.z("metal").tube(0, 26, 15.2, 10.8, 0, 15.5).tube(0, 26, 15.2, 10.8, 0, -15.5).box(0, 26, 6, 13, -5, 5, 1)
	d.z("steel_dark").move("top_lever", "rotate", Vector3(0, 1, 0), 26, Vector3(-44, 12, 0), PUMP)
	d.plan([-52, -6, 4, -36, -6, 5, -36, 6, 5, -52, 6, 4, -88, 4, 4, -88, -4, 4], 11, 15, 1.0).still()
	d.cz(-2, -26, -30, 30, 5.0, 1.0)
	# twin triggers' guard and wrist
	d.z("nickel").strap([-60, -32, -62, -48, -72, -60, -92, -63, -114, -58, -124, -44, -150, -40, -176, -46], 12, 3.4, 4)
	d.z("wood").loft([[-112, -14, 186, 17, 20, 2.6], [-150, -20, 190, 16, 14.5, 2.2], [-186, -26, 188, 17, 15, 2.2], [-206, -28, 184, 20, 18, 2.3]], 2, 5).skin_checker(0.3, 0.75, 50, 2.4)
	d.loft([[8, -22, 0, 11, 27, 3.0], [60, -21, 0, 11, 25, 2.8], [150, -19, 0, 9, 21, 2.6], [196, -16, 0, 5, 15, 2.4]], 3, 4)
	d.z("brass").solid([194, -20, 2, 202, -18, 2, 202, -12, 2, 194, -12, 2], -8, 8, 1.0).cy(100, 0, -31.4, -30.0, 5, 0.4)
	_slots(d, {"hw": 14, "rear": -206, "top": 13.5, "fu": 0, "trg": [-88, -27], "saf": [-112, -8], "port": [-26, 4], "port_z": 29, "rear_x": -26, "cut_x": -14, "aux": [-150, -40], "bolt": -4, "feed": [-12, 0], "stock": [-206, -28, 5]})
	d.slot("fu_1", 0, 0, 15.5)
	d.slot("fu_2", 0, 0, -15.5)
	d.slot("bolt", -6, 0, 0, 0, 0, 0, Vector3(0.3, 0.7, 0.7))
	d.unit("feed", -14, 0, 0, 0, Vector3.ONE * 0.6)
	d.slot("spring", -60, -14, 0, 0, 0, 0, Vector3.ONE * 0.5)

# Drum gun: bullnosed box with a drum cradle ahead of the guard, top gas vents, ribbed foregrip block, warning stripes.
static func rcv_scatterbox_drum(d: Draw) -> void:
	d.z("metal").solid([10, -36, 4, 10, 16, 8, -14, 26, 6, -196, 26, 6, -210, 14, 6, -210, -30, 4, -120, -30, 3, -116, -44, 4, -112, -80, 4, -40, -80, 4, -36, -44, 6], -24, 24, 3.0, [],
		[[[-108, -4, 3, -34, -4, 3, -34, 16, 3, -108, 16, 3], 10.0, "hole"], [[-106, -72, 3, -46, -72, 3, -46, -48, 3, -106, -48, 3], 1.6, ""]] + Draw.grooves(-198, -128, 5, -20, 14, 7, 6, 3), [[[-106, -72, 3, -46, -72, 3, -46, -48, 3, -106, -48, 3], 1.6, ""]] + Draw.grooves(-198, -40, 11, -20, 14, 7, 6, 3), 2.0, "steel_dark")
	C.breech(d, -107, -35, 24, 6, 11)
	d.z("paint_yellow")
	for i in 5:
		d.box2(-102 + i * 12, -96 + i * 12, -78, -74, 23.6, 24.3, 0.1)
	d.z("metal").solid([-122, -78, 3, -30, -78, 3, -26, -88, 3, -126, -88, 3], -29, 29, 2.4)
	d.z("steel_bright").move("charge", "slide", Vector3(-1, 0, 0), 66, Vector3.ZERO, PUMP).box(-50, -36, 10, 16, -34, -22, 1).cz(-43, 13, -46, -32, 5.4, 1.2).still()
	d.z("polymer").body([-124, -28, 1, -130, -46, 4, -178, -46, 4, -190, -28, 4], 24, 2.0)
	d.strap([-116, -44, -122, -62, -132, -70, -154, -70, -164, -60, -166, -44], 13, 4.6, 4)
	d.loft([[-176, -40, -104, 19, 14.5, 3.2], [-186, -72, -106, 17, 16, 2.8], [-196, -104, -106, 18, 15.5, 2.8], [-202, -126, -104, 21, 16, 3.2]], 3, 4)
	for i in 5:
		d.box2(-206 - i * 2.2 + 12, -176 - i * 2.2 + 6, -60 - i * 11, -56.5 - i * 11, 14.0, 17.6, 1.0)
	d.z("polymer").solid([10, -34, 4, 136, -34, 8, 146, -20, 5, 146, -12, 3, 10, -12, 3], -23, 23, 5.0, [], Draw.grooves(26, 132, 7, -30, -16, 7, 0, 3), Draw.grooves(26, 132, 7, -30, -16, 7, 0, 3), 2.4)
	d.z("steel_dark").shell(d.circ(0, 0, 19, 28), 10, 132, 1.8, [d.win(34, 90, 20, 9), d.win(64, 90, 20, 9), d.win(94, 90, 20, 9), d.win(34, 35, 20, 7), d.win(64, 35, 20, 7), d.win(94, 35, 20, 7), d.win(34, 145, 20, 7), d.win(64, 145, 20, 7), d.win(94, 145, 20, 7)])
	d.text("SCATTER", -76, -62, 22.4, -1, 5.6).text("12 DRUM", -76, -62, 22.4, 1, 5.6)
	C.tail(d, -222, 19)
	_slots(d, {"hw": 12, "rear": -222, "top": 26, "fu": 8, "trg": [-138, -36], "saf": [-180, -22], "port": [-71, 6], "port_z": 24, "rear_x": -186, "cut_x": -84, "aux": [100, -34], "bolt": -34, "mag": [-76, -88], "feed": [-76, -88]})

# Factory shorty: chopped receiver with a bird's-head pistol grip, strap loop over the pump, heat-blued shroud.
static func rcv_close_quarters_blaster(d: Draw) -> void:
	d.z("metal").solid([2, -42, 3, 2, 12, 6, -10, 20, 8, -108, 20, 8, -138, 8, 10, -146, -10, 6, -140, -42, 6], -18, 18, 4.0, [],
		[[[-86, 0, 3, -24, 0, 3, -24, 15, 3, -86, 15, 3], 7.0, "hole"]], [], 1.0)
	C.breech(d, -85, -25, 18, 8, 8.5)
	d.z("rubber").loft([[-124, -16, -140, 22, 15, 2.6], [-146, -42, -122, 18, 15, 2.4], [-160, -72, -112, 17, 15.5, 2.4], [-176, -98, -132, 18, 15.5, 2.4], [-190, -106, -160, 14, 13, 2.4]], 6, 5).skin_checker(0.3, 0.8, 45, 3.0, 0.7)
	d.z("steel_dark").strap([-68, -42, -70, -58, -80, -70, -98, -73, -116, -66, -124, -52, -126, -42], 11, 3.8, 4)
	d.box(-134, -70, -44.5, -41, -7, 7, 1)
	d.wire([Vector3(-140, 2, 0), Vector3(-154, 2, 0), Vector3(-158, -8, 0), Vector3(-148, -14, 0), Vector3(-142, -10, 0)], 1.8, 5)
	for i in 5:
		d.z("brass").at(-22 - i * 21, -10, -18.4).turn_y([-14, 0, -14, 9.4, -12, 10, -10, 9.4, -8, 9.4, 8, 9.4, 12, 9.4], 0, 0, 16).home()
		d.z("paint_red").at(-22 - i * 21, -10, -18.4).cy(0, 0, -8, 20, 9.2, 1.6).home()
	d.z("steel_dark").box(-118, -10, -16, -8, -29, -17.5, 1.0)
	d.z("metal").tube(0, 10, 16, 11.5).tube(0, 10, 15, 12.4, -27)
	d.move("pump", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)
	_bars(d, 4, 78)
	_own_pump(d, 66, -27)
	d.z("polymer").body([70, -14, 3, 76, -50, 5, 164, -50, 5, 170, -36, 4, 170, -14, 3], 42, 6.0, Draw.grooves(80, 164, 8, -46, -16, 5, 0, 2), 2.0)
	d.z("fabric").strap([78, -48, 84, -76, 120, -84, 156, -76, 162, -48], 26, 2.4, 5).z("steel_dark").box(74, 84, -52, -46, -15, 15, 1).box(156, 166, -52, -46, -15, 15, 1)
	d.still()
	d.text("CQB", -112, 8, 17.8, -1, 5.0)
	_slots(d, {"hw": 18, "rear": -146, "top": 20.5, "fu": 0, "trg": [-88, -39], "saf": [-114, -24], "port": [-55, 8], "port_z": 18, "rear_x": -112, "cut_x": -58, "aux": [-142, -38], "bolt": -26, "stock": [-146, 0, 0]})

# Breacher: squared tool-steel receiver, toothed standoff plate, rail on top, side shell card, pry-bar style pump.
static func rcv_breacher_pump(d: Draw) -> void:
	d.z("metal").solid([4, -46, 2, 4, 16, 2, -4, 22, 2, -176, 22, 2, -190, 10, 3, -190, -30, 3, -160, -46, 3], -20, 20, 1.8, [],
		[[[-110, -2, 2, -36, -2, 2, -36, 16, 2, -110, 16, 2], 8.0, "hole"], [[-180, -26, 2, -122, -40, 2, -122, 14, 2, -172, 14, 2], 1.4, ""]], [[[-180, -26, 2, -152, -40, 2, -152, 14, 2, -172, 14, 2], 1.4, ""]], 1.4)
	C.breech(d, -109, -37, 20, 7, 10)
	d.z("alu").rail(-170, 0, 21.6)
	d.z("paint_orange").box2(-20, -6, -40, 12, 19.6, 20.4, 0.1)
	for i in 4:
		d.screw2(-10, -34 + i * 14, 20.0, 2.6, "torx", 1.4)
	# standoff teeth above the barrel nose, fixed to the frame by two arms
	d.z("steel_dark").box2(0, 78, 8, 14, 13, 17, 1).solid([70, 4, 1, 80, 4, 1, 86, 8, 0.4, 80, 12, 0.4, 86, 16, 0.4, 80, 20, 0.4, 86, 24, 0.4, 70, 26, 2], -18, 18, 1.0, [], [], [], 1.0)
	d.box2(4, 12, -36, 10, 16.5, 20.5, 1)
	# shell card on the left
	d.z("polymer").box(-142, -30, -30, 6, -24, -19.6, 1)
	for i in 5:
		d.z("paint_green").at(-42 - i * 21, -12, -31).cy(0, 0, -22, 22, 9.0, 1.2).home()
		d.z("brass").at(-42 - i * 21, -12, -31).cy(0, 0, -25, -14, 9.4, 0.6).home()
		d.z("polymer").at(-42 - i * 21, 0, -31).turn_y([-16, 9.0, -16, 11, -6, 11, -6, 9.0], 0, 0, 18).home()
	d.z("metal").body([-104, -45, 1, -104, -51, 2, -176, -51, 2, -180, -40, 1], 16, 1)
	d.strap([-104, -48, -105, -72, -110, -78, -150, -78, -156, -72, -158, -50], 14, 4.4, 4)
	d.z("polymer").loft([[-168, -34, -100, 19, 14, 4.0], [-176, -66, -103, 18, 15, 3.6], [-184, -98, -103, 18, 15, 3.6], [-190, -126, -100, 20, 15.5, 4.0]], 2, 3)
	for i in 6:
		d.box2(-196 - i * 1.8 + 6, -166 - i * 1.8 + 4, -52 - i * 12, -46 - i * 12, 14.0, 16.4, 0.8)
	C.tail(d, -202, 19)
	d.z("metal").tube(2, 14, 15.5, 12.4, -27)
	d.move("pump", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)
	_bars(d, 4, 96)
	_own_pump(d, 88, -27)
	d.z("polymer").solid([90, -13, 2, 90, -46, 3, 100, -52, 3, 214, -52, 3, 226, -44, 2, 226, -13, 2], -22, 22, 3.0, [], Draw.grooves(100, 220, 6, -46, -20, 11, -5, 2), Draw.grooves(100, 220, 6, -46, -20, 11, -5, 2), 3.0, "steel_dark")
	d.z("steel_dark").solid([222, -40, 1, 236, -34, 1, 236, -30, 0.5, 222, -20, 1], -20, 20, 1).still()
	_slots(d, {"hw": 20, "rear": -202, "top": 27.2, "fu": 2, "trg": [-126, -43], "saf": [-164, -30], "port": [-73, 7], "port_z": 20, "rear_x": -158, "cut_x": -84, "aux": [-20, -46], "bolt": -36})
	C.rail3(d, -140, -26, 27.2)

# Slug gun: honed stone-like facets, full-length free rail over a cantilever, thumb-shelf wood grip, slim lathe-cut pump.
static func rcv_basalt_slug(d: Draw) -> void:
	var facet := [-17, -44, 6, 17, -44, 6, 20, -22, 1, 18, 4, 1, 10, 20, 1, -10, 20, 1, -18, 4, 1, -20, -22, 1]
	d.z("metal").sec(facet, -36, 3, 1.4).sec(facet, -186, -112, 1.4)
	d.sec([-17, -44, 6, 17, -44, 6, 20, -22, 1, 18.6, -4, 1, -18.6, -4, 1, -20, -22, 1], -113, -35, 0)
	d.sec([-18.6, -5, 0, -8, -5, 0, -8, 20, 0, -10, 20, 1, -18, 4, 1], -113, -35, 0)
	d.z("steel_bright").cx(-112, -44, 11, 5, 3).z("steel_dark").cx(-52, -48, 11.3, 5, 3, 0)
	d.z("metal").box(-113, -35, 17, 20, -10, 10, 0.4)
	d.z("alu").box(-182, 118, 20, 24, -8, 8, 1).rail(-182, 118, 23.6, 21, 5.6).box(60, 110, 14, 21, -5, 5, 1.4)
	d.z("steel_dark").box2(4, 40, 12, 21, 8, 12, 1)
	d.z("metal").body([-100, -43, 1, -104, -49, 3, -170, -49, 3, -174, -40, 1], 14, 1)
	d.strap([-102, -47, -104, -64, -114, -76, -134, -79, -152, -72, -160, -58, -162, -47], 11, 3.8, 5)
	d.z("wood").loft([[-166, -28, -102, 20, 16, 2.8], [-176, -56, -106, 17, 17, 2.4], [-187, -86, -110, 18, 17.5, 2.3], [-198, -114, -112, 21, 16, 2.7]], 4, 5).skin_checker(0.28, 0.78, 38, 2.2)
	d.loft([[-160, -18, -10, 6, 26, 2.6], [-180, -14, -10, 9, 25, 2.4], [-200, -12, -10, 12, 20, 2.4]], 2, 3)
	C.tail(d, -198, 19)
	d.z("metal").tube(2, 12, 15, 12.4, -27)
	d.move("pump", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, PUMP)
	_bars(d, 4, 104)
	_own_pump(d, 96, -28)
	d.z("wood").turn([98, 12.6, 98, 16, 104, 20, 120, 21.5, 150, 19.5, 190, 21.5, 210, 20, 218, 15, 218, 12.6], -28, 0, 30)
	d.z("steel_bright").turn([96, 12.6, 96, 16.6, 99, 16.6, 99, 12.6], -28, 0, 26).turn([217, 12.6, 217, 15.6, 221, 15.6, 221, 12.6], -28, 0, 26).still()
	d.text("BASALT", -76, -20, 20.1, -1, 6.4)
	_slots(d, {"hw": 19, "rear": -198, "top": 29.2, "fu": 0, "trg": [-124, -41], "saf": [-160, -30], "port": [-74, 6], "port_z": 17, "rear_x": -168, "cut_x": -110, "aux": [-20, -44], "bolt": -34})
	C.rail3(d, -130, 70, 29.2)

# Revolving shotgun: big open cylinder window, clock-spring housing, organ-pipe side grille, front handle.
static func rcv_choir_cylinder(d: Draw) -> void:
	d.z("metal").solid([10, -66, 6, 10, 20, 4, -122, 20, 4, -176, 14, 10, -196, 0, 6, -196, -28, 6, -132, -34, 4, -124, -66, 8], -20, 20, 2.6, [[-112, -58, 4, -14, -58, 4, -14, 11, 4, -112, 11, 4]], [[[-184, -22, 3, -136, -26, 3, -136, 8, 3, -176, 6, 5], 1.2, ""]], [[[-184, -22, 3, -136, -26, 3, -136, 8, 3, -176, 6, 5], 1.2, ""]], 1.2)
	d.z("brass")
	for i in 5:
		var h := [26.0, 21.0, 16.0, 12.0, 9.0]
		d.side2(Draw.oblong(-143 - i * 7.6, -18 + h[i] * 0.5, 4.0, h[i]), 18.6, 20.8, 0.8)
	d.z("steel_dark").cx(-118, -10, 5, -23)
	# clock-spring housing at the front of the window
	d.z("steel_dark").move("wind_key", "rotate", Vector3(1, 0, 0), 60, Vector3(0, -44, 0), PUMP)
	d.cx(8, 22, 14, -44, 0, 2).box(20, 34, -47, -41, -14, 14, 1.4).still()
	d.z("metal").tube(8, 26, 17, 11.5).tube(8, 16, 19, 11.5)
	d.z("polymer").loft([[70, -30, -90, 13, 13, 2.4], [70, -62, -90, 14, 14, 2.4], [66, -96, -94, 16, 14, 2.4]], 4, 4)
	d.z("metal").box(10, 92, -32, -22, -11, 11, 2)
	d.z("wood").loft([[-172, -26, -104, 18, 14, 2.8], [-182, -56, -108, 17, 15, 2.5], [-194, -92, -110, 19, 15.5, 2.5], [-202, -114, -110, 21, 15, 2.8]], 4, 4)
	d.z("metal").strap([-126, -62, -132, -76, -150, -80, -166, -74, -172, -56, -170, -34], 11, 4, 5).box(-134, -122, -66, -30, -11, 11, 2)
	C.tail(d, -208, 19, -6)
	d.text("CHOIR", -62, 13, 19.8, -1, 4.6)
	_slots(d, {"hw": 18, "rear": -208, "top": 20.5, "fu": 8, "trg": [-146, -32], "saf": [-172, -10], "port": [-24, 14], "port_z": 20, "rear_x": -110, "cut_x": -60, "aux": [30, -32], "bolt": -120, "stock": [-208, -6, 2], "feed": [-63, -23]})
	d.slot("bolt", -122, 0, 0, 0, 0, 0, Vector3(0.35, 0.8, 0.8))
	d.unit("feed", -63, -23, 0, 0, Vector3.ONE * 1.75)

# Lever shotgun with card-suit inlays, a wide spinning loop and a sawn wood wrist.
static func rcv_gambler_lever_scatter(d: Draw) -> void:
	d.z("nickel").solid([2, -44, 3, 2, 14, 8, -14, 22, 10, -118, 22, 10, -140, 6, 6, -170, -4, 10, -184, -10, 3, -184, -38, 3, -150, -44, 8], -18.5, 18.5, 3.0, [],
		[[[-96, 2, 4, -26, 2, 4, -26, 17, 4, -96, 17, 4], 7.0, "hole"]], [], 1.0)
	C.breech(d, -95, -27, 18.5, 9.5, 8.5)
	for s in [1.0, -1.0]:
		var zz: float = 18.4 * s
		d.z("paint_red").patch(Draw.gon(-24, -20, 9, 4, 0), 18.5, s, 0.3)
		d.z("steel_dark").patch([-60, -28, 0, -54, -20, 4, -54, -14, 4, -60, -10, 0, -66, -14, 4, -66, -20, 4], 18.5, s, 0.3)
		d.z("paint_red").patch([-92, -30, 0, -83, -18, 4, -86, -12, 4, -92, -15, 0, -98, -12, 4, -101, -18, 4], 18.5, s, 0.3)
		d.z("steel_dark").patch(d.circ(-124, -14, 4.4), 18.5, s, 0.3).patch(d.circ(-128.5, -21, 4.4), 18.5, s, 0.3).patch(d.circ(-119.5, -21, 4.4), 18.5, s, 0.3).patch([-122.8, -20, 0, -120.6, -29, 0, -127.4, -29, 0, -125.2, -20, 0], 18.5, s, 0.3)
	d.z("brass").move("lever", "rotate", Vector3(0, 0, 1), 64, Vector3(-54, -40, 0), [[0.0, 0.0], [0.15, 0.0], [0.42, 1.0], [0.5, 1.0], [0.82, 0.0], [1.0, 0.0]])
	d.body([-46, -40, 4, -46, -49, 4, -150, -50, 3, -150, -44, 2], 12, 1.6)
	d.strap([-88, -47, -90, -62, -100, -74, -118, -74, -130, -62, -134, -48], 11, 4.0, 5)
	d.strap([-136, -48, -140, -70, -152, -92, -182, -104, -212, -94, -220, -72, -206, -54, -176, -47, -140, -47], 13, 5.0, 6).still()
	d.unit("pin", -140, -8, 0, 0, Vector3.ONE * 1.15)
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), -40, Vector3(-140, -8, 0), PUMP)
	d.body([-145, -14, 3, -134, -14, 3, -131, 12, 2, -134, 22, 2, -142, 22, 2, -160, 28, 4, -164, 24, 1, -148, 16, 6], 9, 1.4).still()
	d.z("wood").loft([[-178, -24, 186, 15, 14, 2.4], [-200, -25, 186, 15, 14, 2.2], [-222, -24, 182, 20, 18, 2.3]], 2, 4)
	d.loft([[4, -24, 0, 19, 20, 2.8], [60, -26, 0, 20, 22, 2.5], [130, -25, 0, 18, 20, 2.5], [160, -24, 0, 16, 17, 2.8]], 3, 4).skin_checker(0.2, 0.8, 40, 2.6)
	d.z("nickel").tube(0, 8, 16, 11.5)
	_slots(d, {"hw": 18, "rear": -222, "top": 22.5, "fu": 0, "trg": [-108, -40], "saf": [-148, -28], "port": [-61, 9], "port_z": 18.5, "rear_x": -108, "cut_x": -64, "aux": [-168, -40], "bolt": -28, "stock": [-222, -24, 5]})
