class_name Draw
extends RefCounted
## Compact drawing kit for hand-designed parts (scripts/models/*.gd). Everything is given in MILLIMETRES and degrees;
## +X is the muzzle direction, +Y up, +Z the right side. It writes into a ModelBuilder, so zones, moving groups, anchors
## and LODs work as for every other part.
##
## Polygons are flat arrays of triples [x, y, corner_radius, ...]. `p()` turns one into points. A side profile lies in XY and
## is given a width along Z; `sec` takes a cross-section in ZY and runs along X; `plan` takes an XZ outline and runs along Y.

const MM := 0.001
const SMOOTH := 0.80          # cos of the largest corner angle that still shades as a curve

var b: ModelBuilder
var m: MeshBuilder
var q := 1.0
var xf := Transform3D.IDENTITY
var _zone := "alu"

func _init(builder: ModelBuilder) -> void:
	b = builder
	q = b.q
	m = b.mb("alu")
	b.anchor_at("mount", Vector3.ZERO)

# --- state -----------------------------------------------------------------

## Material zone for what follows.
func z(zone: String) -> Draw:
	_zone = zone
	m = b.mb(zone)
	return self

## Place what follows at a position (mm) with a rotation (degrees). `home()` undoes it.
func at(x: float, y: float, zz := 0.0, rx := 0.0, ry := 0.0, rz := 0.0, scale := 1.0) -> Draw:
	xf = Transform3D(Basis.from_euler(Vector3(deg_to_rad(rx), deg_to_rad(ry), deg_to_rad(rz))).scaled(Vector3.ONE * scale), Vector3(x, y, zz) * MM)
	return self

func home() -> Draw:
	xf = Transform3D.IDENTITY
	return self

## Start a moving group. `keys` is the value over a 0..1 firing cycle; `axis` the slide direction or rotation axis.
func move(group: String, kind: String, axis: Vector3, amount: float, pivot := Vector3.ZERO, keys: Array = []) -> Draw:
	var ks: Array = keys if not keys.is_empty() else [[0.0, 0.0], [0.12, 0.0], [0.38, 1.0], [0.5, 1.0], [0.85, 0.0], [1.0, 0.0]]
	b.begin_group(group, pivot * MM, {"type": kind, "axis": axis, "amount": amount * MM if kind == "slide" else amount, "keys": ks})
	m = b.mb(_zone)
	return self

## Start a piece that a fitted part replaces: `own("grip")` holds the grip panels drawn on the receiver, which go out of
## sight when a part sits in its grip slot. Ends with still().
func own(slot_id: String) -> Draw:
	return own_group("own_" + slot_id)

## Start a piece that can be moved or hidden by its name. Ends with still().
func own_group(group: String) -> Draw:
	b.begin_group(group)
	m = b.mb(_zone)
	return self

func still() -> Draw:
	b.end_group()
	m = b.mb(_zone)
	return self

## Socket for a slot of the record (without the "slot_" prefix).
func slot(slot_id: String, x: float, y: float, zz := 0.0, rx := 0.0, ry := 0.0, rz := 0.0, scale := Vector3.ONE) -> Draw:
	var bs := Basis.from_euler(Vector3(deg_to_rad(rx), deg_to_rad(ry), deg_to_rad(rz))) * Basis.from_scale(scale)
	b.anchors["slot_" + slot_id] = Transform3D(bs, Vector3(x, y, zz) * MM)
	return self

## Where the feed (magazine) of the fire unit sits on this receiver.
func unit(slot_id: String, x: float, y: float, zz := 0.0, rz := 0.0, scale := Vector3.ONE) -> Draw:
	b.anchors["unit_" + slot_id] = Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(rz)) * Basis.from_scale(scale), Vector3(x, y, zz) * MM)
	return self

## Digits that the game keeps up to date (GunReadouts); `s` is the example a part card shows. Placed like `text`.
func live(s: String, x: float, y: float, zf: float, side := 1.0, h := 3.0, zone := "mark_white") -> Draw:
	var i := 0
	while b.anchors.has("at_live_%d" % i):
		i += 1
	var turned := Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
	b.anchors["at_live_%d" % i] = Transform3D(xf.basis.orthonormalized() * turned * Basis.from_scale(Vector3.ONE * h * MM), xf * (Vector3(x, y, (zf + 0.14) * side) * MM))
	b.begin_group("live_%d" % i)
	text(s, x, y, zf, side, h, zone)
	b.end_group()
	m = b.mb(_zone)
	return self

## A named point of the part that faces +X here, as large as `r` (mm): a lens that light comes out of. See GunLights.
func lens(kind: String, x: float, y: float, zz := 0.0, r := 3.0) -> Draw:
	var i := 0
	while b.anchors.has("%s_%d" % [kind, i]):
		i += 1
	b.anchors["%s_%d" % [kind, i]] = Transform3D(xf.basis.orthonormalized() * Basis.from_scale(Vector3.ONE * r * MM), xf * (Vector3(x, y, zz) * MM))
	return self

# --- polygons ----------------------------------------------------------------

func p(a: Array) -> PackedVector2Array:
	var n := a.size() / 3
	var out := PackedVector2Array()
	for i in n:
		var v := Vector2(a[i * 3], a[i * 3 + 1])
		var r: float = a[i * 3 + 2]
		if r <= 0.01:
			out.append(v)
			continue
		var j := (i - 1 + n) % n
		var k := (i + 1) % n
		var da := Vector2(a[j * 3], a[j * 3 + 1]) - v
		var db := Vector2(a[k * 3], a[k * 3 + 1]) - v
		var la := da.length()
		var lb := db.length()
		if la < 0.001 or lb < 0.001:
			out.append(v)
			continue
		var ua := da / la
		var ub := db / lb
		var ang := acos(clampf(ua.dot(ub), -1.0, 1.0))
		if ang > PI - 0.03 or ang < 0.02:
			out.append(v)
			continue
		var d := minf(r / tan(ang * 0.5), minf(la, lb) * 0.499)
		var rr := d * tan(ang * 0.5)
		var c := v + (ua + ub).normalized() * (rr / sin(ang * 0.5))
		var s0 := v + ua * d
		var s1 := v + ub * d
		var a0 := (s0 - c).angle()
		var sweep := wrapf((s1 - c).angle() - a0, -PI, PI)
		var st := 1 if rr < 0.6 else maxi(1, int(ceil(absf(sweep) / 0.42 * lerpf(0.4, 1.0, q) * clampf(rr / 6.0, 0.6, 1.8))))
		for t in st + 1:
			var th := a0 + sweep * float(t) / st
			out.append(c + Vector2(cos(th), sin(th)) * rr)
	return MeshBuilder.ensure_ccw(out)

static func rect(x0: float, x1: float, y0: float, y1: float, r := 0.0) -> Array:
	return [x0, y0, r, x1, y0, r, x1, y1, r, x0, y1, r]

## Long hole or groove centred at (cx, cy), `ln` long, `w` wide, turned by `ang`.
static func oblong(cx: float, cy: float, ln: float, w: float, ang := 0.0, r := -1.0) -> Array:
	var u := Vector2.from_angle(deg_to_rad(ang))
	var v := Vector2(-u.y, u.x)
	var rr := w * 0.499 if r < 0.0 else r
	var out := []
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var pt := Vector2(cx, cy) + u * s.x * ln * 0.5 + v * s.y * w * 0.5
		out.append_array([pt.x, pt.y, rr])
	return out

static func gon(cx: float, cy: float, r: float, n: int, rot := 0.0, round := 0.0) -> Array:
	var out := []
	for i in n:
		var a := deg_to_rad(rot) + TAU * i / n
		out.append_array([cx + cos(a) * r, cy + sin(a) * r, round])
	return out

## Part of a ring from angle a0 to a1 (0 = first axis, 90 = second), wall from ri to ro.
static func arc(cx: float, cy: float, ro: float, ri: float, a0: float, a1: float, n := 20) -> Array:
	var o := []
	for i in n + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / n))
		o.append_array([cx + cos(a) * ro, cy + sin(a) * ro, 0])
	for i in n + 1:
		var a := deg_to_rad(lerpf(a1, a0, float(i) / n))
		o.append_array([cx + cos(a) * ri, cy + sin(a) * ri, 0])
	return o

func circ(cx: float, cy: float, r: float, n := 16) -> Array:
	return gon(cx, cy, r, maxi(6, int(n * lerpf(0.5, 1.0, q))))

## Row of slanted grooves (slide serrations, cooling cuts), as a list of pocket outlines.
static func grooves(x0: float, x1: float, n: int, y0: float, y1: float, w: float, slant := 0.0, r := 0.3) -> Array:
	var out := []
	for i in n:
		var x := lerpf(x0, x1, (i + 0.5) / n)
		out.append([x - w * 0.5, y0, r, x + w * 0.5, y0, r, x + w * 0.5 + slant, y1, r, x - w * 0.5 + slant, y1, r])
	return out

# --- low level -----------------------------------------------------------------

func _v(pos: Vector3, n: Vector3) -> int:
	m.verts.append(xf * (pos * MM))
	m.norms.append((xf.basis * n).normalized())
	m.uvs.append(Vector2.ZERO)
	return m.verts.size() - 1

func _t(i: int, j: int, k: int) -> void:
	var pa := m.verts[i]
	var cr := (m.verts[j] - pa).cross(m.verts[k] - pa)
	if cr.length_squared() < 1e-20:
		return
	if cr.dot(m.norms[i] + m.norms[j] + m.norms[k]) > 0.0:
		m.idx.append(i); m.idx.append(k); m.idx.append(j)
	else:
		m.idx.append(i); m.idx.append(j); m.idx.append(k)

func _q4(i: int, j: int, k: int, l: int) -> void:
	_t(i, j, k)
	_t(i, k, l)

static func _ax(axis: String, a: float, bb: float, c: float) -> Vector3:
	match axis:
		"x": return Vector3(c, bb, a)
		"y": return Vector3(a, c, bb)
	return Vector3(a, bb, c)

static func _norms(poly: PackedVector2Array) -> Array:
	# two normals per edge (start, end): shared across shallow corners, split at sharp ones
	var n := poly.size()
	var e := PackedVector2Array()
	for i in n:
		var d := poly[(i + 1) % n] - poly[i]
		e.append(Vector2(d.y, -d.x).normalized())
	var s := PackedVector2Array()
	var t := PackedVector2Array()
	for i in n:
		var pr := e[(i - 1 + n) % n]
		var nx := e[(i + 1) % n]
		s.append((pr + e[i]).normalized() if pr.dot(e[i]) > SMOOTH else e[i])
		t.append((nx + e[i]).normalized() if nx.dot(e[i]) > SMOOTH else e[i])
	return [s, t, e]

static func _inset(poly: PackedVector2Array, e: PackedVector2Array, d: float) -> PackedVector2Array:
	var n := poly.size()
	var out := PackedVector2Array()
	for i in n:
		var a := e[(i - 1 + n) % n]
		var c := e[i]
		var h := a + c
		var l := h.length_squared()
		out.append(poly[i] - (h * (2.0 / l) if l > 0.5 else c) * d)
	return out

## Triangulated pieces of a polygon with holes: Array of [points, indices].
static func _tess(poly: PackedVector2Array, holes: Array) -> Array:
	var out := []
	var parts: Array = [poly]
	if not holes.is_empty():
		var bb := _bounds(poly)
		var cuts := []
		var hb := []
		for h in holes:
			var r := _bounds(h)
			hb.append(r)
			cuts.append(r.position.x + r.size.x * 0.5)
		cuts.sort()
		var xs := [bb.position.x - 1.0]
		for c in cuts:
			if c - xs[xs.size() - 1] > 0.02:
				xs.append(c)
		xs.append(bb.end.x + 1.0)
		parts = []
		for i in xs.size() - 1:
			var slab := PackedVector2Array([Vector2(xs[i], bb.position.y - 1), Vector2(xs[i + 1], bb.position.y - 1), Vector2(xs[i + 1], bb.end.y + 1), Vector2(xs[i], bb.end.y + 1)])
			var cur: Array = Geometry2D.intersect_polygons(poly, slab)
			for k in holes.size():
				if hb[k].end.x <= xs[i] or hb[k].position.x >= xs[i + 1]:
					continue
				var nxt := []
				for c in cur:
					nxt.append_array(Geometry2D.clip_polygons(c, holes[k]))
				cur = nxt
			parts.append_array(cur)
	for c in parts:
		var tri := Geometry2D.triangulate_polygon(c)
		if tri.is_empty():
			tri = Geometry2D.triangulate_polygon(MeshBuilder._dedupe(c))
			if tri.is_empty() and c.size() >= 3:
				tri = _tri_stubborn(c)
		out.append([c, tri])
	return out

## Outlines with several points on one line can defeat the triangulator: nudge them a hair, then keep only inside triangles.
static func _tri_stubborn(c: PackedVector2Array) -> PackedInt32Array:
	for k in 6:
		var p := PackedVector2Array()
		for i in c.size():
			p.append(c[i] + Vector2(sin(i * 12.9 + k * 3.1), cos(i * 7.7 + k * 5.3)) * 0.002 * (k + 1))
		var tri := Geometry2D.triangulate_polygon(p)
		if not tri.is_empty():
			return tri
	var all := Geometry2D.triangulate_delaunay(c)
	var out := PackedInt32Array()
	for i in range(0, all.size(), 3):
		if Geometry2D.is_point_in_polygon((c[all[i]] + c[all[i + 1]] + c[all[i + 2]]) / 3.0, c):
			out.append_array([all[i], all[i + 1], all[i + 2]])
	return out

static func _bounds(poly: PackedVector2Array) -> Rect2:
	var r := Rect2(poly[0], Vector2.ZERO)
	for v in poly:
		r = r.expand(v)
	return r

func _face(poly: PackedVector2Array, holes: Array, c: float, dir: float, axis: String) -> void:
	var nn := _ax(axis, 0, 0, dir)
	for piece in _tess(poly, holes):
		var pts: PackedVector2Array = piece[0]
		var tri: PackedInt32Array = piece[1]
		var base := m.verts.size()
		for v in pts:
			_v(_ax(axis, v.x, v.y, c), nn)
		for i in range(0, tri.size(), 3):
			_t(base + tri[i], base + tri[i + 1], base + tri[i + 2])

func _walls(poly: PackedVector2Array, ns: Array, c0: float, c1: float, axis: String, sgn := 1.0) -> void:
	var n := poly.size()
	for i in n:
		var j := (i + 1) % n
		var na := _ax(axis, ns[0][i].x * sgn, ns[0][i].y * sgn, 0)
		var nb := _ax(axis, ns[1][i].x * sgn, ns[1][i].y * sgn, 0)
		_q4(_v(_ax(axis, poly[i].x, poly[i].y, c0), na), _v(_ax(axis, poly[j].x, poly[j].y, c0), nb),
			_v(_ax(axis, poly[j].x, poly[j].y, c1), nb), _v(_ax(axis, poly[i].x, poly[i].y, c1), na))

func _bevel(poly: PackedVector2Array, inn: PackedVector2Array, ns: Array, c0: float, c1: float, dir: float, axis: String) -> void:
	# one strip whose normals run from the wall to the face, so it shades as a rounded edge
	var n := poly.size()
	var up := _ax(axis, 0, 0, dir)
	for i in n:
		var j := (i + 1) % n
		var na := _ax(axis, ns[0][i].x, ns[0][i].y, 0)
		var nb := _ax(axis, ns[1][i].x, ns[1][i].y, 0)
		_q4(_v(_ax(axis, poly[i].x, poly[i].y, c0), na), _v(_ax(axis, poly[j].x, poly[j].y, c0), nb),
			_v(_ax(axis, inn[j].x, inn[j].y, c1), (up + nb * 0.25).normalized()), _v(_ax(axis, inn[i].x, inn[i].y, c1), (up + na * 0.25).normalized()))

func _polys(list: Array) -> Array:
	var out := []
	for h in list:
		out.append(h if h is PackedVector2Array else p(h[0] if h[0] is Array else h))
	return out

func _pockets(list: Array, depth: float, zone: String) -> Array:
	# a pocket is an outline, or [outline, depth, floor zone]
	var out := []
	var ps := _polys(list)
	for i in list.size():
		if q < 0.3 and _bounds(ps[i]).get_area() < 60.0:
			continue
		var own: bool = not (list[i] is PackedVector2Array) and list[i][0] is Array
		out.append([ps[i], list[i][1] if own else depth, list[i][2] if own and list[i].size() > 2 else zone])
	return out

# --- solids ----------------------------------------------------------------------

## Profile given thickness from c0 to c1 along `axis`. `ch` is the edge break on both faces. `through` are holes all the way,
## `hi` and `lo` are pockets `depth` deep in the c1 and c0 faces; their floors take the zone `floor_zone` when given.
func solid(profile, c0: float, c1: float, ch := 0.6, through: Array = [], hi: Array = [], lo: Array = [], depth := 1.2, floor_zone := "", axis := "z") -> Draw:
	var poly: PackedVector2Array = profile if profile is PackedVector2Array else p(profile)
	var ns := _norms(poly)
	var c := minf(ch, absf(c1 - c0) * 0.45)
	if q < 0.3:
		c = 0.0 if c < 1.0 else c
	var inn := _inset(poly, ns[2], c) if c > 0.0 else poly
	var th := _polys(through)
	var pkh := _pockets(hi, depth, floor_zone)
	var pkl := _pockets(lo, depth, floor_zone)
	var ph := pkh.map(func(k): return k[0])
	var pl := pkl.map(func(k): return k[0])
	_walls(poly, ns, c0 + c, c1 - c, axis)
	if c > 0.0:
		_bevel(poly, inn, ns, c1 - c, c1, 1.0, axis)
		_bevel(poly, inn, ns, c0 + c, c0, -1.0, axis)
	_face(inn, th + ph, c1, 1.0, axis)
	_face(inn, th + pl, c0, -1.0, axis)
	for h in th:
		_walls(h, _norms(h), c0, c1, axis, -1.0)
	var keep := m
	for k in pkh:
		m = keep
		_walls(k[0], _norms(k[0]), c1 - k[1], c1, axis, -1.0)
		if k[2] != "":
			m = b.mb(k[2])
		_face(k[0], [], c1 - k[1], 1.0, axis)
	for k in pkl:
		m = keep
		_walls(k[0], _norms(k[0]), c0, c0 + k[1], axis, -1.0)
		if k[2] != "":
			m = b.mb(k[2])
		_face(k[0], [], c0 + k[1], -1.0, axis)
	m = keep
	return self

## Side profile, centred on the gun, `w` wide. Pockets are cut into both sides unless `left` is given.
func body(profile, w: float, ch := 0.6, pockets: Array = [], depth := 1.2, floor_zone := "", through: Array = [], left = null) -> Draw:
	return solid(profile, -w * 0.5, w * 0.5, ch, through, pockets, pockets if left == null else left, depth, floor_zone)

## The same plate on both sides of the gun: z0..z1 is given for the right side, `pockets` go in the outer faces.
func side2(profile, z0: float, z1: float, ch := 0.6, pockets: Array = [], depth := 0.8, floor_zone := "", through: Array = []) -> Draw:
	solid(profile, z0, z1, ch, through, pockets, [], depth, floor_zone)
	return solid(profile, -z1, -z0, ch, through, [], pockets, depth, floor_zone)

## Cross-section (z, y) run along X from x0 to x1.
func sec(profile, x0: float, x1: float, ch := 0.5, holes: Array = []) -> Draw:
	return solid(profile, x0, x1, ch, holes, [], [], 1.0, "", "x")

## Outline seen from above (x, z) run from y0 up to y1. `pockets` are cut into the top.
func plan(profile, y0: float, y1: float, ch := 0.5, holes: Array = [], pockets: Array = [], depth := 1.0, floor_zone := "") -> Draw:
	return solid(profile, y0, y1, ch, holes, pockets, [], depth, floor_zone, "y")

func box(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, ch := 0.5) -> Draw:
	var c := minf(ch, minf(x1 - x0, y1 - y0) * 0.4)
	return solid(rect(x0, x1, y0, y1, minf(c, 0.59) if c < 0.6 else c), z0, z1, minf(c, (z1 - z0) * 0.4))

## The same box on both sides of the gun (z0..z1 given for the right side).
func box2(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, ch := 0.5) -> Draw:
	box(x0, x1, y0, y1, z0, z1, ch)
	return box(x0, x1, y0, y1, -z1, -z0, ch)

## Flat dark patch lying on a side face (side +1 right, -1 left).
func patch(profile, zf: float, side: float, t := 0.15) -> Draw:
	_face(p(profile), [], zf * side + t * side, side, "z")
	return self

# --- round things -------------------------------------------------------------------

func _lathe(prof: Array, base: Transform3D, segs: int, smooth := 35.0) -> void:
	var pts := PackedVector2Array()
	for i in prof.size() / 2:
		pts.append(Vector2(prof[i * 2], prof[i * 2 + 1]) * MM)
	m.add_lathe(pts, segs, xf * base, smooth)

## Turned shape around a line parallel to X through (y, z). Profile is flat pairs [x, radius, ...].
func turn(prof: Array, y := 0.0, zz := 0.0, segs := 28, smooth := 35.0) -> Draw:
	_lathe(prof, Transform3D(Basis.IDENTITY, Vector3(0, y, zz) * MM), segs, smooth)
	return self

static func _cyl_prof(a: float, bb: float, r: float, ch: float) -> Array:
	if ch <= 0.0:
		return [a, 0.0, a, r, bb, r, bb, 0.0]
	return [a, 0.0, a, r - ch, a + ch, r, bb - ch, r, bb, r - ch, bb, 0.0]

func _sg(r: float) -> int:
	return clampi(int(10 + r * 1.6), 12, 36)

func cx(x0: float, x1: float, r: float, y := 0.0, zz := 0.0, ch := 0.4) -> Draw:
	return turn(_cyl_prof(x0, x1, r, ch), y, zz, _sg(r))

func cz(x: float, y: float, z0: float, z1: float, r: float, ch := 0.4) -> Draw:
	_lathe(_cyl_prof(z0, z1, r, ch), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, y, 0) * MM), _sg(r))
	return self

func cy(x: float, zz: float, y0: float, y1: float, r: float, ch := 0.4) -> Draw:
	_lathe(_cyl_prof(y0, y1, r, ch), Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(x, 0, zz) * MM), _sg(r))
	return self

## Turned shape around a line parallel to Z or Y.
func turn_z(prof: Array, x: float, y: float, segs := 24) -> Draw:
	_lathe(prof, Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, y, 0) * MM), segs)
	return self

func turn_y(prof: Array, x: float, zz: float, segs := 24) -> Draw:
	_lathe(prof, Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(x, 0, zz) * MM), segs)
	return self

func rod(a: Vector3, c: Vector3, r: float, ch := 0.3) -> Draw:
	var d := c - a
	var u := d.normalized()
	var s := (Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).cross(u).normalized()
	_lathe(_cyl_prof(0.0, d.length(), r, ch), Transform3D(Basis(u, s, u.cross(s)), a * MM), _sg(r))
	return self

func tube(x0: float, x1: float, ro: float, ri: float, y := 0.0, zz := 0.0, ch := 0.3) -> Draw:
	return turn([x0, ri, x0, ro - ch, x0 + ch, ro, x1 - ch, ro, x1, ro - ch, x1, ri, x0, ri], y, zz, _sg(ro))

func ball(x: float, y: float, zz: float, r: float) -> Draw:
	m.add_sphere(r * MM, xf * Transform3D(Basis.IDENTITY, Vector3(x, y, zz) * MM), 14)
	return self

## Knurled or toothed wheel. axis "x", "y" or "z"; centre given in the other two axes (x: y,z / y: x,z / z: x,y).
func knurl(axis: String, u: float, v: float, a0: float, a1: float, r: float, teeth := 24, deep := 0.6, ch := 0.5) -> Draw:
	var n := maxi(8, int(teeth * lerpf(0.4, 1.0, q)))
	var poly := PackedVector2Array()
	var c := Vector2(v, u) if axis == "x" else Vector2(u, v)
	for i in n:
		for k in 2:
			var a := TAU * (i + k * 0.5) / n
			poly.append(c + Vector2(cos(a), sin(a)) * (r if k == 0 else r - deep))
	return solid(poly, a0, a1, ch, [], [], [], 1.0, "", axis)

# --- hollow and swept shapes ----------------------------------------------------------

## Window for `shell`, centred at x and at angle `ang` around the section (0 = right side, 90 = top).
func win(x: float, ang: float, ln: float, w: float, r := -1.0, slant := 0.0) -> Dictionary:
	return {"x": x, "ang": ang, "poly": oblong(0, 0, ln, w, slant, r)}

func win_poly(x: float, ang: float, poly: Array) -> Dictionary:
	return {"x": x, "ang": ang, "poly": poly}

## Hollow skin along X: cross-section (z, y), wall `t`, with windows cut right through it.
func shell(section, x0: float, x1: float, t: float, windows: Array = [], y := 0.0, zz := 0.0) -> Draw:
	var poly: PackedVector2Array = section if section is PackedVector2Array else p(section)
	var n := poly.size()
	var ns := _norms(poly)
	var inn := _inset(poly, ns[2], t)
	var s := PackedFloat32Array([0.0])
	for i in n:
		s.append(s[i] + poly[i].distance_to(poly[(i + 1) % n]))
	var total := s[n]
	var c := Vector2.ZERO
	for v in poly:
		c += v
	c /= n
	var wins := []
	for w in windows:
		var sc := _s_at(poly, s, c, w["ang"])
		var pw := p(w["poly"])
		for wrap_off in [0.0, -total, total]:
			var mv := PackedVector2Array()
			for v in pw:
				mv.append(v + Vector2(w["x"], sc + wrap_off))
			var bb := _bounds(mv)
			if bb.end.y > 0.0 and bb.position.y < total:
				wins.append([mv, bb])
	var off := Vector3(0, y, zz)
	for i in n:
		var j := (i + 1) % n
		var ln := s[i + 1] - s[i]
		if ln < 0.001:
			continue
		var band := PackedVector2Array([Vector2(x0, s[i]), Vector2(x1, s[i]), Vector2(x1, s[i + 1]), Vector2(x0, s[i + 1])])
		var hs := []
		for w in wins:
			if w[1].end.y > s[i] and w[1].position.y < s[i + 1]:
				hs.append(w[0])
		for piece in _tess(band, hs):
			var pts: PackedVector2Array = piece[0]
			var tri: PackedInt32Array = piece[1]
			var bo := m.verts.size()
			for v in pts:
				var f := clampf((v.y - s[i]) / ln, 0, 1)
				var o := poly[i].lerp(poly[j], f)
				var nn: Vector2 = (ns[0][i] as Vector2).lerp(ns[1][i], f)
				_v(Vector3(v.x, o.y, o.x) + off, Vector3(0, nn.y, nn.x))
			var bi := m.verts.size()
			for v in pts:
				var f := clampf((v.y - s[i]) / ln, 0, 1)
				var o := inn[i].lerp(inn[j], f)
				var nn: Vector2 = (ns[0][i] as Vector2).lerp(ns[1][i], f)
				_v(Vector3(v.x, o.y, o.x) + off, Vector3(0, -nn.y, -nn.x))
			for k in range(0, tri.size(), 3):
				_t(bo + tri[k], bo + tri[k + 1], bo + tri[k + 2])
				_t(bi + tri[k], bi + tri[k + 1], bi + tri[k + 2])
		for e in [[x0, -1.0], [x1, 1.0]]:
			var nx := Vector3(e[1], 0, 0)
			_q4(_v(Vector3(e[0], poly[i].y, poly[i].x) + off, nx), _v(Vector3(e[0], poly[j].y, poly[j].x) + off, nx),
				_v(Vector3(e[0], inn[j].y, inn[j].x) + off, nx), _v(Vector3(e[0], inn[i].y, inn[i].x) + off, nx))
	if q > 0.3:
		for w in wins:
			_win_walls(w[0], poly, inn, s, off)
	return self

static func _s_at(poly: PackedVector2Array, s: PackedFloat32Array, c: Vector2, ang: float) -> float:
	var dir := Vector2.from_angle(deg_to_rad(ang))
	for i in poly.size():
		var a := poly[i] - c
		var e := poly[(i + 1) % poly.size()] - poly[i]
		var den := dir.cross(e)
		if absf(den) < 1e-9:
			continue
		var t := a.cross(e) / den
		var u := a.cross(dir) / den
		if t > 0.0 and u >= -1e-6 and u <= 1.0 + 1e-6:
			return s[i] + u * e.length()
	return 0.0

func _win_walls(w: PackedVector2Array, poly: PackedVector2Array, inn: PackedVector2Array, s: PackedFloat32Array, off: Vector3) -> void:
	var total := s[s.size() - 1]
	var n := w.size()
	for i in n:
		var a := w[i]
		var e := w[(i + 1) % n] - a
		var steps := maxi(1, int(absf(e.y) / 4.0))
		for k in steps:
			var va := a + e * (float(k) / steps)
			var vb := a + e * (float(k + 1) / steps)
			var oa := _on(poly, inn, s, va, total)
			var ob := _on(poly, inn, s, vb, total)
			var pa: Vector3 = oa[0]
			var nn: Vector3 = ((ob[0] as Vector3) - pa).cross((oa[1] as Vector3) - pa).normalized()
			var ctr := _bounds(w).get_center()
			var oc: Array = _on(poly, inn, s, ctr, total)
			if nn.dot((oc[0] as Vector3) - pa) < 0.0:
				nn = -nn
			_q4(_v(pa + off, nn), _v(ob[0] + off, nn), _v(ob[1] + off, nn), _v(oa[1] + off, nn))

static func _on(poly: PackedVector2Array, inn: PackedVector2Array, s: PackedFloat32Array, v: Vector2, total: float) -> Array:
	var y := fposmod(v.y, total)
	var i := clampi(s.bsearch(y, false) - 1, 0, poly.size() - 1)
	var j := (i + 1) % poly.size()
	var f := clampf((y - s[i]) / maxf(s[i + 1] - s[i], 1e-6), 0, 1)
	var o := poly[i].lerp(poly[j], f)
	var k := inn[i].lerp(inn[j], f)
	return [Vector3(v.x, o.y, o.x), Vector3(v.x, k.y, k.x)]

## Soft shape through stations [x, y, dir_deg, half_height, half_width, squareness]. The section stands across the direction
## of travel; squareness 2 is an ellipse, 4 and up is boxy. `ends` rounds off the first and last station by that many mm.
func loft(st: Array, ends := 2.0, sub := 4, segs := 28) -> Draw:
	var a0 := deg_to_rad(st[0][2])
	if st.size() > 1 and (st[1][0] - st[0][0]) * cos(a0) + (st[1][1] - st[0][1]) * sin(a0) < 0.0:
		st = st.duplicate()                # listed back to front: walk it forwards so the ends close the right way
		st.reverse()
	var nseg := maxi(8, int(segs * lerpf(0.45, 1.0, q)))
	var ns := maxi(1, int(round(sub * lerpf(0.35, 1.0, q))))
	var rows := []
	var cnt := st.size()
	for i in cnt - 1:
		for k in ns:
			rows.append(_cat(st[maxi(i - 1, 0)], st[i], st[i + 1], st[mini(i + 2, cnt - 1)], float(k) / ns))
	rows.append(st[cnt - 1])
	if ends > 0.0:
		var pre := []
		var post := []
		for a in [0.0, 0.35, 0.7]:
			var ins: float = ends * (1.0 - sqrt(1.0 - pow(1.0 - a, 2)))
			pre.append(_shrunk(rows[0], -ends * (1.0 - a), ins))
			post.push_front(_shrunk(rows[rows.size() - 1], ends * (1.0 - a), ins))
		rows = pre + rows + post
	var grid := []
	for r in rows:
		var ring := PackedVector3Array()
		var dir := deg_to_rad(r[2])
		var up := Vector3(-sin(dir), cos(dir), 0)
		var ex: float = 2.0 / maxf(r[5], 0.5)
		for k in nseg:
			var a := TAU * k / nseg
			var ca := cos(a)
			var sa := sin(a)
			ring.append(Vector3(r[0], r[1], 0) + up * (signf(sa) * pow(absf(sa), ex) * float(r[3])) + Vector3(0, 0, signf(ca) * pow(absf(ca), ex) * float(r[4])))
		grid.append(ring)
	_skin = [grid, rows]
	var nr := grid.size()
	var base := m.verts.size()
	for i in nr:
		var pr: PackedVector3Array = grid[maxi(i - 1, 0)]
		var nx: PackedVector3Array = grid[mini(i + 1, nr - 1)]
		var g: PackedVector3Array = grid[i]
		for k in nseg:
			var nn := (nx[k] - pr[k]).cross(g[(k + 1) % nseg] - g[(k - 1 + nseg) % nseg])
			var ctr := Vector3(rows[i][0], rows[i][1], 0)
			nn = nn.normalized()
			if nn.dot(g[k] - ctr) < 0.0:
				nn = -nn
			_v(g[k], nn if nn != Vector3.ZERO else Vector3.UP)
	for i in nr - 1:
		for k in nseg:
			var k2 := (k + 1) % nseg
			_q4(base + i * nseg + k, base + i * nseg + k2, base + (i + 1) * nseg + k2, base + (i + 1) * nseg + k)
	for e in [[0, -1.0], [nr - 1, 1.0]]:
		var r: Array = rows[e[0]]
		var dn := Vector3(cos(deg_to_rad(r[2])), sin(deg_to_rad(r[2])), 0) * float(e[1])
		if e[0] == 0 and Vector3(rows[1][0] - r[0], rows[1][1] - r[1], 0).dot(dn) > 0.0:
			dn = -dn
		var c := _v(Vector3(r[0], r[1], 0), dn)
		var g: PackedVector3Array = grid[e[0]]
		var ids := []
		for v in g:
			ids.append(_v(v, dn))
		for k in nseg:
			_t(c, ids[k], ids[(k + 1) % nseg])
	return self

var _skin: Array = []

## Checkering that hugs the last `loft`: from fraction u0 to u1 along it, `spread` degrees up and down from each flank.
func skin_checker(u0: float, u1: float, spread := 45.0, pitch := 2.6, tall := 0.6) -> Draw:
	if q < 0.9 or _skin.is_empty():
		return self
	var grid: Array = _skin[0]
	var rows: Array = _skin[1]
	var nr := grid.size()
	var ln := 0.0
	for i in nr - 1:
		ln += Vector2(rows[i][0], rows[i][1]).distance_to(Vector2(rows[i + 1][0], rows[i + 1][1]))
	var nu := maxi(1, int(ln * (u1 - u0) / pitch))
	var hgt: float = rows[nr / 2][3]
	var na := maxi(1, int(hgt * deg_to_rad(spread) * 2.0 / pitch))
	for side in [0.0, PI]:
		for i in nu:
			for j in na:
				var u := lerpf(u0, u1, (i + 0.5) / nu)
				var a: float = side + deg_to_rad(lerpf(-spread, spread, (j + (0.25 if i % 2 else 0.75)) / na))
				var h := 0.48 / nu * (u1 - u0)
				var w := deg_to_rad(spread) / na * 0.96
				var c := _skin_at(u, a)
				var cr := [_skin_at(u - h, a), _skin_at(u, a + w), _skin_at(u + h, a), _skin_at(u, a - w)]
				var up: Vector3 = ((cr[1] as Vector3) - (cr[3] as Vector3)).cross((cr[2] as Vector3) - (cr[0] as Vector3)).normalized()
				if up.z * (1.0 if side == 0.0 else -1.0) < 0.0:
					up = -up
				var tip: Vector3 = c + up * tall
				for k in 4:
					var pa: Vector3 = cr[k]
					var pb: Vector3 = cr[(k + 1) % 4]
					var nn := (pb - pa).cross(tip - pa).normalized()
					if nn.dot(up) < 0.0:
						nn = -nn
					_t(_v(pa, nn), _v(pb, nn), _v(tip, nn))
	return self

func _skin_at(u: float, a: float) -> Vector3:
	var grid: Array = _skin[0]
	var f := clampf(u, 0.0, 1.0) * (grid.size() - 1)
	var i := mini(int(f), grid.size() - 2)
	var n: int = (grid[0] as PackedVector3Array).size()
	var g := fposmod(a / TAU, 1.0) * n
	var k := int(g) % n
	var fa := g - floorf(g)
	var p0: Vector3 = (grid[i][k] as Vector3).lerp(grid[i][(k + 1) % n], fa)
	var p1: Vector3 = (grid[i + 1][k] as Vector3).lerp(grid[i + 1][(k + 1) % n], fa)
	return p0.lerp(p1, f - i)

static func _cat(a: Array, c: Array, d: Array, e: Array, t: float) -> Array:
	var out := []
	for i in 6:
		var lo := minf(c[i], d[i])
		var hi := maxf(c[i], d[i])
		var v: float = 0.5 * (2.0 * c[i] + (d[i] - a[i]) * t + (2.0 * a[i] - 5.0 * c[i] + 4.0 * d[i] - e[i]) * t * t + (3.0 * c[i] - a[i] - 3.0 * d[i] + e[i]) * t * t * t)
		out.append(clampf(v, lo - (hi - lo) * 0.15, hi + (hi - lo) * 0.15))
	return out

static func _shrunk(r: Array, along: float, ins: float) -> Array:
	var d := deg_to_rad(r[2])
	return [r[0] + cos(d) * along, r[1] + sin(d) * along, r[2], maxf(r[3] - ins, 0.2), maxf(r[4] - ins, 0.2), r[5]]

## Flat strap (trigger guard, lever, clip) `w` wide across the gun and `t` thick along a side-view path [x, y, ...].
func strap(path: Array, w: float, t: float, sub := 5, round := 0.35) -> Draw:
	var pts := []
	for i in path.size() / 2:
		var v := Vector3(path[i * 2], path[i * 2 + 1], 0) * MM
		if pts.is_empty() or v.distance_to(pts[pts.size() - 1]) > 1e-5:
			pts.append(v)
	var prof := MeshBuilder.rounded_rect(t * MM, w * MM, minf(t, w) * round * MM, 2 if q > 0.3 else 1)
	var fr := MeshBuilder.path_frames(pts, maxi(1, int(round(sub * lerpf(0.4, 1.0, q)))))
	var out := []
	for f in fr:
		out.append(xf * f)
	m.add_sweep(prof, out)
	return self

## Round wire or hose through 3D points.
func wire(path: Array, r: float, sub := 5, segs := 10) -> Draw:
	var pts := []
	var n := path.size()
	var ns := maxi(1, int(round(sub * lerpf(0.4, 1.0, q))))
	for i in n - 1:
		var a: Vector3 = path[maxi(i - 1, 0)]
		var c: Vector3 = path[i]
		var d: Vector3 = path[i + 1]
		var e: Vector3 = path[mini(i + 2, n - 1)]
		for k in ns:
			var t := float(k) / ns
			pts.append(0.5 * (2.0 * c + (d - a) * t + (2.0 * a - 5.0 * c + 4.0 * d - e) * t * t + (3.0 * c - a - 3.0 * d + e) * t * t * t))
	pts.append(path[n - 1])
	_tube_path(pts, r, maxi(5, int(segs * lerpf(0.5, 1.0, q))))
	return self

func _tube_path(pts: Array, r: float, ns: int) -> void:
	var side := Vector3.ZERO
	var base := m.verts.size()
	var n := pts.size()
	for i in n:
		var u: Vector3 = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		if side == Vector3.ZERO:
			side = (Vector3.UP if absf(u.y) < 0.9 else Vector3.RIGHT).cross(u).normalized()
		side = (side - u * side.dot(u)).normalized()
		var up := u.cross(side)
		for k in ns:
			var a := TAU * k / ns
			var nn := side * cos(a) + up * sin(a)
			_v(pts[i] + nn * r, nn)
	for i in n - 1:
		for k in ns:
			var k2 := (k + 1) % ns
			_q4(base + i * ns + k, base + i * ns + k2, base + (i + 1) * ns + k2, base + (i + 1) * ns + k)
	for e in [0, n - 1]:
		var u: Vector3 = (pts[1] - pts[0]).normalized() * -1.0 if e == 0 else (pts[n - 1] - pts[n - 2]).normalized()
		var c := _v(pts[e], u)
		var ids := []
		for k in ns:
			ids.append(_v(m.verts[base + e * ns + k] / MM if xf == Transform3D.IDENTITY else (xf.affine_inverse() * m.verts[base + e * ns + k]) / MM, u))
		for k in ns:
			_t(c, ids[k], ids[(k + 1) % ns])

## Coil spring along X. `pitch_fn` may bend the spacing: fraction of turns -> fraction of length.
func coil(x0: float, x1: float, r: float, wire_r: float, turns: float, y := 0.0, zz := 0.0, pitch_fn := Callable(), taper := 1.0) -> Draw:
	var per := maxi(6, int(14 * lerpf(0.4, 1.0, q)))
	var n := int(turns * per)
	var pts := []
	for i in n + 1:
		var f := float(i) / n
		var g: float = pitch_fn.call(f) if pitch_fn.is_valid() else f
		var a := TAU * turns * f
		var rr := r * lerpf(1.0, taper, f)
		pts.append(Vector3(lerpf(x0, x1, g), y + cos(a) * rr, zz + sin(a) * rr))
	_tube_path(pts, wire_r, maxi(5, int(8 * lerpf(0.6, 1.0, q))))
	return self

# --- details -------------------------------------------------------------------------------

## Accessory rail standing on y, from x0 to x1. Turn it with at() for side and lower rails.
func rail(x0: float, x1: float, y: float, w := 21.0, h := 5.6, pitch := 10.0, zz := 0.0) -> Draw:
	var hw := w * 0.5
	var k := h / 5.6
	sec([zz - hw * 0.72, y, 0, zz + hw * 0.72, y, 0, zz + hw * 0.72, y + 2.6 * k, 0, zz - hw * 0.72, y + 2.6 * k, 0], x0, x1, 0.0)
	var prof := p([zz - hw * 0.72, y + 2.2 * k, 0, zz + hw * 0.72, y + 2.2 * k, 0, zz + hw, y + 3.4 * k, 0, zz + hw, y + 4.1 * k, 0, zz + hw * 0.74, y + h, 0, zz - hw * 0.74, y + h, 0, zz - hw, y + 4.1 * k, 0, zz - hw, y + 3.4 * k, 0])
	if q < 0.3:
		return solid(prof, x0, x1, 0.0, [], [], [], 1.0, "", "x")
	var n := maxi(1, int((x1 - x0 + pitch * 0.4) / pitch))
	var s := x0 + (x1 - x0 - (n - 1) * pitch) * 0.5
	for i in n:
		solid(prof, s + i * pitch - pitch * 0.27, s + i * pitch + pitch * 0.27, 0.35, [], [], [], 1.0, "", "x")
	return self

## Screw or pin head on a side face. style: "hex", "slot", "pin", "torx" (dimple).
func screw(x: float, y: float, zf: float, side := 1.0, r := 2.6, style := "hex", proud := 0.8, zone := "steel_dark") -> Draw:
	if q < 0.3:
		return self
	var keep := _zone
	z(zone)
	var bs := Transform3D(Basis(Vector3.UP, -PI * 0.5 * side), Vector3(x, y, zf * side) * MM)
	_lathe([-0.6, r, proud - 0.3, r, proud, r - 0.3, proud, 0.0] if style != "pin" else [-0.6, r, proud - 0.4, r, proud, r * 0.6, proud, 0.0], bs, 14, 60.0)
	if style != "pin":
		z("hole")
		var zf2 := (zf + proud) * side
		if style == "slot":
			_face(p(oblong(x, y, r * 1.7, r * 0.34, 35.0, 0.0)), [], zf2 + 0.05 * side, side, "z")
		else:
			_face(p(gon(x, y, r * 0.52, 6 if style == "hex" else 8)), [], zf2 + 0.05 * side, side, "z")
	return z(keep)

func screw2(x: float, y: float, zf: float, r := 2.6, style := "hex", proud := 0.8, zone := "steel_dark") -> Draw:
	screw(x, y, zf, 1.0, r, style, proud, zone)
	return screw(x, y, zf, -1.0, r, style, proud, zone)

## Little pyramids over a side-view region: checkering or stippling.
func checker(region: Array, zf: float, side: float, pitch := 2.2, tall := 0.6, ang := 30.0) -> Draw:
	if q < 0.9:
		return self
	var poly := p(region)
	var bb := _bounds(poly)
	var c := bb.get_center()
	var u := Vector2.from_angle(deg_to_rad(ang)) * pitch
	var v := Vector2.from_angle(deg_to_rad(180.0 - ang)) * pitch
	var n := int(bb.size.length() / pitch) + 2
	for i in range(-n, n + 1):
		for j in range(-n, n + 1):
			var o := c + u * i + v * j
			if not Geometry2D.is_point_in_polygon(o, poly):
				continue
			var tip := Vector3(o.x, o.y, (zf + tall) * side)
			var cr := [o + (u + v) * 0.46, o + (v - u) * 0.46, o - (u + v) * 0.46, o + (u - v) * 0.46]
			for k in 4:
				var a := Vector3(cr[k].x, cr[k].y, (zf - 0.05) * side)
				var d := Vector3(cr[(k + 1) % 4].x, cr[(k + 1) % 4].y, (zf - 0.05) * side)
				var nn := (d - a).cross(tip - a).normalized()
				if nn.z * side < 0.0:
					nn = -nn
				_t(_v(a, nn), _v(d, nn), _v(tip, nn))
	return self

const GLYPHS := {"A": "0111010001111111000110001", "B": "1111010001111101000111110", "C": "0111110000100001000001111",
	"D": "1111010001100011000111110", "E": "1111110000111101000011111", "F": "1111110000111101000010000", "G": "0111110000100111000101111",
	"H": "1000110001111111000110001", "I": "0111000100001000010001110", "J": "0011100010000101001001100", "K": "1000110010111001001010001",
	"L": "1000010000100001000011111", "M": "1000111011101011000110001", "N": "1000111001101011001110001", "O": "0111010001100011000101110",
	"P": "1111010001111101000010000", "Q": "0111010001101011001001101", "R": "1111010001111101001010001", "S": "0111110000011100000111110",
	"T": "1111100100001000010000100", "U": "1000110001100011000101110", "V": "1000110001100010101000100", "W": "1000110001101011101110001",
	"X": "1000101010001000101010001", "Y": "1000101010001000010000100", "Z": "1111100010001000100011111", "0": "0111010011101011100101110",
	"1": "0010001100001000010001110", "2": "1111000001011101000011111", "3": "1111000001011100000111110", "4": "1001010010111110001000010",
	"5": "1111110000111100000111110", "6": "0111010000111101000101110", "7": "1111100010001000100001000", "8": "0111010001011101000101110",
	"9": "0111010001011110000101110", "+": "0010000100111110010000100", "-": "0000000000111110000000000", ".": "0000000000000000000000100", "/": "0000100010001000100010000"}

## Small painted lettering on a side face; x is the middle of the text, y its base line, `h` the letter height.
func text(s: String, x: float, y: float, zf: float, side := 1.0, h := 3.0, zone := "mark_white") -> Draw:
	if q < 0.9:
		return self
	var keep := _zone
	z(zone)
	var u := h / 5.0
	var zz := (zf + 0.12) * side
	x -= (s.length() * 6.4 - 1.4) * 0.5 * u * side
	for i in s.length():
		var g: String = GLYPHS.get(s[i].to_upper(), "")
		for r in 5:
			var c := 0
			while g != "" and c < 5:
				if g[r * 5 + c] == "0":
					c += 1
					continue
				var c1 := c
				while c1 < 5 and g[r * 5 + c1] == "1":
					c1 += 1
				var xa := x + (i * 6.4 + c) * u * side
				var xb := x + (i * 6.4 + c1) * u * side
				var ya := y + (4 - r) * u
				var nn := Vector3(0, 0, side)
				_q4(_v(Vector3(xa, ya, zz), nn), _v(Vector3(xb, ya, zz), nn), _v(Vector3(xb, ya + u, zz), nn), _v(Vector3(xa, ya + u, zz), nn))
				c = c1
	return z(keep)
