class_name MeshBuilder
extends RefCounted
## Accumulates triangle geometry and turns it into an ArrayMesh.
## Axis convention for the whole project: +X is the muzzle direction, +Y is up, Z is lateral. Units are metres.
## `q` is a quality factor (1.0 = full detail). Segment counts are scaled by it, which is how LODs are made.

var verts := PackedVector3Array()
var norms := PackedVector3Array()
var uvs := PackedVector2Array()
var idx := PackedInt32Array()
var q := 1.0

func is_empty() -> bool:
	return idx.is_empty()

func seg(n: int) -> int:
	return maxi(5, int(round(n * q)))

func steps(n: int) -> int:
	return maxi(1, int(round(n * q)))

# --- low level -------------------------------------------------------------

func _vert(p: Vector3, n: Vector3, uv: Vector2, xf: Transform3D) -> int:
	verts.append(xf * p)
	var nn := (xf.basis.inverse().transposed() * n)
	norms.append(nn.normalized() if nn.length_squared() > 1e-12 else Vector3.UP)
	uvs.append(uv)
	return verts.size() - 1

func _tri(a: int, b: int, c: int) -> void:
	var pa := verts[a]
	var pb := verts[b]
	var pc := verts[c]
	var cr := (pb - pa).cross(pc - pa)
	if cr.length_squared() < 1e-14:
		return
	# Godot front faces are clockwise: geometric normal must oppose the vertex normal.
	if cr.dot(norms[a] + norms[b] + norms[c]) > 0.0:
		idx.append_array([a, c, b])
	else:
		idx.append_array([a, b, c])

func _quad(a: int, b: int, c: int, d: int) -> void:
	_tri(a, b, c)
	_tri(a, c, d)

# --- 2D helpers ------------------------------------------------------------

static func circle_poly(r: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / n
		out.append(Vector2(cos(a), sin(a)) * r)
	return out

static func ensure_ccw(poly: PackedVector2Array) -> PackedVector2Array:
	var area := 0.0
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		area += a.x * b.y - b.x * a.y
	if area < 0.0:
		var r := PackedVector2Array()
		for i in range(poly.size() - 1, -1, -1):
			r.append(poly[i])
		return r
	return poly

## Fillets each corner of a polygon. `radii` is a float or a PackedFloat32Array (one radius per vertex).
static func rounded_poly(pts: PackedVector2Array, radii, n_steps: int = 5) -> PackedVector2Array:
	var out := PackedVector2Array()
	var cnt := pts.size()
	for i in cnt:
		var r: float = radii[i] if (radii is PackedFloat32Array or radii is Array) else float(radii)
		var v := pts[i]
		if r <= 0.00001:
			out.append(v)
			continue
		var pa := pts[(i - 1 + cnt) % cnt]
		var pb := pts[(i + 1) % cnt]
		var da := (pa - v)
		var db := (pb - v)
		var la := da.length()
		var lb := db.length()
		if la < 1e-6 or lb < 1e-6:
			out.append(v)
			continue
		var ua := da / la
		var ub := db / lb
		var ang := acos(clampf(ua.dot(ub), -1.0, 1.0))
		if ang > PI - 0.02 or ang < 0.02:
			out.append(v)
			continue
		var d := r / tan(ang * 0.5)
		d = minf(d, minf(la, lb) * 0.5)
		var a := v + ua * d
		var b := v + ub * d
		for k in range(n_steps + 1):
			var t := float(k) / n_steps
			out.append((1.0 - t) * (1.0 - t) * a + 2.0 * t * (1.0 - t) * v + t * t * b)
	return out

static func rounded_rect(w: float, h: float, r: float, n_steps: int = 5, center := Vector2.ZERO) -> PackedVector2Array:
	var hw := w * 0.5
	var hh := h * 0.5
	var pts := PackedVector2Array([
		center + Vector2(-hw, -hh), center + Vector2(hw, -hh),
		center + Vector2(hw, hh), center + Vector2(-hw, hh)])
	return rounded_poly(pts, minf(r, minf(hw, hh) * 0.99), n_steps)

func _poly_normals(poly: PackedVector2Array) -> PackedVector2Array:
	# Smooth outward normals for a CCW polygon.
	var cnt := poly.size()
	var out := PackedVector2Array()
	for i in cnt:
		var p0 := poly[(i - 1 + cnt) % cnt]
		var p1 := poly[i]
		var p2 := poly[(i + 1) % cnt]
		var e0 := (p1 - p0)
		var e1 := (p2 - p1)
		var n0 := Vector2(e0.y, -e0.x).normalized() if e0.length() > 1e-9 else Vector2.ZERO
		var n1 := Vector2(e1.y, -e1.x).normalized() if e1.length() > 1e-9 else Vector2.ZERO
		var n := (n0 + n1)
		out.append(n.normalized() if n.length() > 1e-6 else (n0 if n0 != Vector2.ZERO else n1))
	return out

static func _dedupe(poly_in: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in poly_in:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 1e-5:
			out.append(p)
	while out.size() > 1 and out[0].distance_to(out[out.size() - 1]) <= 1e-5:
		out.remove_at(out.size() - 1)
	return out

func _cap(poly_in: PackedVector2Array, z: float, nz: float, xf: Transform3D, plane: int = 0) -> void:
	var poly := _dedupe(poly_in)
	var tri := Geometry2D.triangulate_polygon(poly)
	if tri.is_empty():
		# fall back to a fan around the centroid (valid for the convex-ish silhouettes used here)
		var c := Vector2.ZERO
		for q_ in poly:
			c += q_
		c /= maxf(poly.size(), 1)
		var cb := verts.size()
		_vert(Vector3(c.x, c.y, z), Vector3(0, 0, nz), c * 10.0, xf)
		for i in poly.size():
			_vert(Vector3(poly[i].x, poly[i].y, z), Vector3(0, 0, nz), poly[i] * 10.0, xf)
		for i in poly.size():
			_tri(cb, cb + 1 + i, cb + 1 + (i + 1) % poly.size())
		return
	if tri.is_empty():
		return
	var base := verts.size()
	for p in poly:
		_vert(_to3(p, z, plane), _to3(Vector2.ZERO, nz, plane), p * 10.0, xf)
	for i in range(0, tri.size(), 3):
		_tri(base + tri[i], base + tri[i + 1], base + tri[i + 2])

static func _to3(p: Vector2, z: float, plane: int) -> Vector3:
	return Vector3(p.x, p.y, z)

# --- primitives --------------------------------------------------------------

## Revolve a (x, radius) profile around the X axis. Consecutive points with a sharp turn get hard normals.
func add_lathe(profile: PackedVector2Array, segs: int = 32, xf := Transform3D.IDENTITY, smooth_deg: float = 40.0, arc: float = TAU) -> void:
	var pts := PackedVector2Array()
	for p in profile:
		if pts.is_empty() or pts[pts.size() - 1].distance_to(p) > 1e-7:
			pts.append(p)
	var ns := pts.size() - 1
	if ns < 1:
		return
	var sn := PackedVector2Array()
	for i in ns:
		var t := pts[i + 1] - pts[i]
		sn.append(Vector2(-t.y, t.x).normalized())
	var n_seg := seg(segs)
	var cos_lim := cos(deg_to_rad(smooth_deg))
	for i in ns:
		var n_a := sn[i]
		var n_b := sn[i]
		if i > 0 and sn[i - 1].dot(sn[i]) > cos_lim:
			n_a = (sn[i - 1] + sn[i]).normalized()
		if i < ns - 1 and sn[i + 1].dot(sn[i]) > cos_lim:
			n_b = (sn[i + 1] + sn[i]).normalized()
		var ra := pts[i].y
		var rb := pts[i + 1].y
		var row_a: Array[int] = []
		var row_b: Array[int] = []
		for k in range(n_seg + 1):
			var ang := arc * float(k) / n_seg
			var c := cos(ang)
			var s := sin(ang)
			var u := float(k) / n_seg
			row_a.append(_vert(Vector3(pts[i].x, ra * c, ra * s), Vector3(n_a.x, n_a.y * c, n_a.y * s), Vector2(u, pts[i].x * 20.0), xf))
			row_b.append(_vert(Vector3(pts[i + 1].x, rb * c, rb * s), Vector3(n_b.x, n_b.y * c, n_b.y * s), Vector2(u, pts[i + 1].x * 20.0), xf))
		for k in n_seg:
			_quad(row_a[k], row_b[k], row_b[k + 1], row_a[k + 1])

## Solid cylinder along X from x0 to x1 with optional edge chamfer.
func add_cyl(r: float, x0: float, x1: float, xf := Transform3D.IDENTITY, chamfer: float = 0.0, segs: int = 32, r1: float = -1.0) -> void:
	var rr1 := r if r1 < 0.0 else r1
	var c := minf(chamfer, minf(r, rr1) * 0.9)
	var prof := PackedVector2Array()
	prof.append(Vector2(x0, 0.0))
	if c > 0.0:
		prof.append(Vector2(x0, r - c))
		prof.append(Vector2(x0 + c, r))
		prof.append(Vector2(x1 - c, rr1))
		prof.append(Vector2(x1, rr1 - c))
	else:
		prof.append(Vector2(x0, r))
		prof.append(Vector2(x1, rr1))
	prof.append(Vector2(x1, 0.0))
	add_lathe(prof, segs, xf)

## A tube (hollow cylinder) along X.
func add_tube(r_out: float, r_in: float, x0: float, x1: float, xf := Transform3D.IDENTITY, segs: int = 32, chamfer: float = 0.0) -> void:
	var c := minf(chamfer, (r_out - r_in) * 0.45)
	var prof := PackedVector2Array([Vector2(x0, r_in)])
	if c > 0.0:
		prof.append_array([Vector2(x0, r_out - c), Vector2(x0 + c, r_out), Vector2(x1 - c, r_out), Vector2(x1, r_out - c)])
	else:
		prof.append_array([Vector2(x0, r_out), Vector2(x1, r_out)])
	prof.append(Vector2(x1, r_in))
	add_lathe(prof, segs, xf)

func add_sphere(r: float, xf := Transform3D.IDENTITY, segs: int = 20) -> void:
	var prof := PackedVector2Array()
	var n := steps(segs)
	for i in range(n + 1):
		var a := PI * float(i) / n
		prof.append(Vector2(-cos(a) * r, sin(a) * r))
	add_lathe(prof, segs, xf, 90.0)

## Ring (torus) around the X axis. R is the radius of the ring, r the tube radius.
func add_torus(R: float, r: float, x: float, xf := Transform3D.IDENTITY, segs: int = 32, tube_segs: int = 10) -> void:
	var prof := PackedVector2Array()
	var n := seg(tube_segs)
	for i in range(n + 1):
		var a := TAU * float(i) / n
		prof.append(Vector2(x + cos(a) * r, R + sin(a) * r))
	add_lathe(prof, segs, xf, 90.0)

## Extrude a CCW polygon (in the XY plane) along Z, centred on z=0, with a rounded bevel on both caps.
func add_extrude(poly_in: PackedVector2Array, depth: float, bevel: float = 0.001, xf := Transform3D.IDENTITY, bevel_steps: int = 3) -> void:
	var poly := ensure_ccw(poly_in)
	var cnt := poly.size()
	if cnt < 3:
		return
	var nrm := _poly_normals(poly)
	var b := minf(bevel, depth * 0.49)
	var bs := steps(bevel_steps) if b > 0.00001 else 0
	var rings: Array = []   # each: [z, inset, n_out, n_z]
	if bs > 0:
		for k in range(bs, -1, -1):
			var th := (PI * 0.5) * float(k) / bs
			rings.append([depth * 0.5 - b + b * sin(th), b * (1.0 - cos(th)), cos(th), sin(th)])
		for k in range(0, bs + 1):
			var th2 := (PI * 0.5) * float(k) / bs
			rings.append([-(depth * 0.5 - b + b * sin(th2)), b * (1.0 - cos(th2)), cos(th2), -sin(th2)])
	else:
		rings.append([depth * 0.5, 0.0, 1.0, 0.0])
		rings.append([-depth * 0.5, 0.0, 1.0, 0.0])
	var ring_ids: Array = []
	for r in rings:
		var ids: Array[int] = []
		for i in cnt:
			var miter := 1.0
			var p0 := poly[(i - 1 + cnt) % cnt]
			var p2 := poly[(i + 1) % cnt]
			var e0 := (poly[i] - p0).normalized()
			var e1 := (p2 - poly[i]).normalized()
			var cs := clampf(e0.dot(e1), -1.0, 1.0)
			miter = clampf(1.0 / maxf(cos(acos(cs) * 0.5), 0.5), 1.0, 2.0)
			var p: Vector2 = poly[i] - nrm[i] * (float(r[1]) * miter)
			var n3 := Vector3(nrm[i].x * float(r[2]), nrm[i].y * float(r[2]), float(r[3]))
			ids.append(_vert(Vector3(p.x, p.y, float(r[0])), n3, Vector2(p.x * 10.0, p.y * 10.0), xf))
		ring_ids.append(ids)
	for k in range(ring_ids.size() - 1):
		var a: Array = ring_ids[k]
		var c: Array = ring_ids[k + 1]
		for i in cnt:
			var j := (i + 1) % cnt
			_quad(a[i], a[j], c[j], c[i])
	# caps from inset polygons
	for side in [0, ring_ids.size() - 1]:
		var capr: Array = rings[side]
		var inset: float = capr[1]
		var cap_poly := PackedVector2Array()
		for i in cnt:
			var miter2 := 1.0
			var p0b := poly[(i - 1 + cnt) % cnt]
			var p2b := poly[(i + 1) % cnt]
			var e0b := (poly[i] - p0b).normalized()
			var e1b := (p2b - poly[i]).normalized()
			miter2 = clampf(1.0 / maxf(cos(acos(clampf(e0b.dot(e1b), -1.0, 1.0)) * 0.5), 0.5), 1.0, 2.0)
			cap_poly.append(poly[i] - nrm[i] * (inset * miter2))
		_cap(cap_poly, capr[0], 1.0 if side == 0 else -1.0, xf)

## Rounded box centred on the origin: x,y in the profile plane, z depth. All edges are rounded with radius r.
func add_box(size: Vector3, r: float = 0.001, xf := Transform3D.IDENTITY) -> void:
	var rr := minf(r, minf(size.x, minf(size.y, size.z)) * 0.45)
	var poly := rounded_rect(size.x, size.y, maxf(rr, 0.0002), steps(4))
	add_extrude(poly, size.z, rr * 0.62, xf, 3)

## Sweep a closed 2D profile (CCW) along frames. Each frame maps profile (a,b) to frame * (0,a,b); X is the path direction.
func add_sweep(profile_in: PackedVector2Array, frames: Array, caps: bool = true) -> void:
	var prof := ensure_ccw(profile_in)
	var cnt := prof.size()
	var nrm := _poly_normals(prof)
	var rows: Array = []
	for f in frames:
		var xf: Transform3D = f
		var ids: Array[int] = []
		for i in cnt:
			ids.append(_vert(Vector3(0, prof[i].x, prof[i].y), Vector3(0, nrm[i].x, nrm[i].y), Vector2(float(i) / cnt, 0), xf))
		rows.append(ids)
	for k in range(rows.size() - 1):
		for i in cnt:
			var j := (i + 1) % cnt
			_quad(rows[k][i], rows[k][j], rows[k + 1][j], rows[k + 1][i])
	if caps and frames.size() > 1:
		_sweep_cap(prof, frames[0], -1.0)
		_sweep_cap(prof, frames[frames.size() - 1], 1.0)

func _sweep_cap(prof_in: PackedVector2Array, xf: Transform3D, dir: float) -> void:
	var prof := _dedupe(prof_in)
	var tri := Geometry2D.triangulate_polygon(prof)
	var base := verts.size()
	for p in prof:
		_vert(Vector3(0, p.x, p.y), Vector3(dir, 0, 0), Vector2.ZERO, xf)
	for i in range(0, tri.size(), 3):
		_tri(base + tri[i], base + tri[i + 1], base + tri[i + 2])

## Frames along a planar arc in the XY plane: centre c, radius R, angles in radians. Cross-section Y is radial, Z is lateral.
static func arc_frames(c: Vector2, R: float, a0: float, a1: float, n: int, scale_fn: Callable = Callable()) -> Array:
	var out: Array = []
	for i in range(n + 1):
		var t := float(i) / n
		var a := lerpf(a0, a1, t)
		var pos := Vector3(c.x + cos(a) * R, c.y + sin(a) * R, 0.0)
		var tangent := Vector3(-sin(a), cos(a), 0.0) * signf(a1 - a0)
		var radial := Vector3(cos(a), sin(a), 0.0)
		var basis := Basis(tangent, radial * signf(a1 - a0), Vector3(0, 0, 1))
		if scale_fn.is_valid():
			var s: Vector3 = scale_fn.call(t)
			basis = basis * Basis.from_scale(s)
		out.append(Transform3D(basis, pos))
	return out

## Frames along a straight line from p0 to p1 (XY plane), with optional scale along the way.
static func line_frames(p0: Vector3, p1: Vector3, n: int = 1, scale_fn: Callable = Callable()) -> Array:
	var out: Array = []
	var t := (p1 - p0).normalized()
	var side := Vector3(0, 0, 1)
	var up := side.cross(t).normalized()
	if up.dot(Vector3.UP) < 0.0 and absf(t.y) < 0.9:
		up = -up
	for i in range(n + 1):
		var f := float(i) / n
		var basis := Basis(t, up, t.cross(up).normalized())
		if scale_fn.is_valid():
			basis = basis * Basis.from_scale(scale_fn.call(f))
		out.append(Transform3D(basis, p0.lerp(p1, f)))
	return out

# --- output ------------------------------------------------------------------

func to_mesh(offset := Vector3.ZERO) -> ArrayMesh:
	var m := ArrayMesh.new()
	if idx.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var v := verts
	if offset != Vector3.ZERO:
		v = PackedVector3Array()
		v.resize(verts.size())
		for i in verts.size():
			v[i] = verts[i] - offset
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m

## Frames along a smooth polyline in the XY plane (Catmull-Rom subdivided). X follows the path, Y is the left normal, Z is lateral.
static func path_frames(pts: Array, subdiv: int = 6, scale_fn: Callable = Callable()) -> Array:
	var dense: Array[Vector3] = []
	var n := pts.size()
	for i in range(n - 1):
		var p0: Vector3 = pts[maxi(i - 1, 0)]
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		var p3: Vector3 = pts[mini(i + 2, n - 1)]
		for k in range(subdiv):
			var t := float(k) / subdiv
			dense.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	dense.append(pts[n - 1])
	var out: Array = []
	for i in dense.size():
		var a := dense[maxi(i - 1, 0)]
		var b := dense[mini(i + 1, dense.size() - 1)]
		var tg := (b - a).normalized()
		var nm := Vector3(-tg.y, tg.x, 0.0)
		var basis := Basis(tg, nm, Vector3(0, 0, 1))
		if scale_fn.is_valid():
			basis = basis * Basis.from_scale(scale_fn.call(float(i) / (dense.size() - 1)))
		out.append(Transform3D(basis, dense[i]))
	return out
