extends SceneTree
## Where a rail accessory sits on the sides of a handguard that has no side rail drawn on it: feels its way along the model and
## writes content/base/data/side_mounts.json: part id -> [x, y, z, pad] for the right and then for the left, in millimetres, where the
## pad fills the gap under the accessory's base; for a magazine without a place for a counter [x, y, z] on its right side. Run after changing a handguard's model:
##   godot --headless --path . -s tools/side_mounts.gd

const HALF := Vector2(20, 9)            # half the base of an accessory
const PLATE := Vector2(10, 17)          # and of what lies on the side of a magazine

var half := HALF

func _initialize() -> void:
	PartDB.ensure_loaded()
	var out := {}
	for id in PartDB.parts:
		var rec: Dictionary = PartDB.parts[id]
		var mag: bool = rec["category"] == "magazine"
		var want := "slot_acc" if mag else "slot_rail_side_r"
		if not rec["category"] in ["handguard", "magazine"] or not rec.get("offers", []).any(func(o): return o["anchor"] == want):
			continue
		half = PLATE if mag else HALF
		var b := PartDB.build_model(id, 1.0)
		if b.anchors.has(want) and not want in b.meta.get("guessed_anchors", []) and not PartDB.side_mounts.has(id):
			continue                              # drawn with side rails
		var tris := PackedVector3Array()
		var box := AABB()
		for g in b.groups:
			if String(g).begins_with("pad_"):
				continue
			for z in b.groups[g]["zones"]:
				var m: MeshBuilder = b.groups[g]["zones"][z]
				for i in m.idx:
					tris.append(m.verts[i] * 1000.0)
		box = AABB(tris[0], Vector3.ZERO)
		for v in tris:
			box = box.expand(v)
		if mag:
			out[id] = _flat(tris, box)
			print("%s %s" % [id, out[id]])
			continue
		var row := []
		for side in [1.0, -1.0]:                     # on the right in front of the hand; on the left behind it, where the eye can read a counter
			var best := []
			var least := 1e9
			for k in 7:
				var x := lerpf(box.position.x + box.size.x * 0.68, box.end.x - 26.0, k / 6.0) if side > 0.0 else lerpf(maxf(box.position.x, 0.0) + 28.0, box.position.x + box.size.x * 0.4, k / 6.0)
				for dy in [0.0, -6.0, 6.0, -12.0, 12.0]:
					var y: float = clampf(0.0, box.position.y + 10.0, box.end.y - 10.0) + dy
					var hits := _feel(tris, x, y, side)
					var top: float = hits.max()
					var low: float = hits.min()
					var bad: float = (400.0 if top < 0.0 else top - maxf(low, 0.0)) + 40.0 * hits.count(-99.0) + absf(dy) * 0.15 + absf(k - (5 if side > 0.0 else 1)) * 0.3
					if bad < least:
						least = bad
						best = [x, y, top, clampf(top - low, 0.0, 14.0)]
			row.append_array(best)
		out[id] = row.map(func(v): return snappedf(v, 0.1))
		print("%s %s" % [id, out[id]])
	var f := FileAccess.open("res://content/base/data/side_mounts.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " ", true) + "\n")
	quit()

## The flattest place on the right side of a magazine, the lower half before the upper, which goes into the well.
func _flat(tris: PackedVector3Array, box: AABB) -> Array:
	var best := []
	var least := 1e9
	for k in 7:
		var y := lerpf(box.position.y + 26.0, box.position.y + box.size.y * 0.62, k / 6.0)
		for i in 7:
			var x := lerpf(box.position.x + 12.0, box.end.x - 12.0, i / 6.0)
			var hits := _feel(tris, x, y, 1.0)
			var bad: float = hits.max() - maxf(hits.min(), 0.0) + 30.0 * hits.count(-99.0) + absf(k - 3) * 0.1
			if bad < least:
				least = bad
				best = [x, y, hits.max() - 0.2]
	return best.map(func(v): return snappedf(v, 0.1))

## How far out the surface is under nine points of the base, looking in from one side.
func _feel(tris: PackedVector3Array, x: float, y: float, side: float) -> Array:
	var pts := []
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			pts.append(Vector2(x + i * half.x, y + j * half.y))
	var got := []
	got.resize(9)
	got.fill(-99.0)
	for t in range(0, tris.size(), 3):
		var a := tris[t]
		var b := tris[t + 1]
		var c := tris[t + 2]
		if maxf(a.x, maxf(b.x, c.x)) < x - half.x or minf(a.x, minf(b.x, c.x)) > x + half.x or maxf(a.y, maxf(b.y, c.y)) < y - half.y or minf(a.y, minf(b.y, c.y)) > y + half.y:
			continue
		var p := Vector2(a.x, a.y)
		var u := Vector2(b.x, b.y) - p
		var v := Vector2(c.x, c.y) - p
		var det := u.cross(v)
		if absf(det) < 1e-6:
			continue
		for i in 9:
			var w: Vector2 = pts[i] - p
			var s := w.cross(v) / det
			var r := u.cross(w) / det
			if s >= 0.0 and r >= 0.0 and s + r <= 1.0:
				got[i] = maxf(got[i], (a.z + (b.z - a.z) * s + (c.z - a.z) * r) * side)
	return got
