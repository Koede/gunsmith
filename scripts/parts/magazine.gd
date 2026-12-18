class_name PartMagazine
extends RefCounted
## Magazines. Mount is the mouth plane at the magwell bottom; the body extends up into the well (hidden) and down.
## Each shows its top cartridges via x-ray and has an animated follower that rises as rounds are used.

const W := 0.0335   # lateral width of the box body
const D := 0.032    # fore-aft depth

static func cartridge(b: ModelBuilder, xf: Transform3D, scale: float = 1.0) -> void:
	# 5.5 mm bottleneck, game-scale: case in brass, pointed bullet in bright steel (stand-in for copper jacket)
	var case_prof := PackedVector2Array([Vector2(0, 0.0), Vector2(0, 0.0052), Vector2(0.0015, 0.0058), Vector2(0.0018, 0.0050), Vector2(0.0032, 0.0049),
		Vector2(0.0270, 0.0046), Vector2(0.0315, 0.0033), Vector2(0.0345, 0.0029), Vector2(0.0345, 0.0)])
	var s := Transform3D(xf.basis.scaled(Vector3.ONE * scale), xf.origin)
	b.mb("brass").add_lathe(case_prof, 16, s, 50.0)
	var bullet := PackedVector2Array([Vector2(0.0345, 0.0), Vector2(0.0345, 0.0029), Vector2(0.0430, 0.0029), Vector2(0.0485, 0.0019), Vector2(0.0525, 0.0), ])
	b.mb("steel_bright").add_lathe(bullet, 16, s, 50.0)

static func _ribs(b: ModelBuilder, y0: float, y1: float, count: int, x_off: float = 0.0) -> void:
	for i in count:
		var y := lerpf(y0, y1, (i + 0.5) / count)
		for s in [-1.0, 1.0]:
			b.mb("polymer").add_box(Vector3(D * 0.62, 0.0022, 0.0012), 0.0006, Transform3D(Basis.IDENTITY, Vector3(x_off, y, s * (W * 0.5 + 0.0004))))

static func _lips(b: ModelBuilder, y: float) -> void:
	b.mb("steel_dark").add_box(Vector3(D + 0.0016, 0.012, W + 0.0016), 0.0014, Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))

static func _detail_box(b: ModelBuilder, h_up: float, h_down: float) -> void:
	# detail pass for straight boxes: seam welds, round-count windows with paint ticks, curved feed lips, baseplate grip dots
	var hole := b.mb("hole")
	var mk := b.mb("mark_white")
	for s in [-1.0, 1.0]:
		hole.add_box(Vector3(0.0008, h_up + h_down - 0.012, 0.0004), 0.0002, Transform3D(Basis.IDENTITY, Vector3(D * 0.5 - 0.0006, (h_up - h_down) * 0.5, s * (W * 0.5 + 0.0006))))
		for i in 6:
			mk.add_box(Vector3(0.0036 if i % 2 == 0 else 0.0022, 0.0006, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-D * 0.28, -0.012 - i * 0.014, s * (W * 0.5 + 0.0009))))
	for s in [-1.0, 1.0]:
		b.mb("steel_dark").add_box(Vector3(0.020, 0.0030, 0.0030), 0.0008, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-12.0)), Vector3(D * 0.20, h_up + 0.001, s * (W * 0.5 - 0.0024))))
	b.mb("steel_dark").add_box(Vector3(0.006, 0.0026, W - 0.008), 0.0007, Transform3D(Basis.IDENTITY, Vector3(-D * 0.5 + 0.002, h_up - 0.002, 0.0)))
	Kit.stipple(b.mb("rubber"), Vector3(0.0, -h_down - 0.0001, 0.0), D, W - 0.004, 0.0030, 0.0, false)

## CAD-modelled magazines (tools/cad/magazines.py): [rounds, follower kind]. The body meshes come from
## assets/cad/<variant>/; the animated follower and the visible rounds are added here.
const CAD := {
	"m_20": [20, "box"], "m_30": [30, "box"], "m_drum": [60, "drum"], "m_coffin": [50, "box"], "m_clear": [30, "clear"],
	"m_steel30": [30, "box"], "m_waffle": [30, "box"], "m_stub10": [10, "box"], "m_twin": [60, "box"],
	"m_snail": [32, "box"], "m_sleeve40": [40, "box"], "m_saddle": [100, "box"], "m_ladder": [25, "box"],
	"m_crescent": [45, "box"], "m_facet": [30, "box"],
}
const CLEAR_PATH := [Vector3(-0.001, 0.062, 0), Vector3(-0.001, 0.0, 0), Vector3(0.004, -0.060, 0), Vector3(0.017, -0.118, 0), Vector3(0.030, -0.150, 0)]

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	if CAD.has(variant) and b.add_cad(variant):
		b.anchor_at("mount", Vector3.ZERO)
		var c: Array = CAD[variant]
		match c[1]:
			"drum":
				_drum_follower(b, -0.112)
			"clear":
				_round_column(b, CLEAR_PATH, 14)
			_:
				_follower(b, -0.008, 0.045, [], 1)
		b.meta["rounds"] = c[0]
		return
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	b.anchor_at("mount", Vector3.ZERO)
	match variant:
		"m_20":
			# straight 20-round box
			var h_down := 0.098
			var h_up := 0.062
			var y_c := (h_up - h_down) * 0.5
			b.mb("polymer").add_box(Vector3(D, h_up + h_down, W), 0.0042, Transform3D(Basis.IDENTITY, Vector3(0, y_c, 0)))
			_ribs(b, -h_down + 0.014, -0.006, 6)
			_lips(b, h_up - 0.004)
			# floorplate with a pull tab
			b.mb("polymer").add_box(Vector3(D + 0.004, 0.006, W + 0.003), 0.002, Transform3D(Basis.IDENTITY, Vector3(0, -h_down - 0.003, 0)))
			b.mb("polymer").add_box(Vector3(0.008, 0.016, W - 0.012), 0.003, Transform3D(Basis.IDENTITY, Vector3(0.012, -h_down - 0.010, 0)))
			# witness windows
			for i in 5:
				for s in [-1.0, 1.0]:
					b.mb("hole").add_cyl(0.0022, 0.0, 0.0008, Kit.along_z(Vector3(0.0, -0.012 - i * 0.014, s * (W * 0.5 + 0.0005))).rotated_local(Vector3(0, 1, 0), 0.0 if s > 0 else PI), 0.0003, 12)
			_follower(b, -0.01, 0.045, [Vector3(0.001, 0.0, 0.0)], 1)
			_detail_box(b, h_up, h_down)
			b.meta["rounds"] = 20
		"m_30":
			# curved 30-round box: sweep along an arc that bends forward at the bottom
			var arc := MeshBuilder.arc_frames(Vector2(0.115, 0.06), 0.185, PI + 0.30, PI + 0.0, 12)
			# arc_frames builds around a centre; instead lay out a custom smooth path
			var path: Array = [Vector3(-0.001, 0.062, 0), Vector3(-0.001, 0.0, 0), Vector3(0.004, -0.060, 0), Vector3(0.017, -0.118, 0), Vector3(0.036, -0.164, 0)]
			var prof := MeshBuilder.rounded_rect(0.0335, D, 0.0042, 4)
			var sc := func(t: float) -> Vector3: return Vector3(1.0, 1.0, 1.0)
			var frames := MeshBuilder.path_frames(path, 8, sc)
			# path_frames gives Y as the path's left normal: for a downward path that is +X-ish; the profile is symmetric enough
			b.mb("polymer").add_sweep(MeshBuilder.rounded_rect(D, W, 0.0042, 4), frames, true)
			for i in 9:
				var t := 0.25 + i * 0.075
				var pos := _path_pos(path, t)
				for s in [-1.0, 1.0]:
					b.mb("polymer").add_box(Vector3(0.0125, 0.0022, 0.0012), 0.0006, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(_path_angle(path, t))), Vector3(pos.x + 0.0, pos.y, s * (W * 0.5 + 0.0004))))
			_lips(b, 0.058)
			var end: Vector3 = path[path.size() - 1]
			b.mb("polymer").add_box(Vector3(D + 0.004, 0.006, W + 0.003), 0.002, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-22.0)), Vector3(end.x + 0.0016, end.y - 0.001, 0)))
			_follower(b, -0.005, 0.045, [Vector3(0.004, 0, 0.0)], 1)
			for s in [-1.0, 1.0]:
				b.mb("steel_dark").add_box(Vector3(0.020, 0.0030, 0.0030), 0.0008, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-12.0)), Vector3(D * 0.20, 0.059, s * (W * 0.5 - 0.0024))))
			for i in 8:
				var tt := 0.30 + i * 0.07
				var pp := _path_pos(path, tt)
				b.mb("mark_white").add_box(Vector3(0.0036 if i % 2 == 0 else 0.0022, 0.0006, 0.0003), 0.0001, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(_path_angle(path, tt))), Vector3(pp.x - D * 0.28, pp.y, W * 0.5 + 0.0009)))
			b.meta["rounds"] = 30
		_:
			# m_drum: neck + 60-round drum
			var neck_h := 0.052
			b.mb("polymer").add_box(Vector3(D, neck_h + 0.062, W), 0.0042, Transform3D(Basis.IDENTITY, Vector3(0, (0.062 - neck_h) * 0.5, 0)))
			_lips(b, 0.058)
			var dy := -neck_h - 0.060
			var drum := PackedVector2Array([Vector2(-0.034, 0.0), Vector2(-0.034, 0.058), Vector2(-0.031, 0.0645), Vector2(-0.026, 0.0668), Vector2(-0.020, 0.0678),
				Vector2(0.020, 0.0678), Vector2(0.026, 0.0668), Vector2(0.031, 0.0645), Vector2(0.034, 0.058), Vector2(0.034, 0.0)])
			var dx := Kit.along_z(Vector3(0.002, dy, 0))
			b.mb("polymer").add_lathe(drum, 64, dx, 55.0)
			# radial ribs on both faces
			for s in [-1.0, 1.0]:
				var face_basis := Kit.along_z(Vector3(0, 0, 0)).basis
				for i in 16:
					var a := TAU * i / 16.0
					var pos := Vector3(0.002 + cos(a) * 0.043, dy + sin(a) * 0.043, s * 0.0343)
					b.mb("polymer").add_box(Vector3(0.0235, 0.0036, 0.0016), 0.0008, Transform3D(Basis(Vector3(0, 0, 1), a), pos))
				b.mb("steel_dark").add_cyl(0.017, 0.0, 0.0022, Transform3D(Kit.along_z(Vector3.ZERO).basis * (Basis(Vector3.UP, 0.0 if s > 0 else PI)), Vector3(0.002, dy, s * 0.0340)), 0.0007, 32)
				b.mb("glass").add_cyl(0.011, 0.0, 0.0012, Transform3D(Kit.along_z(Vector3.ZERO).basis * (Basis(Vector3.UP, 0.0 if s > 0 else PI)), Vector3(0.002, dy, s * 0.0362)), 0.0004, 24)
			b.mb("steel_dark").add_cyl(0.0058, -0.040, 0.040, Kit.along_z(Vector3(0.002, dy, 0)), 0.001, 20)
			# rim screws, seam ring and a winding-key lug
			for s in [-1.0, 1.0]:
				for i in 12:
					var a3 := TAU * (i + 0.5) / 12.0
					Kit.hex_bolt(b.mb("steel_dark"), Vector3(0.002 + cos(a3) * 0.0285, dy + sin(a3) * 0.0285, s * 0.0345), Vector3(0, 0, s), 0.0017)
				b.mb("steel_dark").add_torus(0.0338, 0.0007, 0.0, Transform3D(Kit.along_z(Vector3(0.002, dy, 0)).basis, Vector3(0.002, dy, 0.0)), 48, 6)
			b.mb("steel_dark").add_box(Vector3(0.012, 0.012, 0.008), 0.0025, Transform3D(Basis.IDENTITY, Vector3(0.002, dy - 0.0705, 0.0)))
			_drum_follower(b, dy)
			b.meta["rounds"] = 60

static func _drum_follower(b: ModelBuilder, dy: float) -> void:
	# rounds riding the drum's rotor, turning as the drum empties
	b.begin_group("follower", Vector3(0.002, dy, 0), {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": -70.0, "keys": [[0.0, 0.0], [0.30, 0.0], [0.5, 1.0], [1.0, 1.0]]})
	for i in 5:
		var a2 := deg_to_rad(40.0 + i * 52.0)
		b.mb("brass").add_cyl(0.0034, -0.018, 0.018, Transform3D(Basis(Vector3(0, 0, 1), a2 + PI * 0.5), Vector3(0.002 + cos(a2) * 0.047, dy + sin(a2) * 0.047, 0.0)), 0.0006, 10)
	b.end_group()

static func _round_column(b: ModelBuilder, path: Array, count: int) -> void:
	# a staggered column of rounds along the body's curve (seen through a clear shell)
	for k in count:
		var t := 0.06 + k * 0.058
		var pos := _path_pos(path, t)
		var d: Vector3 = path[clampi(int(floor(t * (path.size() - 1))) + 1, 1, path.size() - 1)] - path[clampi(int(floor(t * (path.size() - 1))), 0, path.size() - 2)]
		var ang := atan2(d.x, -d.y)
		var bas := Basis(Vector3(0, 0, 1), ang)
		cartridge(b, Transform3D(bas * Basis.from_scale(Vector3(0.56, 1.0, 1.0)), pos + bas * Vector3(-0.0145, 0.0, 0.0) + Vector3(0, 0, (-0.0045 if k % 2 == 0 else 0.0045))), 1.0)

static func _path_pos(path: Array, t: float) -> Vector3:
	var f := t * (path.size() - 1)
	var i := clampi(int(floor(f)), 0, path.size() - 2)
	return (path[i] as Vector3).lerp(path[i + 1], f - i)

static func _path_angle(path: Array, t: float) -> float:
	var f := t * (path.size() - 1)
	var i := clampi(int(floor(f)), 0, path.size() - 2)
	var d: Vector3 = path[i + 1] - path[i]
	return rad_to_deg(atan2(d.x, -d.y)) * -1.0

static func _follower(b: ModelBuilder, y: float, top: float, positions: Array, _n: int) -> void:
	# spring and follower inside the box (visible in x-ray); two stacked cartridges at the feed lips
	b.begin_group("follower", Vector3(0, y, 0), {"type": "slide", "axis": Vector3(0, 1, 0), "amount": 0.012, "keys": [[0.0, 0.0], [0.3, 0.0], [0.45, 1.0], [0.85, 1.0], [1.0, 0.0]]})
	b.mb("polymer").add_box(Vector3(D - 0.007, 0.004, W - 0.009), 0.0012, Transform3D(Basis.IDENTITY, Vector3(0, y, 0)))
	var steel := b.mb("steel_dark")
	for i in 4:
		var yy := y - 0.012 - i * 0.012
		steel.add_box(Vector3(D - 0.012, 0.0018, W - 0.014), 0.0006, Transform3D(Basis(Vector3(0, 1, 0), deg_to_rad(0.0)), Vector3(0.0, yy, 0.0)))
	b.end_group()
	# the two top rounds, staggered, lying in the feed path (pointing forward)
	for k in 2:
		var cy := 0.040 - k * 0.0112
		var cx := -0.0165 + (k % 2) * 0.004
		# game-scale rounds shortened so they sit inside the magazine and magwell
		cartridge(b, Transform3D(Basis.from_scale(Vector3(0.58, 1.0, 1.0)), Vector3(-0.0150, cy, (-0.0045 if k % 2 == 0 else 0.0045))), 1.0)
