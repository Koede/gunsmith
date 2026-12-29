extends SceneTree
## Where a rail accessory sits on the sides of a handguard that has no side rail drawn on it: feels its way along the model and
## writes content/base/data/side_mounts.json: part id -> [x, y, right z, right pad, left z, left pad] in millimetres, where the
## pad fills the gap under the accessory's base. Run after changing a handguard's model:
##   godot --headless --path . -s tools/side_mounts.gd

const HALF := Vector2(20, 9)            # half the base of an accessory

func _initialize() -> void:
	PartDB.ensure_loaded()
	var out := {}
	for id in PartDB.parts:
		var rec: Dictionary = PartDB.parts[id]
		if rec["category"] != "handguard" or not rec.get("offers", []).any(func(o): return o["anchor"] == "slot_rail_side_r"):
			continue
		var b := PartDB.build_model(id, 1.0)
		if b.anchors.has("slot_rail_side_r") and not "slot_rail_side_r" in b.meta.get("guessed_anchors", []) and not PartDB.side_mounts.has(id):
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
		var best := []
		var least := 1e9
		for k in 9:
			var x := lerpf(box.position.x + box.size.x * 0.40, box.end.x - 26.0, k / 8.0)
			for dy in [0.0, -6.0, 6.0, -12.0, 12.0]:
				var y: float = clampf(0.0, box.position.y + 10.0, box.end.y - 10.0) + dy
				var row := [x, y]
				var bad := 0.0
				for side in [1.0, -1.0]:
					var hits := _feel(tris, x, y, side)
					var top: float = hits.max()
					var low: float = hits.min()
					bad += (400.0 if top < 0.0 else top - maxf(low, 0.0)) + 40.0 * hits.count(-99.0)
					row.append_array([top, clampf(top - low, 0.0, 14.0)])
				bad += absf(dy) * 0.15 + absf(k - 7) * 0.3          # forward, out of the way of the hand
				if bad < least:
					least = bad
					best = row
		out[id] = best.map(func(v): return snappedf(v, 0.1))
		print("%s %s  off %.1f" % [id, out[id], least])
	var f := FileAccess.open("res://content/base/data/side_mounts.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " ", true) + "\n")
	quit()

## How far out the surface is under nine points of the base, looking in from one side.
func _feel(tris: PackedVector3Array, x: float, y: float, side: float) -> Array:
	var pts := []
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			pts.append(Vector2(x + i * HALF.x, y + j * HALF.y))
	var got := []
	got.resize(9)
	got.fill(-99.0)
	for t in range(0, tris.size(), 3):
		var a := tris[t]
		var b := tris[t + 1]
		var c := tris[t + 2]
		if maxf(a.x, maxf(b.x, c.x)) < x - HALF.x or minf(a.x, minf(b.x, c.x)) > x + HALF.x or maxf(a.y, maxf(b.y, c.y)) < y - HALF.y or minf(a.y, minf(b.y, c.y)) > y + HALF.y:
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
