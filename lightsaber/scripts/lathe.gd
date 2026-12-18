class_name Lathe
extends RefCounted
## Procedural modeling: revolve a (radius, y, smooth) profile into a mesh, or sweep a tube along a polyline.

static func V(r: float, y: float, s: float = 0.0) -> Vector3:
	return Vector3(r, y, s)

static func _emit(st: SurfaceTool, r: float, y: float, nrm: Vector2, tp: float, tn: float, flutes: int, amp: float) -> void:
	var rr := r
	var tang := 0.0
	if flutes > 0:
		var f := 1.0 + amp * cos(flutes * tp)
		rr = r * f
		var dr := -r * amp * flutes * sin(flutes * tp)
		tang = -dr / maxf(rr, 0.00001) * nrm.x
	var nm := Vector3(nrm.x * cos(tn) - tang * sin(tn), nrm.y, nrm.x * sin(tn) + tang * cos(tn)).normalized()
	st.set_normal(nm)
	st.add_vertex(Vector3(rr * cos(tp), y, rr * sin(tp)))

## profile: array of Vector3(radius, y, smooth). smooth=1 averages the normal with the neighbouring segment.
static func revolve(profile: Array, mat: Material, segs: int = 40, flat: bool = false, flutes: int = 0, amp: float = 0.0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := profile.size()
	var segn: Array = []
	for i in range(n - 1):
		var a: Vector3 = profile[i]
		var b: Vector3 = profile[i + 1]
		var dr := b.x - a.x
		var dy := b.y - a.y
		var l := sqrt(dr * dr + dy * dy)
		segn.append(Vector2.ZERO if l < 0.0000001 else Vector2(dy, -dr) / l)
	for i in range(n - 1):
		var sn: Vector2 = segn[i]
		if sn == Vector2.ZERO:
			continue
		var pa: Vector3 = profile[i]
		var pb: Vector3 = profile[i + 1]
		var na := sn
		var nb := sn
		if pa.z > 0.5 and i > 0 and (segn[i - 1] as Vector2) != Vector2.ZERO:
			na = (sn + (segn[i - 1] as Vector2)).normalized()
		if pb.z > 0.5 and i < n - 2 and (segn[i + 1] as Vector2) != Vector2.ZERO:
			nb = (sn + (segn[i + 1] as Vector2)).normalized()
		for j in range(segs):
			var t0 := TAU * j / segs
			var t1 := TAU * (j + 1) / segs
			var mid := (t0 + t1) * 0.5
			var n0 := mid if flat else t0
			var n1 := mid if flat else t1
			# A = lower row, B = upper row, 0/1 = angle; winding (A0,B1,B0),(A0,A1,B1) faces outward
			_emit(st, pa.x, pa.y, na, t0, n0, flutes, amp)
			_emit(st, pb.x, pb.y, nb, t1, n1, flutes, amp)
			_emit(st, pb.x, pb.y, nb, t0, n0, flutes, amp)
			_emit(st, pa.x, pa.y, na, t0, n0, flutes, amp)
			_emit(st, pa.x, pa.y, na, t1, n1, flutes, amp)
			_emit(st, pb.x, pb.y, nb, t1, n1, flutes, amp)
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	return mi

## Sweep a circle along pts (radii[i] at each point). Rings are not closed at the ends: use radius 0 there.
static func tube(pts: Array, radii: Array, sides: int, ref: Vector3 = Vector3.BACK) -> ArrayMesh:
	var n := pts.size()
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	for i in range(n):
		var p: Vector3 = pts[i]
		var t: Vector3
		if i == 0:
			t = (pts[1] as Vector3) - p
		elif i == n - 1:
			t = p - (pts[n - 2] as Vector3)
		else:
			t = (pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)
		t = t.normalized()
		var rf := ref
		if absf(t.dot(rf)) > 0.9:
			rf = Vector3.RIGHT
		var nn := (rf - t * t.dot(rf)).normalized()
		var bb := t.cross(nn)
		for k in range(sides):
			var ph := TAU * k / sides
			var dir := nn * cos(ph) + bb * sin(ph)
			verts.append(p + dir * float(radii[i]))
			norms.append(dir)
	for i in range(n - 1):
		for k in range(sides):
			var k1 := (k + 1) % sides
			var a0 := i * sides + k
			var a1 := i * sides + k1
			var b0 := (i + 1) * sides + k
			var b1 := (i + 1) * sides + k1
			idx.append_array(PackedInt32Array([a0, b0, b1, a0, b1, a1]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh
