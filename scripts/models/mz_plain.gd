extends RefCounted
## Baseline muzzle devices and suppressors. Same layout as mz_devices.gd.

const B := preload("res://scripts/models/brl_common.gd")
const V := preload("res://scripts/models/mz_devices.gd")
const S := preload("res://scripts/models/mz_cans.gd")

# Closed cage of slim upright bars between two rings, with a little perch bar and a bell on top.
static func mz_aviary_birdcage(d: Draw) -> void:
	V._collar(d, 11)
	d.z("metal").tube(8, 14, 12.6, 4.6, 0, 0, 0.8)
	for i in 10:
		d.z("nickel").at(0, 0, 0, i * 36.0).wire([Vector3(12, 11, 0), Vector3(24, 12.6, 0), Vector3(38, 12, 0), Vector3(48, 9, 0)], 1.1, 5, 6).home()
	d.z("metal").tube(29, 32, 13.4, 11.4, 0, 0, 0.5)
	d.turn([46, 4.6, 46, 10.6, 50, 10.6, 54, 7.4, 54, 4.6], 0, 0, 28)
	d.z("brass").wire([Vector3(28, 13, 0), Vector3(28, 18, 0), Vector3(33, 18, 0), Vector3(33, 13, 0)], 0.9, 3)

# Three broad fork prongs with bright barbed tips.
static func mz_trident_prong(d: Draw) -> void:
	V._collar(d, 11)
	d.z("metal").tube(8, 20, 11.6, 4.6, 0, 0, 0.8)
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90)
		d.z("metal").solid([16, 7, 0, 16, 11.6, 0, 50, 13.4, 1, 58, 11, 1, 50, 7.4, 1], -4.4, 4.4, 1)
		d.z("steel_bright").solid([48, 6.6, 0.4, 50, 15.4, 0.4, 72, 10.4, 0.3], -3, 3, 1).home()
	d.z("paint_blue").tube(20, 23, 12.4, 11)

# Fat spiral channels cut right through a round body, twisting like a drill.
static func mz_spiral_vortex(d: Draw) -> void:
	V._collar(d, 11.4)
	d.z("metal").tube(8, 16, 13, 4.6, 0, 0, 0.8)
	for i in 5:
		var pts := []
		for k in 12:
			var a := deg_to_rad(i * 72.0 + k * 15.0)
			pts.append(Vector3(13 + k * 3.6, cos(a) * 9.6, sin(a) * 9.6))
		d.z("metal").wire(pts, 3.0, 2, 8)
		d.z("glow_blue" if i == 0 else "copper").ball(53, cos(deg_to_rad(i * 72.0 + 165)) * 9.6, sin(deg_to_rad(i * 72.0 + 165)) * 9.6, 3.4)
	d.z("nickel").tube(14, 52, 6, 4.6)

# Wide stepped cone with a mesh of holes and a soft fabric-look diffuser ring.
static func mz_smoke_dispersal_cone(d: Draw) -> void:
	V._collar(d, 11)
	B.tube(d.z("metal"), [8, 11, 20, 12, 21, 15, 32, 17, 33, 20, 46, 22, 47, 25, 60, 26, 61, 25], 6, 36)
	for r in 3:
		for k in 12:
			d.z("hole").at([14, 27, 40][r], 0, 0, k * 30.0 + r * 15).cy(0, 0, [10.6, 15, 20][r], [12, 16.8, 21.8][r], 1.8 + r * 0.5, 0).home()
	d.z("fabric").tube(56, 64, 27, 22, 0, 0, 2)
	for k in 8:
		d.z("nickel").at(0, 0, 0, k * 45.0).box(46, 60, 8, 23, -0.6, 0.6, 0).home()

# Reference can: straight tube, three plain rings, one flat with a serial plate.
static func mz_standard_rifle_can(d: Draw) -> void:
	S._caps(d, "metal", 168, 19)
	d.z("metal").tube(10, 162, 19, 16)
	for x in [40, 86, 132]:
		d.z("steel_dark").tube(x, x + 4, 19.6, 18, 0, 0, 0.4)
	d.z("steel_dark").knurl("x", 0, 0, 12, 26, 19.8, 40, 0.8, 0.8)
	d.z("nickel").box2(52, 78, -4, 4, 17.6, 19.4, 0.4)
	d.text("STD", 65, -2.6, 19.4, 1, 5, "steel_dark").text("STD", 65, -2.6, 19.4, -1, 5, "steel_dark")

# Compact can: short, fat, faceted, with a sling eye.
static func mz_carbine_compact_can(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 10, -4, 12, 2, 13, 6, 15, 10, 15], 6.4, 32)
	d.z("alu").sec(Draw.gon(0, 0, 22.6, 6, 0, 3), 8, 92, 2.4, [d.circ(0, 0, 5, 18)])
	for i in 6:
		d.at(0, 0, 0, i * 60.0).z("steel_dark")
		for k in 3:
			d.box(20 + k * 21, 34 + k * 21, 18.4, 20.2, -4, 4, 0.8)
		d.home()
	d.z("paint_red").tube(4, 8, 16, 13)
	d.z("steel_bright").wire([Vector3(84, -19, -5), Vector3(84, -28, -5), Vector3(84, -31, 0), Vector3(84, -28, 5), Vector3(84, -19, 5)], 1.5, 4)
