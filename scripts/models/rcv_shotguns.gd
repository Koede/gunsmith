extends RefCounted
## Shotgun receivers. Origin is the front face of the receiver on the bore line. A tube magazine is the feed part and lies
## under the barrel from (0, -27) forward; the pump that rides on it belongs to the receiver and moves with the action.

const C := preload("res://scripts/models/rcv_common.gd")
const PUMP := [[0.0, 0.0], [0.2, 0.0], [0.42, 1.0], [0.52, 1.0], [0.8, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, o: Dictionary) -> void:
	C.slots(d, o)
	var f: Array = o.get("feed", [0.0, -27.0])
	d.unit("feed", f[0], f[1], 0, f[2] if f.size() > 2 else 0.0)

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
	d.move("pump", "slide", Vector3(-1, 0, 0), 76, Vector3.ZERO, PUMP)
	_bars(d, 4, 104)
	d.z("wood").loft([[96, -27, 0, 20, 20, 2.6], [120, -28, 0, 22, 23, 2.4], [205, -28, 0, 22, 23, 2.4], [232, -27, 0, 19, 20, 2.4]], 4, 3)
	d.z("wood")
	for i in 11:
		d.at(112 + i * 10.4, -28).turn([-2.6, 21.6, 0, 24.0, 2.6, 21.6], 0, 0, 28, 10).home()
	d.z("steel_dark").tube(92, 97, 17, 12.6, -27).tube(231, 236, 17, 12.6, -27)
	d.still()
	_slots(d, {"hw": 18.5, "rear": -206, "top": 22, "fu": 0, "trg": [-122, -40], "saf": [-150, -30], "port": [-70, 9], "port_z": 19, "rear_x": -140, "cut_x": -80, "aux": [-10, -43], "bolt": -34, "stock": [-206, -2, 3]})
