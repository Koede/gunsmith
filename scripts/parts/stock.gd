class_name PartStock
extends RefCounted
## Stocks (with their receiver-extension tube). Mount is the front face at x=0; the stock extends rearward (-X).

static func _tube(b: ModelBuilder, x0: float, x1: float, r: float = 0.0188) -> void:
	# x0 > x1 (rear). Buffer tube with castle nut ring and index ribs.
	b.mb("alu").add_tube(r, r - 0.0028, x1, x0, Transform3D.IDENTITY, 44, 0.0008)
	b.mb("steel_dark").add_cyl(r + 0.0022, x0 - 0.0155, x0 - 0.0015, Transform3D.IDENTITY, 0.0012, 44)
	Kit.ribs(b.mb("steel_dark"), x0 - 0.014, x0 - 0.0025, 6, r + 0.0022, 0.0009, 0.0007)

static func _pad(b: ModelBuilder, x: float, y: float, h: float, w: float, tilt_deg: float) -> void:
	# rubber buttpad with ridges. Face is at x (rear-facing), centre at y.
	for s in [-1.0, 1.0]:
		for k in 2:
			Kit.hex_bolt(b.mb("steel_dark"), Vector3(x + 0.0042, y + (k - 0.5) * h * 0.72, s * (w * 0.5 - 0.006)), Vector3(0, 0, s), 0.0022)
	var xf := Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(tilt_deg)), Vector3(x, y, 0))
	b.mb("rubber").add_box(Vector3(0.012, h, w), 0.0035, xf)
	for i in 8:
		var yy := -h * 0.42 + i * (h * 0.84 / 7.0)
		b.mb("rubber").add_box(Vector3(0.0016, 0.0028, w * 0.86), 0.0006, xf * Transform3D(Basis.IDENTITY, Vector3(-0.0066, yy, 0)))

static func _sling(b: ModelBuilder, pos: Vector3) -> void:
	# QD sling socket plate with a swivel ring
	b.mb("steel_dark").add_cyl(0.0062, 0.0, 0.0016, Kit.along_z(pos), 0.0004, 18)
	b.mb("steel_dark").add_cyl(0.0034, 0.0016, 0.0030, Kit.along_z(pos), 0.0004, 12)
	b.mb("steel_dark").add_torus(0.0048, 0.0010, 0.0, Kit.along_z(pos + Vector3(0, -0.0044, 0.0034)), 24, 6)

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	b.anchor_at("mount", Vector3.ZERO)
	match variant:
		"st_fixed":
			_tube(b, -0.0, -0.075)
			# A-frame polymer body swept from the tube to the toe, widening toward the butt
			var path: Array = [Vector3(-0.045, -0.002, 0), Vector3(-0.11, -0.008, 0), Vector3(-0.22, -0.022, 0), Vector3(-0.31, -0.036, 0)]
			var prof := MeshBuilder.rounded_rect(0.046, 0.040, 0.011, 5)
			var sc := func(t: float) -> Vector3: return Vector3(1.0, lerpf(0.82, 1.55, pow(t, 1.4)), lerpf(0.95, 1.02, t))
			b.mb("polymer").add_sweep(prof, MeshBuilder.path_frames(path, 7, sc), true)
			# lightening pockets and a sling hole
			for s in [-1.0, 1.0]:
				b.mb("hole").add_box(Vector3(0.075, 0.020, 0.0008), 0.008, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-6.0)), Vector3(-0.185, -0.017, s * 0.0206)))
			b.mb("hole").add_box(Vector3(0.012, 0.012, 0.05), 0.005, Transform3D(Basis.IDENTITY, Vector3(-0.29, -0.052, 0)))
			_pad(b, -0.332, -0.040, 0.118, 0.040, -5.0)
			# cheek riser, side texture and sling sockets
			b.mb("polymer").add_box(Vector3(0.120, 0.008, 0.026), 0.003, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-3.0)), Vector3(-0.19, 0.0155, 0.0)))
			for s in [-1.0, 1.0]:
				Kit.stipple(b.mb("rubber"), Vector3(-0.26, -0.030, s * 0.0206), 0.040, 0.040, 0.0032, -8.0, s < 0.0)
				_sling(b, Vector3(-0.075, 0.0, s * 0.0230) if s > 0 else Vector3(-0.075, 0.0, -0.0230))
			Kit.ticks(b.mb("mark_white"), -0.020, -0.070, 0.0188, 6, 0.0, 3)
			b.mb("steel_dark").add_cyl(0.0052, 0.0, 0.0012, Kit.along_z(Vector3(-0.31, -0.045, 0.0)), 0.0003, 16)
		"st_collapse":
			# 6-position tube with an animated sliding shell (retracts as the build fires: shows the slide)
			_tube(b, 0.0, -0.205, 0.0192)
			b.mb("alu").add_box(Vector3(0.016, 0.006, 0.020), 0.0012, Transform3D(Basis.IDENTITY, Vector3(-0.1, -0.0228, 0)))
			for i in 6:
				b.mb("hole").add_box(Vector3(0.0035, 0.0012, 0.006), 0.0006, Transform3D(Basis.IDENTITY, Vector3(-0.034 - i * 0.027, -0.0192 - 0.0004, 0)))
			b.begin_group("slider", Vector3.ZERO, {"type": "slide", "axis": Vector3(1, 0, 0), "amount": 0.05, "keys": [[0.0, 0.0], [0.4, 0.0], [0.55, 1.0], [0.85, 1.0], [1.0, 0.0]]})
			# CAD-modelled shell (tools/cad/stock.py) when its meshes are present
			if b.add_cad("st_ridge_slide"):
				b.end_group()
				return
			# shell: slides over the tube; cheek-weld ridge on top
			var path2: Array = [Vector3(-0.092, 0.0, 0), Vector3(-0.15, -0.002, 0), Vector3(-0.225, -0.006, 0), Vector3(-0.268, -0.012, 0)]
			var prof2 := MeshBuilder.rounded_rect(0.0440, 0.046, 0.0105, 5)
			var sc2 := func(t: float) -> Vector3: return Vector3(1.0, lerpf(1.0, 1.28, t), lerpf(1.0, 0.92, t))
			b.mb("polymer").add_sweep(prof2, MeshBuilder.path_frames(path2, 6, sc2), true)
			b.mb("polymer").add_box(Vector3(0.085, 0.012, 0.0272), 0.004, Transform3D(Basis.IDENTITY, Vector3(-0.185, 0.026, 0)))
			b.mb("rubber").add_box(Vector3(0.060, 0.0028, 0.0245), 0.001, Transform3D(Basis.IDENTITY, Vector3(-0.188, 0.0334, 0)))
			_pad(b, -0.2745, -0.0125, 0.072, 0.039, -6.0)
			for i in 6:
				b.mb("mark_white").add_box(Vector3(0.0016, 0.0003, 0.0030), 0.0001, Kit.radial(-0.034 - i * 0.027, 0.0, 0.0193))
			for s in [-1.0, 1.0]:
				Kit.stipple(b.mb("rubber"), Vector3(-0.22, -0.002, s * 0.0239), 0.040, 0.026, 0.0032, -5.0, s < 0.0)
			b.mb("steel_dark").add_box(Vector3(0.016, 0.004, 0.010), 0.001, Transform3D(Basis.IDENTITY, Vector3(-0.108, -0.0262, 0)))
			b.end_group()
		_:
			# st_skel: thin-wire skeleton frame on a short tube
			_tube(b, 0.0, -0.17, 0.0188)
			var circ := MeshBuilder.circle_poly(0.0042, 12)
			var top: Array = [Vector3(-0.165, 0.0, 0), Vector3(-0.21, -0.006, 0), Vector3(-0.27, -0.0185, 0), Vector3(-0.31, -0.034, 0)]
			var bot: Array = [Vector3(-0.168, -0.0232, 0), Vector3(-0.215, -0.034, 0), Vector3(-0.27, -0.048, 0), Vector3(-0.31, -0.060, 0)]
			for s in [-0.0165, 0.0165]:
				var tp: Array = []
				for v in top: tp.append(Vector3(v.x, v.y, s))
				var bt: Array = []
				for v in bot: bt.append(Vector3(v.x, v.y, s))
				b.mb("metal").add_sweep(circ, _lift(MeshBuilder.path_frames(tp, 7), s), true)
				b.mb("metal").add_sweep(circ, _lift(MeshBuilder.path_frames(bt, 7), s), true)
			# cross bridges and the butt plate
			for v in [-0.20, -0.255]:
				b.mb("metal").add_box(Vector3(0.0075, 0.0095, 0.036), 0.0025, Transform3D(Basis.IDENTITY, Vector3(v, lerpf(-0.012, -0.034, (-v - 0.165) / 0.145), 0)))
			_pad(b, -0.316, -0.030, 0.100, 0.038, -8.0)
			# rivets on the cross bridges and a sling loop at the toe
			for v in [-0.20, -0.255]:
				for s in [-1.0, 1.0]:
					b.mb("steel_bright").add_cyl(0.0016, 0.0, 0.0012, Kit.along_z(Vector3(v, lerpf(-0.012, -0.034, (-v - 0.165) / 0.145), s * 0.0186)), 0.0003, 10)
			b.mb("steel_dark").add_torus(0.0070, 0.0013, 0.0, Kit.along_z(Vector3(-0.31, -0.062, 0.0)), 24, 8)
			b.mb("steel_dark").add_box(Vector3(0.018, 0.034, 0.0045), 0.0016, Transform3D(Basis.IDENTITY, Vector3(-0.31, -0.0175, 0.0)))

# path_frames produce frames in the XY plane; shift them onto the Z offset used by each rail.
static func _lift(frames: Array, z: float) -> Array:
	return frames
