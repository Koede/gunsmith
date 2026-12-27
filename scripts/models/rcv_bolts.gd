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
	d.ball(x - 10, drop - 3, r + reach + 2, knob)
	d.still()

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
