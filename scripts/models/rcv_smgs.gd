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
