class_name Kit
extends RefCounted
## Shared detail helpers used by the part builders. All coordinates are metres, +X is forward.

static func at(pos: Vector3, euler_deg := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(deg_to_rad(euler_deg.x), deg_to_rad(euler_deg.y), deg_to_rad(euler_deg.z))), pos)

## Transform that turns a lathe's X axis into world +Z (pins, buttons, screw heads on the sides).
static func along_z(pos: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), pos)

## ... into +Y (vertical cylinders).
static func along_y(pos: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(90.0)), pos)

## Accessory rail comb on top of something. y is the rail base, rail rises by h.
static func rail_top(m: MeshBuilder, x0: float, x1: float, y: float, w: float = 0.0215, h: float = 0.0042, pitch: float = 0.010, rib: float = 0.0062) -> void:
	m.add_box(Vector3(x1 - x0, 0.0018, w), 0.0004, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y + 0.0009, 0)))
	var n := int((x1 - x0) / pitch)
	var start := x0 + (x1 - x0 - n * pitch) * 0.5 + pitch * 0.5
	for i in n:
		var cx := start + i * pitch
		m.add_box(Vector3(rib, h - 0.0018 + 0.0004, w), 0.0006, Transform3D(Basis.IDENTITY, Vector3(cx, y + 0.0018 + (h - 0.0018) * 0.5 - 0.0002, 0)))
	# undercut flanks
	for s in [-1.0, 1.0]:
		m.add_box(Vector3(x1 - x0, 0.0026, 0.0014), 0.0004, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, y + 0.0024, s * (w * 0.5 - 0.0004))))

## Rail comb facing a side direction (dir: +Z, -Z) or under (dir: -Y). Built by rotating the top rail.
static func rail_side(m: MeshBuilder, x0: float, x1: float, center: Vector3, dir: Vector3, w: float = 0.0215, h: float = 0.0042) -> void:
	var sub := MeshBuilder.new()
	sub.q = m.q
	rail_top(sub, x0, x1, 0.0, w, h)
	var basis := Basis.IDENTITY
	if dir.is_equal_approx(Vector3.DOWN):
		basis = Basis(Vector3.RIGHT, PI)
	elif dir.is_equal_approx(Vector3.BACK):
		basis = Basis(Vector3.RIGHT, PI * 0.5)
	elif dir.is_equal_approx(Vector3.FORWARD):
		basis = Basis(Vector3.RIGHT, -PI * 0.5)
	_append(m, sub, Transform3D(basis, Vector3(0.0, center.y, center.z)))

static func _append(dst: MeshBuilder, src: MeshBuilder, xf: Transform3D) -> void:
	var base := dst.verts.size()
	var nb := xf.basis.inverse().transposed()
	for i in src.verts.size():
		dst.verts.append(xf * src.verts[i])
		dst.norms.append((nb * src.norms[i]).normalized())
		dst.uvs.append(src.uvs[i])
	for i in src.idx:
		dst.idx.append(base + i)

static func append_mesh(dst: MeshBuilder, src: MeshBuilder, xf: Transform3D) -> void:
	_append(dst, src, xf)

## Cross pin or button seen from the side: domed head with a small shoulder.
static func pin(m: MeshBuilder, pos: Vector3, r: float, length: float = 0.04, head: bool = true) -> void:
	m.add_cyl(r, -length * 0.5, length * 0.5, along_z(pos), r * 0.18, 18)
	if head:
		for s in [-1.0, 1.0]:
			var xf := along_z(pos + Vector3(0, 0, s * length * 0.5))
			if s < 0.0:
				xf = Transform3D(xf.basis * Basis(Vector3.UP, PI), xf.origin)
			m.add_cyl(r * 1.35, 0.0, 0.0012, xf, 0.0004, 18)

## Slotted screw head lying on a surface. `dir` is the outward direction of the surface.
static func screw(m: MeshBuilder, pos: Vector3, dir: Vector3, r: float = 0.0028) -> void:
	var basis := Basis.IDENTITY
	var d := dir.normalized()
	var ax := Vector3.RIGHT.cross(d)
	if ax.length() > 0.001:
		basis = Basis(ax.normalized(), Vector3.RIGHT.angle_to(d))
	elif d.x < 0.0:
		basis = Basis(Vector3.UP, PI)
	m.add_cyl(r, 0.0, 0.0016, Transform3D(basis, pos), 0.0003, 14)
	m.add_box(Vector3(0.0006, r * 1.5, 0.0004), 0.0001, Transform3D(basis * Basis(Vector3(0, 0, 1), PI * 0.5), pos + d * 0.0016))

## Evenly spaced ring grooves on a cylinder along X (drawn as thin raised rings, reads as ribbing).
static func ribs(m: MeshBuilder, x0: float, x1: float, count: int, r: float, rib_w: float = 0.0016, rib_h: float = 0.0008, xf := Transform3D.IDENTITY) -> void:
	for i in count:
		var x := lerpf(x0, x1, (i + 0.5) / count)
		m.add_cyl(r + rib_h, x - rib_w * 0.5, x + rib_w * 0.5, xf, rib_h * 0.4, 28)

## Pocket: dark recess drawn as a very slightly raised dark pad (stand-in for a cut).
static func pocket(m: MeshBuilder, size: Vector3, xf: Transform3D, r: float = 0.002) -> void:
	m.add_box(size, r, xf)

## Transform for an item sitting on a cylinder around the X axis: at axial position x, angle `ang` (0 = up, +Z positive), radius r.
static func radial(x: float, ang_deg: float, r: float) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(ang_deg)), Vector3(x, 0, 0)) * Transform3D(Basis.IDENTITY, Vector3(0, r, 0))

## Basis that turns a profile extruded along local Z into extrusion along world +X (profile x -> world -Z, y -> up).
static func extrude_along_x(x_center: float, y: float = 0.0, z: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)), Vector3(x_center, y, z))

## Regular polygon (n sides) with optional rotation offset, radius to the corners.
static func ngon(r: float, n: int, rot_deg: float = 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := deg_to_rad(rot_deg) + TAU * float(i) / n
		out.append(Vector2(cos(a), sin(a)) * r)
	return out

## Thread-like sawtooth rings along X (visual only).
static func thread(m: MeshBuilder, x0: float, x1: float, r: float, pitch: float = 0.0012, depth: float = 0.0005, xf := Transform3D.IDENTITY) -> void:
	var prof := PackedVector2Array([Vector2(x0, 0.0)])
	var n := int((x1 - x0) / pitch)
	prof.append(Vector2(x0, r - depth))
	for i in n:
		var x := x0 + i * pitch
		prof.append(Vector2(x + pitch * 0.5, r))
		prof.append(Vector2(x + pitch, r - depth))
	prof.append(Vector2(x1, 0.0))
	m.add_lathe(prof, 20, xf, 80.0)

## Hex socket-head bolt lying on a surface whose outward direction is `dir`.
static func hex_bolt(m: MeshBuilder, pos: Vector3, dir: Vector3, r: float = 0.0026) -> void:
	var d := dir.normalized()
	var basis := Basis.IDENTITY
	var ax := Vector3.RIGHT.cross(d)
	if ax.length() > 0.001:
		basis = Basis(ax.normalized(), Vector3.RIGHT.angle_to(d))
	elif d.x < 0.0:
		basis = Basis(Vector3.UP, PI)
	var prof := PackedVector2Array([Vector2(0, r * 0.45), Vector2(0, r), Vector2(0.0018, r), Vector2(0.0018, r * 0.45)])
	m.add_lathe(prof, 6, Transform3D(basis, pos), 80.0)

## Grid of tiny raised dots (stipple/knurl) on a flat panel facing +Z (or -Z when flip). Panel centred at `centre`,
## `w` along X, `h` along Y, rotated about Z by `tilt_deg`.
static func stipple(m: MeshBuilder, centre: Vector3, w: float, h: float, pitch: float, tilt_deg: float = 0.0, flip: bool = false, dot: float = 0.0009) -> void:
	var nx := maxi(1, int(w / pitch))
	var ny := maxi(1, int(h / pitch))
	var basis := Basis(Vector3(0, 0, 1), deg_to_rad(tilt_deg))
	var face := Basis(Vector3.UP, deg_to_rad(90.0 if flip else -90.0))
	for i in nx:
		for j in ny:
			var lx := (i + 0.5 - nx * 0.5) * pitch + (pitch * 0.25 if j % 2 == 1 else -pitch * 0.25)
			var ly := (j + 0.5 - ny * 0.5) * pitch
			if absf(lx) > w * 0.5:
				continue
			m.add_cyl(dot, 0.0, 0.0006, Transform3D(basis * face, centre + basis * Vector3(lx, ly, 0.0)), 0.0001, 6)

## Longitudinal flutes (shallow dark channels) around a cylinder of radius r along X.
static func flutes(m: MeshBuilder, x0: float, x1: float, r: float, count: int, width: float = 0.0034, depth: float = 0.0006) -> void:
	for i in count:
		var ang := 360.0 * i / count + 180.0 / count
		m.add_box(Vector3(x1 - x0, depth, width), depth * 0.6, radial((x0 + x1) * 0.5, ang, r))

## Paint-filled index ticks along X on a cylinder (reads as engraved markings).
static func ticks(m: MeshBuilder, x0: float, x1: float, r: float, count: int, ang_deg: float = 0.0, long_every: int = 5) -> void:
	for i in count:
		var x := lerpf(x0, x1, float(i) / maxf(1.0, count - 1.0))
		var ln := 0.0034 if i % long_every == 0 else 0.0020
		m.add_box(Vector3(0.0005, 0.0003, ln), 0.0001, radial(x, ang_deg, r))
