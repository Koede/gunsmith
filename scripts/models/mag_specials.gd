extends RefCounted
## Feeds for the special calibers, box-fed shotguns and rimfire rifles. See mag_common.gd.

const M := preload("res://scripts/models/mag_common.gd")

static func _drum(d: Draw, zone: String, x: float, y: float, prof: Array, segs := 44) -> void:
	d.z(zone).at(x, y, 0).turn_z(prof, 0, 0, segs).home()

# Cell canister: a glass flask of amber light in a wire guard, with a screw cap below.
static func mag_cell_canister(d: Draw) -> void:
	d.z("polymer").plan([-15, -9, 3, 15, -9, 3, 15, 9, 3, -15, 9, 3], -10, 26, 1)
	for s in [1.0, -1.0]:
		d.z("brass").box(-8, 8, 20, 28, minf(9 * s, 9.8 * s), maxf(9 * s, 9.8 * s), 0.2)
	d.z("steel_dark").turn_y([-26, 0, -26, 17, -22, 19, -10, 19, -8, 16, -8, 0], 0, 0, 30)
	d.z("glass").turn_y([-92, 0, -92, 15, -88, 17.4, -28, 17.4, -26, 16, -26, 0], 0, 0, 30)
	d.move("charge", "slide", Vector3(0, 1, 0), 6, Vector3.ZERO, M.RISE).z("glow_amber").turn_y([-86, 0, -84, 9, -70, 11, -44, 9, -34, 5, -32, 0], 0, 0, 20).still()
	for i in 6:
		var a := i * TAU / 6
		d.z("steel_bright").wire([Vector3(cos(a) * 19, -20, sin(a) * 19), Vector3(cos(a) * 20, -58, sin(a) * 20), Vector3(cos(a) * 17, -96, sin(a) * 17)], 1.0, 4, 6)
	d.z("steel_dark").knurl("y", 0, 0, -106, -92, 19, 26, 1.0, 1.0)
	M.sockets(d, 15.5, 9, 30, [0, -106], [0, -58], false)

# Cell wafers: a rack of thin plates that slide in sideways, each edge lit.
static func mag_cell_wafer(d: Draw) -> void:
	d.z("polymer").plan([-15.5, -9, 3, 15.5, -9, 3, 15.5, 9, 3, -15.5, 9, 3], -12, 26, 1)
	d.z("alu").box(-19, -13, -98, -8, -11, 11, 1.2).box(13, 19, -98, -8, -11, 11, 1.2).box(-19, 19, -102, -96, -12, 12, 1.4)
	d.move("wafers", "slide", Vector3(0, 1, 0), 5, Vector3.ZERO, M.RISE)
	for i in 7:
		var y := -90.0 + i * 11.5
		d.z("steel_dark").box(-13, 13, y, y + 6.4, -10, 10, 0.8).z("glow_amber").box(-10, 10, y + 2.2, y + 4.2, -10.8, 10.8, 0.1)
	d.still()
	d.z("brass").box(-8, 8, 20, 28, 9, 9.8, 0.2)
	M.sockets(d, 19, 11, 30, [0, -102], [0, -50])

# Coil rack: heavy slugs held nose-up between two copper bus bars.
static func mag_coil_rack(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "alu", "p", 5.4, 1)
	d.z("alu").box(-18, -13, -112, 0, -10, 10, 1.2).box(13, 18, -112, 0, -10, 10, 1.2)
	for s in [1.0, -1.0]:
		d.z("copper").box(-15, 15, -106, -98, minf(9 * s, 12 * s), maxf(9 * s, 12 * s), 0.6).box(-15, 15, -16, -8, minf(9 * s, 12 * s), maxf(9 * s, 12 * s), 0.6)
	for i in 6:
		var y := -22.0 - i * 13.4
		d.z("steel_bright").turn([-12, 0, -12, 5.6, 4, 5.6, 9, 3.6, 12, 0], y, 0, 18).z("glow_blue").tube(-7, -4, 5.9, 5.0, y, 0, 0.1)
	d.z("steel_dark").box(-19, 20, -119, -111, -12, 12, 1.4)
	M.sockets(d, 18, 11, 30, [0, -119], [0, -60])

# Coil drum: slotted wheel of slugs round a glowing capacitor hub.
static func mag_coil_wheel(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "alu", "p", 5.4, 1)
	M.straight(d, "alu", 15.5, 10, -30, 6)
	_drum(d, "polymer", 0, -78, [-15, 0, -15, 44, -12, 48, 12, 48, 15, 44, 15, 0])
	for s in [1.0, -1.0]:
		d.at(0, -78, 0, 0, 0 if s > 0 else 180)
		for i in 8:
			var a := i * TAU / 8
			d.z("copper").cz(cos(a) * 34, sin(a) * 34, 14, 17.4, 7, 0.8).z("steel_bright").cz(cos(a) * 34, sin(a) * 34, 17, 19, 3.6, 0.8)
		d.z("glow_blue").cz(0, 0, 14, 17, 15, 1.0).z("steel_dark").cz(0, 0, 16, 19.4, 7, 1.0)
		d.home()
	d.z("steel_dark").box(-12, 12, -131, -125, -12, 12, 1.6)
	M.sockets(d, 15.5, 10, 30, [0, -131], [30, -112], false)

# Marker hopper: see-through ball bin hanging under the grip, two paint colours mixed.
static func mag_marker_hopper(d: Draw) -> void:
	d.z("polymer").plan([-15, -9, 3, 15, -9, 3, 15, 9, 3, -15, 9, 3], -14, 26, 1)
	d.z("polymer").loft([[0, -12, -90, 15, 10, 4], [3, -28, -90, 22, 16, 3]], 1, 3)
	d.z("glass").loft([[3, -27, -90, 24, 18, 3], [5, -60, -90, 29, 21, 3], [5, -88, -90, 24, 18, 2.6]], 3, 4)
	d.move("paint", "slide", Vector3(0, 1, 0), 4, Vector3.ZERO, M.RISE)
	for y in 4:
		for x in 4:
			for zz in 2:
				var at := Vector3(-15.0 + x * 13.0 + (y % 2) * 3.0, -82.0 + y * 13.6, zz * 14.0 - 7.0 + (x % 2) * 3.0)
				d.z("paint_red" if (x * 3 + y * 5 + zz) % 3 == 0 else "paint_yellow").turn([at.x - 5.8, 0, at.x - 4.1, 4.1, at.x, 5.8, at.x + 4.1, 4.1, at.x + 5.8, 0], at.y, at.z, 10)
	d.still()
	d.z("steel_dark").box(-14, 24, -94, -88, -13, 13, 2)
	M.sockets(d, 22, 15, 30, [4, -94], [4, -46], false)

# Dart box: open-fronted tray with fletched darts lying in it.
static func mag_dart_box(d: Draw) -> void:
	M.tower(d, 15.5, 9, 30, "paint_green", "p", 4.4, 1)
	d.z("paint_green").box(-17, 17, -12, 0, -10.4, 10.4, 1.4).box(-17, -12, -92, -8, -10.4, 10.4, 1.4).box(-17, 19, -98, -90, -11.4, 11.4, 1.6)
	for s in [1.0, -1.0]:
		d.box(-15, 4, -92, -10, minf(9 * s, 10.4 * s), maxf(9 * s, 10.4 * s), 0.4)
	for i in 6:
		var y := -20.0 - i * 12.4
		d.z("nickel").cx(-10, 12, 3.0, y, 0, 0.6).z("steel_bright").turn([12, 1.2, 22, 0.3, 23, 0], y, 0, 8).z("paint_orange").turn([-12, 0, -12, 5, -9, 5.2, -4, 2.8, -4, 0], y, 0, 10)
	M.sockets(d, 17, 10, 30, [0, -98], [-8, -52])

# --- shells for box-fed shotguns

# Scatter drum: big round tin with a spiral of brass shell bases showing through its face.
static func mag_scatter_drum(d: Draw) -> void:
	M.tower(d, 30, 13, 42, "metal", "s", 9.4, 1)
	M.straight(d, "metal", 30, 14, -20, 7)
	_drum(d, "metal", 0, -92, [-34, 0, -34, 66, -30, 72, 30, 72, 34, 66, 34, 0], 52)
	for s in [1.0, -1.0]:
		d.at(0, -92, 0, 0, 0 if s > 0 else 180)
		for i in 14:
			var a := i * 0.62
			var r := 14.0 + i * 3.2
			d.z("brass").cz(cos(a) * r, sin(a) * r, 33, 35.6, 6.6, 0.8).z("copper").cz(cos(a) * r, sin(a) * r, 35, 36.4, 2.2, 0.2)
		d.z("steel_dark").cz(0, 0, 33, 38, 7, 1.4)
		d.home()
	d.z("paint_red").box(-14, 14, -168, -162, -26, 26, 1.6)
	M.sockets(d, 30, 14, 42, [0, -168], [40, -140], false)

# Scatter saddle: twin cans slung either side of a short neck.
static func mag_scatter_saddle(d: Draw) -> void:
	M.tower(d, 30, 13, 42, "metal", "s", 9.4, 1)
	M.straight(d, "metal", 30, 14, -34, 7)
	for s in [1.0, -1.0]:
		d.z("metal").turn([-40, 0, -40, 30, -36, 34, 34, 34, 38, 30, 38, 0], -44, 38 * s, 36)
		for x in [-26.0, 0.0, 24.0]:
			d.z("steel_dark").tube(x - 3, x + 3, 35.2, 33, -44, 38 * s, 0.6)
		d.z("paint_yellow").cx(38, 40, 14, -44, 38 * s, 0.6)
		d.z("brass").cx(39.6, 41, 8.6, -44, 38 * s, 0.4)
	d.z("steel_dark").box(-22, 22, -20, -8, -40, 40, 2)
	M.sockets(d, 30, 14, 42, [0, -80], [0, -20], false)

# Scatter stick: plain straight box, ribbed, with coloured hulls behind a long slot.
static func mag_scatter_stick(d: Draw) -> void:
	M.tower(d, 30, 13, 42, "polymer", "s", 9.4, 1)
	d.z("polymer").loft([[0, 1, -90, 31, 14, 7], [0, -118, -90, 31, 14, 7]], 1.4, 1, 32)
	for i in 6:
		var y := -14.0 - i * 18.4
		d.z(["paint_red", "paint_blue", "paint_green"][i % 3]).side2(Draw.oblong(6, y, 40, 9), 13.4, 14.5, 0.3)
		d.z("brass").side2(Draw.oblong(-19, y, 9, 9.6), 13.4, 14.7, 0.3)
	d.z("steel_dark").box(-33, 34, -126, -117, -15.6, 15.6, 1.6)
	M.sockets(d, 31, 14, 42, [0, -126], [0, -60])

# --- rimfire rifle magazines

# Rim banana: deep curve of thin clear plastic with tiny rounds stacked inside.
static func mag_rim_banana(d: Draw) -> void:
	M.tower(d, 15, 7.6, 56, "polymer", "p", 2.9, 1)
	d.z("glass").loft([[0, 0, -90, 15.4, 8.4, 6], [6, -46, -76, 15.4, 8.4, 6], [24, -92, -62, 15.4, 8.4, 6]], 1, 5, 30)
	for i in 17:
		var t := i / 16.0
		var x := lerpf(-1, 21, t * t) + t * 2.0
		d.z("brass").at(x, -4 - t * 82, 0, 0, 0, t * 28).cx(-9, 6, 2.6, 0, 0, 0.3).z("copper").turn([6, 2.2, 9, 1.4, 10.4, 0], 0, 0, 10).home()
	d.z("paint_blue").at(26.6, -97, 0, 0, 0, 28).box(-17, 17, -4, 4, -10, 10, 1.4).home()
	M.sockets(d, 15, 8, 56, [28, -100, 28], [8, -46])

# Rim rotary: squat box with a ten-pointed star wheel in a window.
static func mag_rim_rotary(d: Draw) -> void:
	M.tower(d, 15, 9, 56, "metal", "p", 2.9, 1)
	d.z("metal").solid([-20, 1, 2, 20, 1, 2, 20, -34, 8, -20, -34, 8], -15, 15, 2)
	for s in [1.0, -1.0]:
		d.z("hole").side2(d.circ(0, -16, 13), 14.6, 15.2, 0)
		d.z("nickel").at(0, -16, 0, 0, 0 if s > 0 else 180)
		for i in 10:
			var a := i * TAU / 10
			d.z("brass").cz(cos(a) * 9.6, sin(a) * 9.6, 14.6, 16.2, 2.6, 0.3)
		d.z("nickel").cz(0, 0, 14.6, 17, 5, 0.8).home()
	d.z("steel_dark").box(-15, 15, -38, -33, -13, 13, 1.2)
	M.sockets(d, 18, 13, 56, [0, -38], [0, -4])

# Rim drum: toy-bright flat drum with a counting window that runs round the rim.
static func mag_rim_drum(d: Draw) -> void:
	M.tower(d, 15, 9, 56, "polymer", "p", 2.9, 1)
	M.straight(d, "polymer", 15.6, 10, -18, 6)
	_drum(d, "paint_yellow", 0, -62, [-17, 0, -17, 42, -13, 47, 13, 47, 17, 42, 17, 0], 48)
	for s in [1.0, -1.0]:
		d.at(0, -62, 0, 0, 0 if s > 0 else 180)
		d.z("glass").solid(Draw.arc(0, 0, 38, 30, 20, 300, 26), 16.4, 17.6, 0)
		for i in 18:
			var a := deg_to_rad(26 + i * 15.6)
			d.z("brass").cz(cos(a) * 34, sin(a) * 34, 16.6, 18, 2.4, 0.2)
		d.z("steel_dark").knurl("z", 0, 0, 16.6, 22, 13, 18, 1.2, 1.0).home()
	d.z("steel_dark").box(-12, 12, -113, -107, -12, 12, 1.4)
	M.sockets(d, 15.6, 10, 56, [0, -113], [28, -92], false)
