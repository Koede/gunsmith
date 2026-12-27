extends RefCounted
## Support gun receivers. Belt feeds seat at the left mouth of the feed tray and hang down from it; box-fed guns take the
## magazine below. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const COCK := [[0.0, 0.0], [0.08, 0.0], [0.35, 1.0], [0.45, 1.0], [0.8, 0.0], [1.0, 0.0]]
const COVER := [[0.0, 0.0], [0.1, 0.0], [0.2, 1.0], [0.3, 0.0], [0.6, 1.0], [0.8, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, o: Dictionary) -> void:
	C.slots(d, o)
	if o.has("belt"):
		var f: Array = o["belt"]
		d.unit("feed", f[0], f[1], f[2])

# Riveted box gun: hinged feed cover with ribs, long side rails, carrying handle.
static func rcv_siege_belt_rifle(d: Draw) -> void:
	d.z("metal").solid([-286, -44, 3, 18, -44, 3, 18, 14, 3, -286, 14, 3], -27, 27, 1.6, [],
		[[[-196, -8, 3, -112, -8, 3, -112, 8, 3, -196, 8, 3], 8.0, "hole"], [[-272, -26, 2, -8, -26, 2, -8, -18, 2, -272, -18, 2], 1.4, "hole"]],
		[[[-120, -6, 2, -50, -6, 2, -50, 12, 2, -120, 12, 2], 5.0, "hole"], [[-272, -36, 3, -140, -36, 3, -140, 4, 3, -272, 4, 3], 0.8, ""]])
	for i in 15:
		d.screw2(-280 + i * 21, -40, 27, 2.2, "pin", 1.0, "metal")
	for i in 7:
		d.screw(-280 + i * 25, 10, 27, -1, 2.2, "pin", 1.0, "metal")
	C.breech(d, -195, -113, 27, 0, 7.5)
	# feed cover
	d.z("metal").move("feed_cover", "rotate", Vector3(0, 0, 1), 1.2, Vector3(10, 18, 0), COVER)
	d.solid([-186, 14, 1, 6, 14, 1, 14, 22, 4, 4, 36, 6, -150, 40, 8, -186, 26, 4], -25, 25, 3.0, [], Draw.grooves(-150, -10, 6, 20, 30, 12, 4, 2), Draw.grooves(-150, -10, 6, 20, 30, 12, 4, 2), 1.2)
	d.still().z("steel_dark").cz(10, 18, -29, 29, 4.2, 0.8).box(-196, -184, 16, 30, -10, 10, 1.5)
	d.z("alu").rail(-140, -30, 38, 21, 5.6)
	# feed tray lip on the left, link chute on the right
	d.z("steel_bright").box(-118, -52, 8, 11, -40, -26, 0.8)
	d.z("steel_dark").solid([-116, -6, 2, -60, -6, 2, -56, 6, 2, -112, 6, 2], 26, 32, 1.4, [], [[-110, -3, 1, -66, -3, 1, -63, 3, 1, -107, 3, 1]], [], 4, "hole")
	# charging handle in its slot
	d.z("steel_bright").move("cocking_handle", "slide", Vector3(-1, 0, 0), 120, Vector3.ZERO, COCK).box(-40, -18, -26, -18, 24, 34, 1).cz(-30, -22, 33, 58, 5.0, 1.6).still()
	# carrying handle
	d.z("steel_dark").strap([-14, 34, -12, 62, -20, 78, -34, 82], 9, 5.0, 4)
	d.z("wood").cx(-122, -30, 8.5, 83, 0, 3)
	# trigger housing and guard
	d.z("metal").body([-168, -43, 0, -46, -43, 0, -52, -56, 4, -108, -56, 3, -112, -64, 3, -146, -64, 4, -168, -52, 8], 30, 2)
	C.guard(d, -56, -54, -120, -62, -94, 13, 4.4)
	d.z("steel_dark").screw2(-62, -49, 15, 2.6).screw2(-152, -50, 15, 2.6)
	d.text("SIEGE", -206, -16, 26.2, -1, 9).text("BELT RIFLE", -206, -27, 26.2, -1, 5)
	d.z("metal").box(-298, -284, -30, 14, -24, 24, 3)
	C.collar(d, 16, 28, 19)
	C.tail(d, -308, 19)
	_slots(d, {"hw": 27.0, "fu": 18, "hg": 28, "rear": -308, "top": 43.6, "belt": [-85, 8, -38], "mag": [-20, -46], "trg": [-86, -42], "saf": [-134, -52], "port": [-154, 0], "port_z": 27, "bolt": -40, "chg": [-296, 20], "aux": [0, -44], "rear_x": -222, "cut_x": -84, "grip": [-126, -64], "rel": [-230, -10]})
	d.slot("sight_rear", -196, 30)
	d.slot("aux_2", -260, -44)
