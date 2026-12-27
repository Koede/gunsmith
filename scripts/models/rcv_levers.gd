extends RefCounted
## Lever-action receivers. Origin is the front face on the bore line. The tube magazine (feed part) lies under the barrel from
## (0, -25) forward; the fore-end, hammer and swinging lever belong to the receiver.

const C := preload("res://scripts/models/rcv_common.gd")
const SWING := [[0.0, 0.0], [0.15, 0.0], [0.42, 1.0], [0.5, 1.0], [0.82, 0.0], [1.0, 0.0]]
const HAMMER := [[0.0, 0.0], [0.04, 0.0], [0.08, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, o: Dictionary) -> void:
	C.slots(d, o)
	var f: Array = o.get("feed", [0.0, -25.0])
	d.unit("feed", f[0], f[1])

static func _hammer(d: Draw, x: float, y: float, spur := 1.0) -> void:
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), -40, Vector3(x, y, 0), HAMMER)
	d.body([x - 5, y - 4, 3, x + 5, y - 4, 3, x + 9, y + 20, 2, x + 7, y + 30, 2, x - 1, y + 29, 2, x - 14 * spur, y + 34, 3, x - 20 * spur, y + 31, 1, x - 9, y + 24, 6, x - 5, y + 12, 4], 8, 1.2)
	d.still()

# Saddle classic: slab-sided steel, straight walnut wrist, plain oval loop, brass gate and band.
static func rcv_dry_creek_lever(d: Draw) -> void:
	d.z("metal").solid([2, -40, 2, 2, 12, 5, -10, 17, 4, -112, 17, 4, -128, 6, 5, -170, -6, 14, -196, -10, 2, -196, -34, 2, -150, -40, 8], -16.5, 16.5, 2.4, [],
		[[[-86, 3, 3, -30, 3, 3, -30, 13, 3, -86, 13, 3], 6.0, "hole"], [[-60, -30, 6, -20, -30, 6, -20, -17, 6, -60, -17, 6], 1.0, "brass"]], [[[-108, -32, 4, -14, -32, 4, -14, 6, 4, -108, 6, 4], 0.4, ""]])
	C.breech(d, -85, -31, 16.5, 8, 5)
	d.text("DRY CREEK", -61, -8, 16.1, -1, 7.0).text("LEVER WORKS", -61, -18, 16.1, -1, 4.0)
	d.z("brass").solid([-56, -28, 5, -30, -28, 5, -24, -22, 4, -30, -19, 4, -56, -19, 5], 15.4, 16.8, 0.4)
	_hammer(d, -126, -14)
	d.z("steel_dark").screw2(-24, 8, 16.5, 2.6, "slot", 0.4).screw2(-118, -34, 16.5, 2.8, "slot", 0.4).screw2(-148, -30, 16.5, 2.6, "slot", 0.4)
	# lever with its loop
	d.z("metal").move("lever", "rotate", Vector3(0, 0, 1), -62, Vector3(-62, -38, 0), SWING)
	d.body([-52, -36, 4, -52, -44, 4, -100, -46, 3, -104, -40, 2, -66, -34, 3], 11, 1.6)
	d.strap([-92, -42, -94, -58, -104, -68, -120, -68, -132, -58, -138, -47], 11, 4.4, 4)
	d.strap([-136, -46, -146, -48, -160, -50, -160, -50], 11, 5.0, 3)
	d.strap([-156, -48, -157, -66, -164, -78, -186, -86, -208, -84, -216, -74, -210, -62, -190, -54, -158, -48], 11, 5.0, 5)
	d.still()
	# straight wrist and fore-end
	d.z("wood").loft([[-190, -22, 184, 13.5, 13, 2.6], [-206, -22, 184, 15, 14.5, 2.4], [-226, -20, 182, 20, 18, 2.4]], 2, 4)
	d.loft([[4, -19, 0, 21, 16, 3.2], [40, -20, 0, 21.5, 18.5, 2.8], [150, -20, 0, 20, 17.5, 2.8], [186, -20, 0, 18, 16, 3.0]], 1.5, 3)
	d.z("brass").loft([[184, -20, 0, 19, 17, 3.0], [196, -20, 0, 19, 17, 3.0]], 1, 1)
	d.z("steel_dark").screw(190, -20, 17, 1, 2.4, "slot").screw(190, -20, 17, -1, 2.4, "slot")
	d.z("metal").tube(0, 8, 14, 10).box(-104, -96, 16.5, 18.5, -6, 6, 0.6)
	_slots(d, {"hw": 16.5, "rear": -224, "top": 17, "fu": 0, "trg": [-112, -32], "saf": [-156, -20], "port": [-58, 8], "port_z": 16.5, "bolt": -20, "stock": [-226, -20, 5], "rear_x": -30, "cut_x": -70, "aux": [-174, -38]})
