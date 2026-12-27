class_name PartSketch
extends RefCounted
## Line drawings for parts that have no 3D model yet. A drawing is made from the part's own record: its slot type and
## family choose the shape, and its numbers (barrel length, magazine capacity, zoom, weight), tags and name choose the
## proportions and features. A small mark in the corner shows the theme of the part (heat, quiet, weight, dial...).
## Drawings are lists of ops in millimetre-like units, +X toward the muzzle and +Y up, like the models.
## They are only pictures for the picker; the part on the gun is still drawn by Placeholder.

const LINE := Color(0.66, 0.84, 1.0)
const BODY := Color(0.21, 0.34, 0.49)
const DARK := Color(0.08, 0.13, 0.20)
const LIGHT := Color(0.42, 0.58, 0.74)
const ACCENT := Color(1.0, 0.72, 0.25)
const GLASS := Color(0.35, 0.75, 0.85)
const FILLS := {"b": BODY, "d": DARK, "l": LIGHT, "a": ACCENT, "g": GLASS}

## theme -> words in the name (or, failing that, the description) that show it
const MARKS := [
	["pair", ["dual", "twin", "double", "duo", "pair", "two-", "co-witness", "linked", "tandem"]],
	["burst", ["burst", "triple", "three", "tri-", "cluster", "quad"]],
	["quiet", ["quiet", "silent", "hush", "muffle", "whisper", "low-sig"]],
	["heat", ["heat", "thermal", "cinder", "scorch", "torch", "ember", "overclock", "warm", "flash", "overdrive", "glaze"]],
	["water", ["wet", "water", "rain", "fog", "storm", "dew", "cold", "weather", "trench"]],
	["lock", ["lock", "sealed", "pinned", "permanent", "fused", "owner", "fixed", "shut"]],
	["shield", ["armor", "armour", "shield", "guard", "hard", "rugged", "duty", "tank", "bulkhead", "siege", "steel", "battle"]],
	["dial", ["dial", "adjustable", "tun", "turret", "valve", "variable", "rate", "ratchet", "windage", "calibration"]],
	["fast", ["quick", "rapid", "speed", "sprint", "snap", "fast", "racer", "throw", "instant", "rush", "hot-swap"]],
	["screen", ["digital", "smart", "counter", "computer", "readout", "memory", "screen", "sensor", "tracker", "range", "ammo"]],
	["target", ["match", "target", "competition", "precision", "bench", "marksman", "sniper", "bullseye", "ledger"]],
	["glow", ["glow", "illum", "lumen", "daylight", "solar", "hi-vis", "fiber", "phosphor", "beacon", "light "]],
	["flip", ["flip", "fold", "swing", "pivot", "tilt", "cant", "offset", "rotating", "switch"]],
	["cycle", ["auto", "cycle", "reset", "rhythm", "cadence", "metronome", "rotary", "carousel", "wheel", "spinner"]],
	["weight", ["weight", "heavy", "tungsten", "bull", "mass", "anvil", "titan", "colossus", "magnum", "jumbo", "stout"]],
	["feather", ["feather", "lite", "slim", "thin", "needle", "nimbus", "alloy", "titanium", "skeleton", "light"]],
	["air", ["vent", "port", "cooler", "gas", "wind", "venturi", "jet", "chimney"]],
	["small", ["mini", "micro", "pocket", "compact", "short", "stub", "tiny", "snub", "low"]],
	["long", ["long", "extend", "extension", "reach", "tall", "high", "riser", "stretch", "over"]],
	["dust", ["dust", "dirt", "mud", "desert", "sand", "clean"]],
	["soft", ["gel", "foam", "rubber", "soft", "leather", "cushion", "damp", "shock"]],
	["leaf", ["hunter", "field", "wood", "brush", "cedar", "trap", "turkey", "waterfowl", "frontier", "creek"]],
	["star", ["custom", "crown", "elite", "luxury", "prime", "ceremonial", "heirloom", "cathedral", "grand", "standard"]],
]

static var _cache := {}
static var _family_index := {}

## {ops, mark, frame}: frame is a width the picture must represent, so that long and short parts of a kind compare.
static func of(id: String) -> Dictionary:
	if not _cache.has(id):
		var s := PartSketch.new()
		s._make(PartDB.get_part(id))
		_cache[id] = {"ops": s.ops, "mark": s._mark(), "frame": s.frame}
	return _cache[id]

## Text that is equal for two parts only when their pictures are identical.
static func signature(id: String) -> String:
	var d := of(id)
	return str(d["ops"]) + d["mark"] + str(d["frame"])

static func draw(ci: CanvasItem, id: String, rect: Rect2, dim := 1.0, with_mark := true) -> void:
	var d := of(id)
	var bb := Rect2()
	var first := true
	for op in d["ops"]:
		var r: Rect2
		if op[0] == "c":
			r = Rect2(op[1] - Vector2.ONE * op[2], Vector2.ONE * op[2] * 2.0)
		else:
			r = Rect2(op[1][0], Vector2.ZERO)
			for p in op[1]:
				r = r.expand(p)
		bb = r if first else bb.merge(r)
		first = false
	if first:
		return
	var m := rect.grow(-minf(rect.size.x, rect.size.y) * 0.09)
	var k := minf(m.size.x / maxf(maxf(bb.size.x, d["frame"]), 0.01), m.size.y / maxf(bb.size.y, 0.01))
	var c := bb.get_center()
	var o := m.get_center()
	var lw := clampf(rect.size.y / 62.0, 1.0, 2.2)
	for op in d["ops"]:
		match op[0]:
			"p":
				var pts := PackedVector2Array()
				for p in op[1]:
					pts.append(o + Vector2(p.x - c.x, c.y - p.y) * k)
				if op[2] != "":
					ci.draw_colored_polygon(pts, _dim(FILLS[op[2]], dim))
				pts.append(pts[0])
				ci.draw_polyline(pts, _dim(LINE, dim), lw, true)
			"l":
				var pts := PackedVector2Array()
				for p in op[1]:
					pts.append(o + Vector2(p.x - c.x, c.y - p.y) * k)
				ci.draw_polyline(pts, _dim(LINE if op[2] == "" else FILLS[op[2]], dim), lw * op[3], true)
			"c":
				var cc: Vector2 = o + Vector2(op[1].x - c.x, c.y - op[1].y) * k
				if op[3] != "":
					ci.draw_circle(cc, op[2] * k, _dim(FILLS[op[3]], dim), true, -1.0, true)
				ci.draw_arc(cc, op[2] * k, 0.0, TAU, 28, _dim(LINE, dim), lw, true)
	if with_mark and d["mark"] != "":
		var s := clampf(rect.size.y * 0.21, 9.0, 20.0)
		var mr := Rect2(rect.end.x - s - 5.0, rect.position.y + 5.0, s, s)
		ci.draw_circle(mr.get_center(), s * 0.78, Color(0.09, 0.13, 0.20, 0.85), true, -1.0, true)
		draw_mark(ci, d["mark"], mr, _dim(ACCENT, dim))

static func _dim(c: Color, d: float) -> Color:
	return Color(c.r * d, c.g * d, c.b * d, c.a)

# --- recording -------------------------------------------------------------------------

var ops: Array = []
var frame := 0.0
var rec: Dictionary
var nm := ""            # lower-case name
var tx := ""            # name and description
var ix := 0             # position in its family: picks between equivalent styles
var tags: Array = []

func box(x: float, y: float, w: float, h: float, f := "b", ch := 0.0) -> void:
	if ch <= 0.0:
		poly([x, y, x + w, y, x + w, y + h, x, y + h], f)
	else:
		poly([x + ch, y, x + w - ch, y, x + w, y + ch, x + w, y + h - ch, x + w - ch, y + h, x + ch, y + h, x, y + h - ch, x, y + ch], f)

func poly(a: Array, f := "b") -> void:
	ops.append(["p", _pts(a), f])

func line(a: Array, f := "", w := 1.0) -> void:
	ops.append(["l", _pts(a), f, w])

func circ(x: float, y: float, r: float, f := "b") -> void:
	ops.append(["c", Vector2(x, y), r, f])

func arc(x: float, y: float, r: float, a0: float, a1: float, f := "", w := 1.0) -> void:
	var a := []
	for i in 13:
		var t := deg_to_rad(lerpf(a0, a1, i / 12.0))
		a.append_array([x + cos(t) * r, y + sin(t) * r])
	line(a, f, w)

func _pts(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in range(0, a.size(), 2):
		o.append(Vector2(a[i], a[i + 1]))
	return o

func has(words: String) -> bool:
	for w in words.split("|"):
		if tx.contains(w):
			return true
	return false

func named(words: String) -> bool:
	for w in words.split("|"):
		if nm.contains(w):
			return true
	return false

## Surface pattern inside a box.
func pattern(x: float, y: float, w: float, h: float, kind: int, n := 5) -> void:
	match kind % 8:
		1:      # long slots
			for i in n:
				var sw := w / n
				box(x + sw * (i + 0.18), y + h * 0.3, sw * 0.64, h * 0.4, "d")
		2:      # round holes
			for i in n:
				circ(x + w / n * (i + 0.5), y + h * 0.5, minf(w / n * 0.3, h * 0.28), "d")
		3:      # ribs
			for i in n * 2 - 1:
				var lx := x + w * (i + 1.0) / (n * 2.0)
				line([lx, y + h * 0.12, lx, y + h * 0.88])
		4:      # flutes
			for i in 3:
				var ly := y + h * (i + 1.0) / 4.0
				line([x + w * 0.06, ly, x + w * 0.94, ly])
		5:      # slanted cuts
			for i in n:
				var sx := x + w / n * (i + 0.2)
				line([sx, y + h * 0.15, sx + w / n * 0.6, y + h * 0.85])
		6:      # crosshatch
			for i in n:
				var sx := x + w / n * i
				line([sx, y + h * 0.1, sx + w / n, y + h * 0.9])
				line([sx, y + h * 0.9, sx + w / n, y + h * 0.1])
		7:      # two staggered rows of holes
			for i in n:
				circ(x + w / n * (i + 0.35), y + h * 0.7, h * 0.12, "d")
				circ(x + w / n * (i + 0.7), y + h * 0.3, h * 0.12, "d")

func rail(x: float, y: float, w: float, up := 1.0) -> void:
	var n := maxi(2, int(w / 9.0))
	line([x, y, x + w, y])
	for i in n:
		var a := x + w * i / n
		var s := w / n * 0.55
		var h := 3.0 * up
		poly([a, y, a + s, y, a + s, y + h, a, y + h], "l")

func coil(x: float, y: float, w: float, r: float, n: int, taper := 0.0, squeeze := 0.0) -> void:
	for i in n:
		var t0 := pow(float(i) / n, 1.0 + squeeze)
		var t1 := pow(float(i + 1) / n, 1.0 + squeeze)
		var ra := r * (1.0 - taper * t0)
		var a := x + w * t0
		var b := x + w * t1
		line([a, y - ra, a + (b - a) * 0.5, y + ra], "l", 2.0)
		line([a + (b - a) * 0.5, y + ra, b, y - ra], "", 1.0)

func _mod(stat: String, dflt: float) -> float:
	for m in rec.get("modifiers", []):
		if m["stat"] == stat and not m.has("state"):
			return float(m["value"])
	return dflt

## Theme of the part: words of the name count before words of the description.
func _mark() -> String:
	for text in [nm, tx]:
		var best := ""
		var at := 9999
		for row in MARKS:
			for w in row[1]:
				var p: int = text.find(w)
				if p >= 0 and p < at:
					at = p
					best = row[0]
		if best != "":
			return best
	return ""

static func _index_in_family(r: Dictionary) -> int:
	var fam: String = r.get("part_family", r["category"])
	if not _family_index.has(fam):
		_family_index[fam] = {}
		var ids := []
		for pid in PartDB.by_category.get(r["category"], []):
			if PartDB.get_part(pid).get("part_family", "") == fam:
				ids.append(pid)
		ids.sort()
		for i in ids.size():
			_family_index[fam][ids[i]] = i
	return _family_index[fam].get(r["id"], 0)

func _make(r: Dictionary) -> void:
	rec = r
	nm = String(r["name"]).to_lower() + " "
	tx = nm + String(r.get("desc", "")).to_lower() + " "
	tags = r.get("tags", [])
	ix = _index_in_family(r)
	var fam: String = r.get("part_family", "")
	var ft: String = r.get("fits", {}).get("type", "receiver")
	if fam.begins_with("ret_"):
		_reticle()
	elif fam.begins_with("lgt_") or fam.begins_with("lsr_"):
		_light(fam.contains("lsr") or named("laser"))
	elif fam.begins_with("bpd_"):
		_bipod()
	elif fam.begins_with("sln_"):
		_sling()
	elif fam.contains("iron") or fam.contains("offset_sights") and named("iron"):
		_irons(fam)
	elif fam.contains("offset_sights") or fam.contains("red_dot") or fam.contains("holographic"):
		_dot(fam)
	elif fam.begins_with("opt_"):
		_scope(fam)
	elif fam.begins_with("mnt_") or fam.contains("mounts_risers") or fam.contains("rail_extenders"):
		_mount()
	elif fam.contains("suppressors"):
		_can()
	elif fam.contains("muzzle_brakes") or fam.contains("compensators") or fam.contains("hybrids") or fam.contains("choke_tubes"):
		_brake(fam)
	elif fam.contains("flash_hiders"):
		_hider()
	elif fam.contains("bayonets"):
		_blade()
	elif fam.contains("thread_adapters"):
		_adapter()
	elif fam.contains("belt_and_box"):
		_belt()
	elif fam.contains("speedloaders") or fam.contains("stripper_clips"):
		_loader()
	else:
		match ft:
			"receiver": _receiver()
			"barrel": _barrel()
			"muzzle": _adapter()
			"magazine_well": _magazine(fam)
			"feed": _feed(fam)
			"trigger_group": _trigger(fam)
			"foregrip", "grip": _grip(ft == "grip")
			"recoil_spring", "mag_spring": _spring()
			"buffer": _buffer()
			"selector": _selector()
			"charging_handle": _charging()
			"bolt_release", "mag_catch": _release()
			"stock": _stock()
			"butt_pad": _pad()
			"cheek_rest": _cheek()
			"handguard": _handguard()
			"rail_cover": _cover()
			"gas_system": _gas()
			"behavior_module": _cassette()
			"bolt": _bolt()
			"firing_pin": _hammer()
			"ejection_port": _port()
			"chamber": _chamber()
			"magazine_base": _base_plate()
			"mag_follower": _follower()
			"fire_unit": _unit()
			"novelty": _novelty()
			_: _gadget(fam)

# --- optics ------------------------------------------------------------------------------

func _zoom() -> Array:
	var z = rec.get("optic", {}).get("zoom", 1)
	if z is Array:
		return [float(z[0]), float(z[z.size() - 1])]
	return [1.0, float(z)]

func _foot(x0: float, x1: float, y0: float, y1: float) -> void:
	poly([x0, y0, x1, y0, x1 - 3, y1, x0 + 3, y1], "l")
	box(x0 - 3, y0 - 4, x1 - x0 + 6, 5, "b", 1)

func _scope(fam: String) -> void:
	var z: float = _zoom()[1]
	if fam.contains("thermal") or fam.contains("night"):
		var L := 78.0 + (ix % 4) * 11.0
		var H := 34.0 + (ix % 3) * 5.0
		if named("clip-on"):
			L = 52.0
		_foot(L * 0.25, L * 0.7, -8, 0)
		if fam.contains("thermal"):
			box(0, 0, L, H, "b", 6)
			pattern(L * 0.18, H * 0.62, L * 0.4, H * 0.26, [3, 1, 4, 5][ix % 4], 4)
		else:
			box(8, H * 0.16, L - 8, H * 0.68, "b", 5)
			box(L * 0.42, H * 0.7, L * 0.25, H * 0.34, "l", 2)
		poly([L, H * 0.1, L + 16, -2 + ix % 5, L + 16, H + 2 - ix % 5, L, H * 0.9], "l")
		box(L + 16, 1, 4, H - 2, "g" if fam.contains("night") else "a")
		box(-10, H * 0.2, 11, H * 0.6, "d", 3)
		if ix % 2 == 1:
			circ(L * 0.75, H * 0.5, 6, "l")
		if ix % 3 == 2 or named("lamp"):
			box(L * 0.5, H, 30, 11, "l", 3)
			line([L * 0.5 + 34, H + 5, L * 0.5 + 46, H + 5], "a", 1.4)
		if named("dual") or named("dot-assist"):
			circ(L * 0.3, H + 7, 7, "g")
		return
	if fam.contains("smart"):
		var W := 58.0 + (ix % 4) * 9.0
		_foot(W * 0.2, W * 0.75, -8, 0)
		poly([0, 0, W, 0, W + 6, 12, W, 40, 8, 44, 0, 34], "b")
		box(6, 12, 22 + ix % 5 * 3, 20, "g", 2)
		var bars := 2 + ix % 4
		for i in bars:
			box(W - 24, 12 + i * 5.2, 6 + (i * 5 + ix * 3) % 13, 3, "a")
		if ix % 2 == 0:
			circ(W * 0.62, 34, 4 + ix % 3, "l")
		if ix % 3 == 0:
			line([W * 0.3, 43, W * 0.3, 60], "", 1.5)
			circ(W * 0.3, 61, 3, "a")
		return
	# tube sights: magnifier, prism, variable, fixed and long scopes
	var L := 70.0 + 9.0 * clampf(z, 1.0, 20.0)
	var bell := 13.0 + clampf(z, 1.0, 25.0) * 0.55
	var tube := 9.0
	if fam.contains("prism"):
		L = 50.0 + z * 5.0 + ix % 3 * 5.0
		tube = 15.0
		bell = 15.0 + ix % 4
	elif fam.contains("magnifier"):
		L = 48.0 + z * 6.0
		tube = 13.0
		bell = 15.0 + ix % 3
	elif fam.contains("close"):
		bell = 10.5 + ix % 4
		L = 96.0 + ix % 5 * 8.0
	if named("thin|needle|tiny|light|slim"):
		tube *= 0.75
	if named("heavy|colossus|brickhouse|hard|big|wide|grand|tank|brick"):
		tube *= 1.25
		bell *= 1.25
	if named("long|stretch|precision"):
		L *= 1.15
	if named("short|handy|carbine|tiny|forward"):
		L *= 0.82
	var R := maxf(bell, tube)
	var cy := R + 8.0
	_foot(L * 0.3, L * 0.62, -4, cy - tube)
	if fam.contains("prism"):
		box(L * 0.06, cy - tube, L * 0.8, tube * 2.2, "b", 4)
		pattern(L * 0.12, cy - tube * 0.6, L * 0.6, tube * 1.2, [0, 3, 4, 5, 6, 1][ix % 6], 4)
	else:
		box(L * 0.1, cy - tube, L * 0.75, tube * 2.0, "b")
		box(L * 0.3 + ix % 3 * 4, cy - tube - 1.5, 7, tube * 2 + 3, "l")
		box(L * 0.56, cy - tube - 1.5, 7, tube * 2 + 3, "l")
	poly([L * 0.78, cy - tube, L * 0.88, cy - bell, L, cy - bell, L, cy + bell, L * 0.88, cy + bell, L * 0.78, cy + tube], "b")
	box(L, cy - bell + 2, 3, bell * 2 - 4, "g")
	var oc := tube * 1.25
	poly([0, cy - oc, L * 0.14, cy - oc, L * 0.2, cy - tube, L * 0.2, cy + tube, L * 0.14, cy + oc, 0, cy + oc], "l")
	if not fam.contains("magnifier"):
		var th := 8.0 + ix % 4 * 3.0
		if named("low|flush|snag"):
			th = 5.0
		box(L * 0.44, cy + tube, 12, th, "l", 1.5)
		line([L * 0.44, cy + tube + th * 0.5, L * 0.44 + 12, cy + tube + th * 0.5])
		if ix % 2 == 0:
			circ(L * 0.44 + 6, cy, 5 + ix % 3, "l")
	else:
		box(L * 0.36, -8, 14, 9, "a" if ix % 2 == 0 else "l", 2)
		if ix % 3 != 0:
			arc(L * 0.36 + 7, 0, 20 + ix % 4 * 4, 200, 330, "a")
	if ix % 4 == 1:
		for i in 6:
			line([L * 0.02 + i * 3.0, cy - oc + 1, L * 0.02 + i * 3.0, cy + oc - 1])
	if named("throw|lever|detent|cam"):
		line([L * 0.17, cy + oc, L * 0.21, cy + oc + 14], "a", 2.0)
	if named("flip|cap|hood|shade"):
		line([L + 3, cy + bell, L + 16, cy + bell + 12], "l", 2.0)
	if named("computer|range|ranging|reader|scaling|smart"):
		box(L * 0.52, cy + tube, 26, 13, "g", 2)
	if named("brass|antique|classic"):
		box(L * 0.22, cy - tube - 1, 5, tube * 2 + 2, "a")
		box(L * 0.7, cy - tube - 1, 5, tube * 2 + 2, "a")
	if ix % 5 == 3:
		pattern(L * 0.62, cy - tube, L * 0.16, tube * 2, 3, 3)

func _dot(fam: String) -> void:
	var holo := fam.contains("holo")
	var W := 46.0 + ix % 5 * 5.0
	var H := 30.0 + ix % 4 * 4.0
	if named("nibble|micro|pocket|mini|slim|peek"):
		W *= 0.7
		H *= 0.8
	if named("wide|panorama"):
		H *= 0.85
		W *= 1.25
	if fam.contains("offset"):
		line([-6, -14, W + 6, -14 + 5.0 * (ix % 4)], "l", 3.0)
	if holo:
		# hood around a tall window on a long base
		box(0, 0, W * 1.5, 13, "b", 3)
		poly([W * 0.72, 13, W * 1.4, 13, W * 1.4, 13 + H, W * 0.84, 13 + H, W * 0.72, 13 + H * 0.7], "b")
		box(W * 0.86, 17, W * 0.42, H - 10, "g", 2)
		pattern(3, 2, W * 0.6, 9, [3, 1, 2, 5, 6, 0][ix % 6], 4)
		_mini_reticle(W * 1.07, 12 + H * 0.5, H * 0.2, ix)
		if ix % 3 == 1:
			box(-9, 2, 10, 9, "l", 2)
		if named("tray|swap"):
			box(W * 0.1, -9, W * 0.8, 8, "a", 2)
		if ix % 2 == 0:
			circ(W * 0.5, 17, 4, "l")
	elif named("husk|enclosed|sealed|blast|barn|duty|solar|ring|size") or ix % 3 == 1:
		# closed tube
		box(0, 6, W, H * 0.9, "b", 5)
		poly([W, 8, W + 8, 5, W + 8, H * 0.9 + 7, W, H * 0.9 + 4], "l")
		box(W + 8, 8, 2.5, H * 0.9 - 4, "g")
		box(W * 0.35, H * 0.9 + 6, 12, 5 + ix % 4 * 2, "l", 1.5)
		pattern(W * 0.1, 12, W * 0.5, H * 0.4, [0, 4, 3, 2, 5][ix % 5], 3)
		if named("solar"):
			box(W * 0.1, H * 0.9 + 6, W * 0.7, 4, "g")
		box(W * 0.1, 0, W * 0.75, 6, "l")
	else:
		# open window seen from three quarters
		box(0, 0, W, 10, "b", 2)
		poly([W * 0.55, 10, W, 10, W * 0.98, 10 + H, W * 0.62, 10 + H], "b")
		poly([W * 0.62, 13, W * 0.93, 13, W * 0.92, 7 + H, W * 0.67, 7 + H], "g")
		_mini_reticle(W * 0.78, 10 + H * 0.5, H * 0.17, ix)
		if ix % 2 == 0:
			circ(W * 0.25, 10, 4 + ix % 3, "l")
		if ix % 4 == 3:
			line([W * 0.55, 10, W * 0.1, 10 + H * 0.3], "l", 1.5)
		pattern(2, 1, W * 0.5, 8, [0, 3, 5, 2][ix % 4], 3)

func _mini_reticle(x: float, y: float, r: float, k: int) -> void:
	match k % 5:
		0: circ(x, y, r * 0.35, "a")
		1:
			arc(x, y, r, 0, 360, "a")
			circ(x, y, r * 0.2, "a")
		2: line([x - r, y - r, x, y, x + r, y - r], "a", 1.4)
		3:
			line([x - r, y, x + r, y], "a")
			line([x, y - r, x, y + r], "a")
		4:
			arc(x, y, r, -40, 220, "a")

func _reticle() -> void:
	circ(0, 0, 50, "d")
	match nm.strip_edges():
		"plain crosshair": _cross(0, 46)
		"duplex":
			_cross(0, 46)
			for s in [-1, 1]:
				line([s * 20, 0, s * 46, 0], "l", 3.5)
				line([0, s * 20, 0, s * 46], "l", 3.5)
		"drop ladder":
			_cross(0, 46)
			for i in 4:
				line([-14 + i * 3, -9 - i * 9, 14 - i * 3, -9 - i * 9], "a")
		"dot ladder":
			circ(0, 0, 3, "a")
			for i in 4:
				circ(0, -10 - i * 9, 1.8, "a")
		"holdover tree":
			_cross(0, 46)
			for i in 4:
				for j in range(-i - 1, i + 2):
					circ(j * 8, -9 - i * 9, 0.8, "a")
		"ring-dot":
			arc(0, 0, 24, 0, 360, "a", 2.0)
			circ(0, 0, 3, "a")
		"chevron": line([-14, -18, 0, 0, 14, -18], "a", 3.0)
		"horseshoe":
			arc(0, 0, 24, -50, 230, "a", 3.0)
			circ(0, 0, 2.5, "a")
		"lead segments":
			circ(0, 0, 2.5, "a")
			for s in [-1, 1]:
				for i in 3:
					line([s * (12 + i * 11), -5, s * (12 + i * 11), 5], "a", 2.0)
		"hairline cross":
			_cross(8, 46)
		"pin dot": circ(0, 0, 3, "a")
		"post tip":
			poly([-5, -46, 5, -46, 5, -8, 0, 0, -5, -8], "l")
		"heat overlay":
			circ(-6, -4, 24, "b")
			circ(-2, -2, 15, "l")
			circ(0, 0, 7, "a")
			_cross(26, 46)
		"bracket box":
			for sx in [-1, 1]:
				for sy in [-1, 1]:
					line([sx * 24, sy * 10, sx * 24, sy * 20, sx * 12, sy * 20], "a", 2.0)
			circ(0, 0, 2, "a")
		"wind grid":
			for i in 5:
				line([-28 + i * 14, -28, -28 + i * 14, 28])
				line([-28, -28 + i * 14, 28, -28 + i * 14])
			circ(0, 0, 3, "a")
		"tri-family marks":
			_cross(0, 46)
			line([-16, -10, 16, -10], "a")
			line([-12, -22, 12, -22], "g")
			line([-8, -34, 8, -34], "l")
		_:
			ops.clear()
			for i in 3:
				circ(-34 + i * 34, 0, 20, "d")
				_mini_reticle(-34 + i * 34, 0, 10, i + 1)

func _cross(a: float, b: float) -> void:
	for s in [-1, 1]:
		line([s * a, 0, s * b, 0])
		line([0, s * a, 0, s * b])

func _irons(fam: String) -> void:
	box(0, 0, 44, 8, "b", 1.5)
	var rear := fam.contains("rear")
	var backup := fam.contains("backup") or named("pair")
	var h := 24.0 + ix % 4 * 5.0
	if named("tall|tower|ladder|high"):
		h = 44.0
	if named("low|slim|mini|clear"):
		h = 15.0
	if backup:
		# rear leaf and front post side by side on their rail
		box(44, 0, 40, 8, "b", 1.5)
		if ix % 3 == 1:
			line([14, 8, 14 - h * 0.7, 8 + h * 0.6], "l", 2.5)
			line([64, 8, 64 - h * 0.7, 8 + h * 0.6], "l", 2.5)
		else:
			box(8, 8, 12, h, "l", 2)
			circ(14, 8 + h * 0.7, 3.5, "d")
			box(60, 8, 10, h, "l", 2)
			line([65, 8 + h, 65, 12 + h], "a", 2.0)
		circ(14, 5, 3, "a" if ix % 2 == 0 else "d")
		circ(65, 5, 3, "a" if ix % 2 == 0 else "d")
		pattern(24, 1, 32, 6, ix % 7, 4)
		if named("glow"):
			circ(65, 10 + h, 3.5, "a")
		if ix % 4 == 2:
			box(26, 8, 18, 6, "l", 1)
		return
	if rear:
		if named("ladder|leaf"):
			box(14, 8, 16, h, "l", 1)
			for i in (5 if named("ladder") else 2):
				line([14, 14 + i * 6.5, 30, 14 + i * 6.5])
		elif named("buckhorn"):
			poly([4, 8, 40, 8, 42, 30, 32, 34, 25, 22, 24, 14, 20, 14, 19, 22, 12, 34, 2, 30], "l")
		elif named("ring|aperture|peep|hood|cheek|flip|skeleton") and not named("notch"):
			var r := 9.0 + ix % 4 * 2.0
			box(18, 8, 8, 8, "l")
			circ(22, 14 + r, r, "l")
			circ(22, 14 + r, r * (0.72 if named("wide|ghost|skeleton") else 0.35), "d")
			if named("hood|armor"):
				line([22 - r - 5, 8, 22 - r - 5, 18 + r * 2, 22 + r + 5, 18 + r * 2, 22 + r + 5, 8], "", 2.0)
			if named("dual|flip"):
				box(32, 8, 8, 12, "b", 2)
				circ(36, 15, 2, "d")
		else:
			var d := 5.0 + ix % 4
			poly([4, 8, 40, 8, 40, 8 + h * 0.8, 22 + d, 8 + h * 0.8, 22 + (0.0 if named("wedge|fast") else d * 0.8), 10 + h * 0.4, 22 - (0.0 if named("wedge|fast") else d * 0.8), 10 + h * 0.4, 22 - d, 8 + h * 0.8, 4, 8 + h * 0.8], "l")
		if named("dial|windage|cheek"):
			circ(46, 16, 6, "a")
		if named("glow|night"):
			circ(11, 6 + h * 0.6, 2.8, "a")
			circ(33, 6 + h * 0.6, 2.8, "a")
		pattern(2, 1, 40, 6, ix % 7, 4)
		return
	# front sights, seen from behind
	if named("globe|ring|hood"):
		var r := 13.0 + ix % 3 * 2.0
		circ(22, 10 + r, r, "l")
		circ(22, 10 + r, r - 4, "d")
		if named("globe|insert"):
			line([22, 14, 22, 12 + r], "a", 2.0)
	else:
		var w := 7.0
		if named("fat|square|tower"):
			w = 12.0
		if named("hairline|pin|knife|slim|chaser"):
			w = 3.0
		if named("ramp|band"):
			poly([2, 8, 42, 8, 30, 8 + h * 0.5, 14, 8 + h * 0.5], "b")
		if named("shadow"):
			poly([16, 8, 28, 8, 26, 8 + h, 18, 8 + h], "d")
		else:
			box(22 - w * 0.5, 8, w, h, "l")
		if named("wing|guard|folding"):
			line([6, 8, 2, 14 + h], "", 2.5)
			line([38, 8, 42, 14 + h], "", 2.5)
		if named("bead|dot|glow|fiber"):
			circ(22, 8 + h, 6.0 if named("fat") else 3.5, "a")
		if named("folding"):
			circ(22, 8, 4, "a")
		if named("fused"):
			poly([4, 8, 40, 8, 27, 18, 17, 18], "b")
	pattern(2, 1, 40, 6, ix % 7, 4)

func _mini_mount_ring(x: float, y: float, r: float) -> void:
	circ(x, y, r, "l")
	circ(x, y, r * 0.68, "d")

func _mount() -> void:
	var L := 70.0 + ix % 5 * 9.0
	var H := 12.0 + ix % 4 * 5.0
	if named("high|riser|lower-third|stack"):
		H = 34.0
	if named("low"):
		H = 7.0
	if named("bridge|extender|cantilever|one-piece"):
		L = 130.0
	if named("plate|direct-cut"):
		box(0, 0, 60, 26, "b", 5)
		for sx in [12, 48]:
			circ(sx, 13, 4, "d")
		box(22, 7, 16, 12, "d", 2)
		if named("pistol"):
			box(4, 26, 52, 5, "l")
		return
	if named("quad"):
		for a in 4:
			var v := Vector2.from_angle(a * PI / 2)
			circ(v.x * 26, v.y * 26, 7, "l")
		circ(0, 0, 22, "b")
		circ(0, 0, 13, "d")
		return
	if named("offset|side|spur|tilt|under"):
		poly([0, 0, L * 0.5, 0, L * 0.9, H + 16, L * 0.9 - 14, H + 22], "b")
		box(0, -7, L * 0.5, 7, "l")
		line([L * 0.9 - 18, H + 20, L * 0.9 + 6, H + 12], "a" if named("tilt") else "l", 3.5)
		if ix % 2 == 0:
			circ(L * 0.42, H * 0.6 + 4, 4, "d")
		pattern(2, -6, L * 0.4, 5, 3, 3)
		return
	box(0, 0, L, 6, "l")
	rail(2, 6 + H, L - 4)
	if H > 9.0:
		box(6, 6, L - 12, H, "b", 2)
		pattern(10, 7, L - 20, H - 2, [1, 2, 0, 5, 6, 4, 7, 3][ix % 8], 4)
	if named("ring|cantilever|magnifier|zero|cowitness|co-witness|tilt|thermal"):
		_mini_mount_ring(L * 0.25, H + 20, 12)
		if not named("magnifier"):
			_mini_mount_ring(L * 0.75, H + 20, 12)
	if named("quick|lever|detach"):
		line([L * 0.3, 0, L * 0.3 + 20, -9], "a", 3.0)
	if named("folding|pivot"):
		circ(L * 0.5, 3, 7, "a")
	if named("slide"):
		line([L * 0.2, -6, L * 0.8, -6], "a", 1.5)
	if named("shock|isolator"):
		coil(L * 0.2, -6, L * 0.6, 5, 7)
	if named("linked"):
		line([L * 0.25, H + 20, L * 0.75, H + 20], "a", 2.0)

# --- muzzle ----------------------------------------------------------------------------------

func _thread(r: float) -> void:
	box(-9, -r, 9, r * 2, "l")
	for i in 3:
		line([-7 + i * 2.6, -r, -7 + i * 2.6, r])

func _can() -> void:
	var L := 120.0 + ix % 6 * 12.0
	var R := 17.0 + ix % 4 * 1.5
	if named("pocket|thimble"):
		L = 62.0
	if named("needle|long|slim"):
		R = 12.0
		L = 180.0
	if named("cathedral|colossus|drumroll|high-cap|support"):
		R = 26.0
	if named("shell"):
		R = 24.0
	frame = 190.0
	_thread(9)
	if named("shroud"):
		box(-60, -R, L + 60, R * 2, "b", 5)
	else:
		box(0, -R, L, R * 2, "b", 4)
	if named("chameleon|modular"):
		for i in 4:
			line([L * (i + 1) / 5.0, -R, L * (i + 1) / 5.0, R], "l", 2.5)
	elif named("monocore|spine"):
		pattern(L * 0.1, -R * 0.8, L * 0.8, R * 1.6, 5, 7)
	elif named("chimney|stack"):
		for i in 5:
			box(L * (0.12 + i * 0.16), R, 8, 7, "l")
	elif named("wrap"):
		pattern(L * 0.08, -R * 0.9, L * 0.8, R * 1.8, 6, 7)
	elif named("glow|lantern"):
		box(L * 0.3, -R * 0.45, L * 0.45, R * 0.9, "a", 3)
	elif named("piston"):
		coil(L * 0.05, 0, L * 0.3, R * 0.6, 5)
	elif named("wet|dew"):
		for i in 4:
			circ(L * (0.2 + i * 0.18), -2 + 6 * (i % 2), 3, "g")
	else:
		pattern(L * 0.1, -R * 0.7, L * 0.75, R * 1.4, [4, 3, 0, 1, 7][ix % 5], 5)
	box(L - 6, -R * 0.75, 9, R * 1.5, "l")

func _brake(fam: String) -> void:
	var L := 54.0 + ix % 6 * 7.0
	var R := 13.0 + ix % 4 * 1.5
	if named("colossus|jumbo|heavy|magnum|thunder|anchor"):
		R = 20.0
	if named("pocket|mini|light|dragonfly|thin|standard"):
		R = 10.5
	if named("mini|cap |ring|duckbill"):
		L = 38.0
	if named("sleeve|extended|integral|long"):
		L = 98.0
	if fam.contains("choke") and not named("ring"):
		R += 3.0
	if fam.contains("hybrids"):
		box(-22, -5, 14, 10, "a", 1)
	frame = 105.0
	_thread(8)
	if named("slant|ramp"):
		poly([0, -R, L, -R, L - 20, R, 0, R], "b")
	elif named("duckbill"):
		poly([0, -R, L * 0.4, -R, L * 1.6, -R * 0.4, L * 1.6, R * 0.4, L * 0.4, R, 0, R], "b")
	elif named("crown|standoff|breach"):
		poly([0, -R, L, -R, L + 8, -R * 0.7, L, -R * 0.35, L + 8, 0, L, R * 0.35, L + 8, R * 0.7, L, R, 0, R], "b")
	elif named("open bore|turkey"):
		var e := R * (1.25 if named("open") else 0.62)
		poly([0, -R, L, -e, L, e, 0, R], "b")
	elif named("fin|dragonfly"):
		box(0, -R, L, R * 2, "b", 2)
		poly([6, R, 26, R, 8, R + 12], "l")
		poly([6, -R, 26, -R, 8, -R - 12], "l")
	else:
		box(0, -R, L, R * 2, "b", 3)
	var n := 2 + ix % 4
	if named("pepperpot|vent|port|bleed|jet|gale|gas"):
		pattern(L * 0.12, -R * 0.85, L * 0.76, R * 1.7, 7, 5)
	elif named("spiral|cyclone|rifled"):
		pattern(L * 0.08, -R * 0.9, L * 0.8, R * 1.8, 5, 6)
	elif named("cutaway|radial|horizontal|slot"):
		pattern(L * 0.08, -R, L * 0.84, R * 2, 1, 4)
	elif named("baffle|chamber|klaxon|thunder|jumbo|two|double"):
		var c := 1 if named("single") else (2 if named("two|double") else 3)
		for i in c:
			poly([L * (0.15 + i * 0.8 / c), -R, L * (0.15 + (i + 0.62) * 0.8 / c), -R, L * (0.15 + (i + 0.45) * 0.8 / c), R, L * (0.02 + (i + 0.45) * 0.8 / c), R], "d")
	elif named("dial|tuner|harmonic|switch|adjustable"):
		box(L * 0.35, -R - 3, L * 0.3, R * 2 + 6, "l", 1)
		pattern(L * 0.35, -R - 3, L * 0.3, R * 2 + 6, 3, 3)
	elif named("damper|hydraulic|weight|sleeve"):
		box(L * 0.18, -R - 4, L * 0.6, R * 2 + 8, "l", 3)
		pattern(L * 0.18, -R - 4, L * 0.6, R * 2 + 8, [0, 3, 4, 6][ix % 4], 4)
	else:
		pattern(L * 0.12, -R * 0.8, L * 0.74, R * 1.6, [1, 2, 3, 4, 5, 6, 7, 0][ix % 8], n)
	if named("carbon|training|cover|hi-vis|glow|tungsten"):
		box(L * 0.82, -R, L * 0.1, R * 2, "a")
	if named("comp-can|can-ready|mount"):
		box(L, -R * 0.7, 12, R * 1.4, "l")

func _hider() -> void:
	var L := 58.0 + ix % 4 * 6.0
	var R := 12.0 + ix % 3
	if named("pistol|mini"):
		L = 38.0
		R = 9.0
	if named("heavy|cage|magnum"):
		R = 19.0
	frame = 95.0
	_thread(8)
	if named("cone|veil|ring|shroud|cup"):
		poly([0, -R * 0.7, L * 0.35, -R * 0.7, L, -R * 1.5, L, R * 1.5, L * 0.35, R * 0.7, 0, R * 0.7], "b")
		pattern(L * 0.4, -R * 0.7, L * 0.55, R * 1.4, 1 + ix % 7, 4)
		return
	box(0, -R, L * 0.35, R * 2, "b", 2)
	var n := 3 + ix % 3
	for i in n:
		var y := lerpf(-R, R, float(i) / (n - 1))
		var flare := 1.35 if named("splitter|bladed|torch|tines") else 1.0
		poly([L * 0.35, y - 2, L, y * flare - 1.4, L, y * flare + 1.4, L * 0.35, y + 2], "l")
	if named("closed|cage|tube"):
		box(L, -R, 5, R * 2, "b")
	if named("mirage"):
		pattern(4, -R, L * 0.3, R * 2, 6, 2)

func _blade() -> void:
	frame = 170.0
	if named("knocker|spike") and not named("fold"):
		_thread(8)
		poly([0, -14, 24, -14, 34, -8, 60, 0, 34, 8, 24, 14, 0, 14], "b")
		return
	if named("hook"):
		_thread(8)
		box(0, -8, 30, 16, "b", 2)
		arc(38, -6, 16, 90, -120, "l", 3.0)
		return
	if named("launcher|ring"):
		box(0, -7, 80, 14, "b", 2)
		for i in 3:
			box(20 + i * 18, -11, 6, 22, "l", 1)
		return
	if named("pennant"):
		line([0, -20, 0, 40], "", 2.0)
		poly([0, 40, 60, 28, 0, 14], "a")
		return
	box(0, -7, 34, 14, "b", 3)
	circ(38, 0, 11, "l")
	circ(38, 0, 6.5, "d")
	var L := 110.0
	if named("sword|sabre"):
		L = 165.0
	var h := 9.0
	if named("spike|socket"):
		h = 4.0
	if named("entrenching"):
		poly([50, -8, 70, -20, 120, -18, 140, 0, 120, 18, 70, 20, 50, 8], "l")
		return
	if named("tanto"):
		poly([50, -h, 50 + L, -h, 50 + L, -h + 4, 34 + L, h, 50, h], "l")
	elif named("sabre"):
		poly([50, -h, 50 + L * 0.6, -h - 2, 50 + L, 8, 50 + L * 0.6, h - 3, 50, h], "l")
	else:
		poly([50, -h, 40 + L * 0.85, -h, 50 + L, 0, 40 + L * 0.85, h, 50, h], "l")
	if named("saw"):
		for i in 9:
			poly([56 + i * 9, h, 65 + i * 9, h, 60 + i * 9, h + 6], "b")
	if named("wire"):
		circ(50 + L * 0.7, 0, 4, "d")
	if named("knife|sword|ceremonial"):
		line([56, 0, 50 + L * 0.75, 0])
	if named("fold"):
		circ(48, 0, 6, "a")

func _adapter() -> void:
	var L := 40.0 + ix % 5 * 8.0
	var R := 14.0 + ix % 4 * 2.0
	if named("sleeve|extender|telescop|standoff"):
		L = 100.0 + ix % 3 * 12.0
		R = 12.0
	if named("shim"):
		for i in 4:
			circ(i * 15, 0, 18, "l")
			circ(i * 15, 0, 10, "d")
		return
	if named("ring|collar"):
		circ(0, 0, 26, "b")
		circ(0, 0, 14, "d")
		for i in 6:
			var v := Vector2.from_angle(i * TAU / 6)
			circ(v.x * 20, v.y * 20, 2.4, "l")
		if named("collar"):
			circ(0, 0, 9, "g")
		return
	_thread(9)
	box(0, -R, L, R * 2, "b", 3)
	pattern(L * 0.1, -R, L * 0.5, R * 2, [6, 3, 5, 4, 1, 2, 7][ix % 7], 4)
	box(L, -R * 0.62, 15, R * 1.24, "l")
	for i in 3:
		line([L + 4 + i * 4, -R * 0.62, L + 4 + i * 4, R * 0.62])
	if named("telescop"):
		box(L + 15, -R * 0.42, 30, R * 0.84, "b")
	if named("piston|booster"):
		coil(L * 0.05, 0, L * 0.9, R * 0.6, 6)
	if named("lock|pinned|quick|ratchet"):
		circ(L * 0.8, 0, 5, "a")
	if named("lamp"):
		poly([L + 15, -8, L + 40, -22, L + 40, 22, L + 15, 8], "a")
	if named("shuttle"):
		box(4, R, L - 8, R * 1.4, "b", 3)
		box(L - 4, R * 1.3, 16, R * 0.7, "l")
	if named("cap|protector"):
		circ(L + 15, 0, R * 0.62, "l")

# --- receiver and barrel ---------------------------------------------------------------------------

func _guard(x: float, y: float, s := 1.0) -> void:
	line([x, y, x + 2 * s, y - 20 * s, x + 24 * s, y - 20 * s, x + 28 * s, y], "", 1.8)
	line([x + 15 * s, y, x + 11 * s, y - 13 * s], "a", 2.2)

func _receiver() -> void:
	var cl: String = rec["class"]
	var units := int(rec.get("fire_unit_slots", 1))
	var belt := "feed:belt" in tags
	var w := clampf(rec.get("weight_ref", 3.0), 0.5, 9.0)
	frame = 295.0
	match cl:
		"pistol":
			frame = 220.0
			var L := 150.0 + ix % 4 * 10.0
			if named("pocket"):
				L = 118.0
			poly([6, -6, 48, -6, 32, -92, -14, -88], "b")
			pattern(4, -76, 28, 54, [6, 5, 3, 7, 2][ix % 5], 3)
			_guard(48, -6)
			box(0, -8, L * 0.96, 14, "l", 2)
			box(-4, 6, L, 25, "b", 3)
			pattern(2, 7, 30, 22, 3 if ix % 2 == 0 else 5, 4)
			box(L * 0.45, 16, 28 + ix % 3 * 6, 11, "d", 2)
			if named("hammer|dual|twin"):
				poly([-4, 20, -16, 34, -10, 38, -4, 30], "l")
			if ix % 3 == 0:
				rail(L * 0.6, -8, L * 0.32, -1.0)
			if ix % 4 == 1:
				pattern(L * 0.72, 8, 28, 20, 1, 3)
			if named("brace"):
				box(-60, -4, 56, 9, "l", 2)
		"revolver":
			frame = 240.0
			var L := 118.0 + ix % 4 * 8.0
			poly([2, 0, 32, 0, 26, -44, 4, -86, -28, -76, -6, -38], "b")
			_guard(34, -10)
			poly([0, 0, 30, -12, L, -12, L, 40, 34, 40, 4, 28], "b")
			var R := 23.0 + ix % 3 * 3.0
			box(42, 14 - R, 44, R * 2, "l", 5)
			for i in 3:
				line([46, 14 - R * 0.55 + i * R * 0.55, 82, 14 - R * 0.55 + i * R * 0.55], "", 1.6)
			poly([2, 26, -12, 44, -4, 48, 12, 36], "l")
			circ(L - 5, 24, 5, "d")
			if named("break|convertible"):
				circ(L - 8, -4, 6, "a")
			if named("long|thunder"):
				box(L, 12, 60, 20, "b", 2)
			if named("carousel"):
				box(42, 36, 44, 20, "l", 4)
			if ix % 2 == 1:
				rail(40, 40, L - 46)
			if named("fan"):
				line([-10, 46, -26, 56], "a", 2.5)
		"lever", "bolt":
			var L := 215.0 + ix % 5 * 11.0
			poly([-30, -26, 14, -14, L * 0.5, -12, L * 0.5, 22, 0, 22, -26, 6], "b")
			box(L * 0.3, -10, L * 0.7, 32, "b", 4)
			box(L * 0.42, 4, 54 + ix % 3 * 7, 13, "d", 3)
			if cl == "lever":
				line([52, -14, 40, -30, -24, -44, -34, -36, -22, -26], "l", 3.0)
				line([62, -14, 58, -28], "a", 2.2)
				poly([0, 22, -12, 34, -4, 38, 12, 24], "l")
			else:
				_guard(48, -12)
				var bx := L * (0.24 + ix % 4 * 0.03)
				line([bx, 8, bx - 12, -14], "l", 3.0)
				circ(bx - 13, -18, 6, "l")
				if ix % 2 == 0:
					box(L * 0.45, -34, 44, 24, "b", 3)
			if "tube_under" in tags or named("tube"):
				box(L, -9, 70, 11, "l")
			if named("twin"):
				box(L, 8, 50, 9, "l")
				box(L, 20, 50, 9, "l")
			if named("rail|chassis|match|target|anvil|heavy") or "rail_top" in tags and ix % 2 == 1:
				rail(L * 0.3, 22, L * 0.66)
			if named("ladder"):
				for i in 4:
					box(L * 0.7 + i * 10, 22, 9, 5 + i * 5, "l")
			pattern(L * 0.76, -8, L * 0.2, 26, [0, 4, 3, 6, 5, 2, 7, 1][ix % 8], 3)
		"shotgun":
			var L := 210.0 + ix % 4 * 12.0
			poly([-24, -30, 14, -16, 40, -16, 40, 24, 0, 24, -20, 4], "b")
			box(20, -16, L - 20, 40, "b", 5)
			box(L * 0.4, 2, 62, 16, "d", 4)
			_guard(46, -16)
			if "tube_under" in tags:
				box(L, -14, 80, 14, "l")
			if named("drum|scatter"):
				circ(L * 0.62, -46, 34, "l")
				circ(L * 0.62, -46, 8, "d")
			if named("cylinder|choir"):
				box(L * 0.55, -34, 54, 58, "l", 8)
			if named("twin|gorge"):
				box(L, -8, 80, 13, "l")
				box(L, 8, 80, 13, "l")
			if named("lever"):
				line([52, -16, 40, -34, -24, -46, -32, -36], "l", 3.0)
			if "rail_top" in tags:
				rail(30, 24, L - 60)
			pattern(L * 0.72, -12, L * 0.24, 30, [0, 3, 4, 5, 6, 2, 7, 1][ix % 8], 3)
		_:
			_long_receiver(cl, belt, w)
	if units > 1 and not cl in ["pistol", "revolver"]:
		for i in units:
			box(240 + ix % 3 * 8, -4 + i * 15 if units < 4 else -14 + i * 12, 44, 10, "a")
	elif units > 1:
		box(150, -14, 36, 9, "a")

func _long_receiver(cl: String, belt: bool, w: float) -> void:
	var L := 218.0 + ix % 5 * 9.0
	var H := 30.0 + ix % 3 * 4.0
	if cl == "smg":
		L = 176.0 + ix % 5 * 9.0
	if cl == "support":
		L = 262.0 + ix % 4 * 9.0
		H = 46.0
	var bull := named("bullpup|pdw|halcyon")
	# grip and magazine well
	var gx := 24.0 if not bull else 92.0
	poly([gx, -20, gx + 30, -20, gx + 16, -84, gx - 14, -80], "b")
	pattern(gx - 4, -70, 22, 40, [6, 5, 3, 7, 0][ix % 5], 3)
	_guard(gx + 32, -20)
	var mx := gx + 74.0 if not bull else 20.0
	# lower, then upper with the ejection port
	poly([-4, -18, L * 0.72, -18, L * 0.72, 4, -4, 8], "b")
	if belt:
		box(mx - 18, -62, 62, 44, "l", 5)
		box(L * 0.22, H + 2, L * 0.42, 13, "l", 4)
		for i in 5:
			box(L * 0.64 + i * 11, 10 - i * 4, 8, 13, "a", 2)
	elif "feed:drum" in tags or named("drum"):
		circ(mx + 10, -48, 30, "l")
		circ(mx + 10, -48, 7, "d")
	else:
		poly([mx, -18, mx + 38, -18, mx + 40, -38, mx + 4, -40], "l")
	match ix % 4:
		0: box(0, 2, L, H, "b", 4)
		1: poly([0, 2, L, 2, L, H - 6, L * 0.8, H + 2, 14, H + 2, 0, H - 10], "b")
		2: poly([-6, 6, 8, 2, L, 2, L, H + 2, L * 0.4, H + 2, L * 0.32, H + 8, 0, H + 2], "b")
		3: box(0, 2, L, H, "b", H * 0.42)
	box(L * 0.42, 9, 44 + ix % 3 * 7, 13, "d", 3)
	circ(L * 0.16, -4, 5, "l")
	var px := [0, 3, 1, 5, 4, 2, 6, 7][ix % 8] as int
	pattern(L * 0.74, 5, L * 0.22, H - 6, px, 3)
	if "rail_top" in tags:
		rail(10, H + 2 if ix % 4 != 2 else H + 8, L - 20)
	if cl == "smg":
		box(L, 8, 26, 15, "l", 3)
	if cl == "dmr":
		box(L, 6, 40, 20, "l", 2)
	if cl == "support":
		line([L * 0.5, H + 4, L * 0.45, H + 26, L * 0.66, H + 26, L * 0.62, H + 4], "", 2.6)
	if named("water|jacket"):
		box(L, 0, 70, 34, "l", 6)
	if named("rotary|whirlwind"):
		for i in 4:
			box(L, 2 + i * 9, 70, 6, "l")
	if named("bastion|plate|citadel|shield"):
		poly([L * 0.8, -34, L * 0.86, -40, L * 0.86, H + 28, L * 0.8, H + 22], "l")
	if named("tripod"):
		line([L * 0.6, -20, L * 0.45, -80], "l", 3.0)
		line([L * 0.6, -20, L * 0.78, -80], "l", 3.0)
	if named("fold|swing"):
		circ(-6, 14, 7, "a")
		box(-52, 8, 44, 8, "l", 3)
	if cl == "exotic":
		match ix % 5:
			0:
				for i in 5:
					arc(L * 0.8 + i * 13, 18, 20, -80, 80, "a")
			1:
				coil(L * 0.7, 18, 90, 15, 7)
			2:
				circ(L * 0.86, 18, 23, "g")
			3:
				poly([L, 0, L + 46, 8, L + 46, 28, L, 36], "a")
			4:
				circ(L * 0.2, H + 16, 13, "g")
	if w > 5.0:
		box(L * 0.8, -14, L * 0.2, 14, "l", 3)

func _barrel() -> void:
	var L: float = rec.get("ammo", {}).get("length_mm", 400.0)
	frame = 200.0 + 0.72 * L          # longer barrels look longer, and a stub is still readable
	var r := 13.0
	if named("thin|needle|pocket|light|plinker|slim|skeet"):
		r = 9.0
	if named("bull|heavy|thick|colossus|magnum|cannon|bigbore|target|overwatch"):
		r = 19.0
	if rec.get("part_family", "").contains("shotgun"):
		r = 16.0
	r *= 1.25
	# breech, then the tube
	box(0, -r * 1.5, 34, r * 3, "l", 3)
	if named("overwatch|marksman|longwalk|lancer|cannonade|hunter|trap"):
		poly([34, -r * 1.25, L * 0.45, -r * 0.8, L, -r * 0.72, L, r * 0.72, L * 0.45, r * 0.8, 34, r * 1.25], "b")
	else:
		box(34, -r, L - 34, r * 2, "b")
	var a := 34 + (L - 34) * 0.12
	var w := (L - 34) * 0.7
	if named("shroud|heat|handguard|alley"):
		box(a, -r * 1.7, w, r * 3.4, "l", 5)
		pattern(a, -r * 1.7, w, r * 3.4, 7 if named("heat|alley") else 1, 7)
	elif named("can|hush"):
		box(L * 0.45, -r * 1.9, L * 0.55, r * 3.8, "l", 6)
		pattern(L * 0.47, -r * 1.5, L * 0.5, r * 3, 2 if named("ported") else (6 if named("wrap") else 0), 6)
	elif named("port|vent|gale|compens"):
		pattern(L * 0.66, -r, L * 0.28, r * 2, 2, 5)
	elif named("bull|flut|match|target"):
		pattern(a, -r, w, r * 2, 4, 5)
	elif named("rifled|slug|bore|liner"):
		pattern(a, -r, w, r * 2, 5, 9)
	else:
		pattern(a, -r, w * 0.6, r * 2, [0, 0, 3, 4, 0, 5][ix % 6], 5)
	if named("rib|skeet|trap|field"):
		line([40, r + 9, L, r + 9], "", 2.0)
		for i in 7:
			var x := 40 + (L - 40) * i / 6.0
			line([x, r, x, r + 9])
	if named("underlug|snub|revolver") or named("magnum"):
		box(34, -r * 2.3, (L - 34) * 0.8, r * 1.2, "b", 3)
	if named("gas|piston|carbine|service|mid"):
		box(L * 0.58, r, 30, 15, "l", 2)
		line([36, r + 8, L * 0.58, r + 8], "", 1.6)
	if named("takedown|foldline|swap|switch"):
		box(L * 0.4, -r * 1.4, 24, r * 2.8, "a", 3)
	if named("thread|tactical|duty|tunable"):
		for i in 5:
			line([L + i * 5, -r * 0.7, L + i * 5, r * 0.7])
		box(L, -r * 0.7, 26, r * 1.4, "l")
	if named("standoff|breacher|crown"):
		poly([L, -r * 1.2, L + 20, -r * 1.2, L + 10, -r * 0.4, L + 20, 0, L + 10, r * 0.4, L + 20, r * 1.2, L, r * 1.2], "l")
	if named("dual|over|combo"):
		box(34, r * 1.2, L * 0.8, r * 1.4, "l")
	if named("scorch|cinder|gambler|experimental"):
		box(L * 0.9, -r * 1.1, L * 0.06, r * 2.2, "a")

func _handguard() -> void:
	var L := 190.0 + ix % 5 * 20.0
	var H := 44.0 + ix % 3 * 7.0
	if named("slim"):
		H = 32.0
	if named("long|extension"):
		L = 290.0
	frame = 300.0
	poly([0, 2, 12, -4, L - 14, -4, L, 6, L, H - 4, L - 8, H, 0, H], "b")
	pattern(L * 0.1, H * 0.2, L * 0.78, H * 0.55, [1, 2, 7, 3, 5, 6, 4, 0][ix % 8], 6)
	if not named("wrap|round|pump"):
		rail(4, H, L - 8)
	if named("pump"):
		box(L * 0.2, -14, L * 0.55, 18, "l", 5)
	if named("armor|ballistic"):
		poly([L * 0.1, -24, L * 0.9, -24, L, H + 22, 0, H + 22], "")
	if named("skirt|storm"):
		poly([10, -4, L - 10, -4, L - 30, -24, 30, -24], "l")
	if named("tool|swap|latch"):
		line([6, -4, 34, -16], "a", 3.0)
	if named("counterweight"):
		circ(L - 22, H * 0.5, 13, "a")
	if named("rail-cam|transform"):
		rail(20, -4, L - 50, -1.0)

# --- stock, grips, pads ------------------------------------------------------------------------------

func _stock() -> void:
	frame = 260.0
	if named("spacer"):
		for i in 4:
			box(i * 16, 0, 11, 110, "l", 4)
		return
	if named("cuff"):
		box(-120, 0, 120, 12, "b", 3)
		arc(-128, -6, 34, 40, 320, "l", 4.0)
		return
	var L := 210.0 + ix % 4 * 10.0
	if named("skeleton|rod|underfold|slide"):
		line([0, 30, -L, 30], "l", 3.0)
		line([0, 14, -L, -56 if named("underfold") else 14], "l", 3.0)
		box(-L - 8, -62, 14, 104, "b", 3)
		circ(-4, 22, 12, "l")
		return
	poly([0, 38, 0, 8, -58, 0, -L, -74, -L - 6, 34, -L + 14, 44], "b")
	box(-L - 16, -76, 11, 116, "l", 3)
	if named("slab|block"):
		box(-L, -40, L * 0.7, 80, "b", 4)
	if named("side|hinge|fold"):
		circ(-6, 22, 12, "a")
	if named("gel|bladder|adaptive"):
		for i in 4:
			circ(-L * 0.4 - i * 26, -4 - i * 7, 10, "g")
	elif named("piston|sleeve"):
		coil(-L * 0.6, 22, L * 0.55, 11, 8)
	elif named("pendulum|counter"):
		line([-L * 0.55, 30, -L * 0.6, -14], "", 2.0)
		circ(-L * 0.6, -18, 14, "a")
	elif named("cache|stash"):
		box(-L * 0.75, -26, 62, 32, "d", 4)
		box(-L * 0.75 + 5, -21, 52, 22, "l", 2)
	elif named("cheek|hush"):
		box(-L * 0.75, 38, L * 0.45, 15, "a", 6)
	elif named("plate|rampart|clubfoot"):
		pattern(-L * 0.9, -30, L * 0.5, 56, 2 if named("plate") else 3, 4)
		box(-L - 26, -90, 13, 142, "l", 3)
	else:
		pattern(-L * 0.85, -22, L * 0.55, 46, [4, 5, 1, 6][ix % 4], 5)

func _grip(rear: bool) -> void:
	if rear:
		var w := 44.0 + ix % 3 * 5.0
		var h := 98.0
		if named("pocket|compact"):
			h = 66.0
		poly([0, 0, w, 0, w - 12, -h * 0.4, w - 20, -h, -32, -h + 6, -10, -h * 0.4], "b")
		pattern(-14, -h * 0.8, w * 0.7, h * 0.55, [3, 6, 5, 7, 2, 4, 1, 0][ix % 8], 4)
		if named("beaver|backstrap"):
			poly([0, 0, -26, 10, -30, 2, -6, -14], "l")
		if named("thumb|shelf"):
			box(6, -16, w * 0.8, 8, "l", 3)
		if named("dial"):
			circ(-10, -30, 9, "a")
		if named("ambi|switch"):
			circ(w * 0.5, -12, 6, "a")
		if named("heel|extender"):
			box(-34, -h - 14, w + 12, 14, "l", 4)
		if named("counterweight"):
			circ(-6, -h * 0.75, 11, "a")
		return
	rail(-10, 0, 90, -1.0)
	var y := -4.0
	if named("angled|wedge|slope"):
		poly([0, y, 80, y, 64, y - 14, 10, y - (36 if named("wedge") else 48)], "b")
		pattern(12, y - 26, 38, 20, 3 + ix % 4, 4)
	elif named("ball"):
		box(28, y - 16, 14, 16, "l")
		circ(35, y - 38, 24, "b")
	elif named("loop|wrist"):
		arc(35, y - 34, 32, 60, 480, "l", 3.0)
	elif named("cradle|cup|curve|fist"):
		arc(35, y - 2 - (10 if named("cup") else 0), 38, 180, 360, "l", 5.0)
		if named("cup"):
			box(20, y - 12, 30, 12, "b", 2)
	elif named("block|slide|barricade|stop|hand"):
		box(4, y - 26 - ix % 3 * 6, 66, 26 + ix % 3 * 6, "b", 4)
		pattern(10, y - 24, 54, 20, 1 + ix % 6, 4)
		if named("slide"):
			line([0, y - 38, 70, y - 38], "a", 1.6)
		if named("thumb|stop"):
			poly([70, y, 82, y, 76, y - 34], "l")
	else:
		var h := 84.0
		if named("stub"):
			h = 44.0
		if named("reach"):
			h = 104.0
		box(20, y - 12, 32, 12, "l", 2)
		var lean := -14.0 if named("fold|flip|pivot|pistol") else 0.0
		poly([24, y - 12, 48, y - 12, 50 + lean, y - h, 22 + lean, y - h], "b")
		pattern(27 + lean * 0.5, y - h + 6, 18, h - 26, [3, 5, 6, 7, 2, 4, 1][ix % 7], 3)
		if named("fold|flip|pivot"):
			circ(36, y - 10, 8, "a")
			arc(36, y - 10, h * 0.7, 190, 240, "a")
		if named("away|barricade"):
			poly([22 + lean, y - h, 50 + lean, y - h, 58 + lean, y - h - 10, 14 + lean, y - h - 10], "l")
		if named("shock"):
			coil(24, y - h - 8, 26, 5, 5)
		if named("heat|insul"):
			for i in 3:
				line([58 + i * 7, y - h * 0.7, 62 + i * 7, y - h * 0.5, 58 + i * 7, y - h * 0.3], "a")

func _pad() -> void:
	poly([0, 0, 22, 4, 26, 60, 20, 120, 0, 124], "b")
	poly([-14 - ix % 3 * 5, 6, 0, 0, 0, 124, -14 - ix % 3 * 5, 118, -20 - ix % 3 * 5, 62], "l")
	if named("spring"):
		for i in 4:
			coil(-12, 22 + i * 26, 30, 8, 4)
	elif named("hook"):
		poly([0, 124, -46, 138, -50, 128, -14, 112], "l")
	elif named("tilt|pivot"):
		circ(10, 62, 9, "a")
		arc(10, 62, 40, 130, 230, "a")
	elif named("weight"):
		box(2, 40, 18, 44, "a", 3)
	elif named("dual"):
		line([-10, 8, -10, 116], "a", 2.0)
	else:
		pattern(1, 10, 20, 104, [6, 4, 2, 7, 3, 5][ix % 6], 3)

func _cheek() -> void:
	var L := 130.0
	var H := 24.0 + ix % 4 * 5.0
	box(-8, -10, L + 16, 10, "l", 2)
	if named("wedge"):
		poly([0, 0, L, 0, L, 12, 0, 40], "b")
	elif named("arc|swing"):
		arc(L * 0.5, -34, 72, 35, 145, "l", 6.0)
		circ(L * 0.92, -4, 7, "a")
	elif named("strap"):
		line([0, 0, 10, 28, L - 10, 28, L, 0], "l", 4.0)
		box(L * 0.4, 22, 26, 13, "a", 2)
	else:
		poly([0, 0, L, 0, L - 5, H - 6, L - 16, H, 14, H + 3, 3, H - 6], "b")
		pattern(12, 4, L - 26, H - 8, [0, 3, 6, 5, 2, 7, 4, 1][ix % 8], 6)
	if named("ratchet"):
		for i in 7:
			poly([20 + i * 12, -10, 32 + i * 12, -10, 26 + i * 12, -18], "a")
	if named("gel"):
		for i in 4:
			circ(24 + i * 26, H * 0.5, 7, "g")

func _cover() -> void:
	var L := 130.0
	box(0, 0, L, 26 if not named("low") else 14, "b", 5)
	pattern(6, 3, L - 12, 20 if not named("low") else 8, [3, 7, 1, 0, 4, 2, 6, 5][ix % 8], 7 if ix < 8 else 4)
	rail(6, 0, L - 12, -1.0)
	if named("glow|index"):
		for i in 4:
			circ(20 + i * 30, 13, 5, "a")
	if named("pocket|reserve"):
		box(40, 26, 50, 20, "l", 4)
	if named("armor"):
		poly([-6, 26, L + 6, 26, L - 6, 40, 6, 40], "l")

# --- magazines and feeds ----------------------------------------------------------------------------------

func _cap() -> float:
	return _mod("magazine_size", 20.0)

## A box magazine with its top at the origin; `curve` leans the bottom forward.
func _box_mag(x: float, h: float, w: float, curve: float, pat: int, fill := "b") -> void:
	var a := []
	var b := []
	for i in 7:
		var t := i / 6.0
		var dx := curve * t * t
		a.append_array([x + dx, -h * t])
		b = [x + w + dx + curve * 0.06 * t, -h * t - curve * 0.10 * t] + b
	poly(a + b, fill)
	for i in 3 + pat % 3:
		var t := (i + 1.0) / (4.0 + pat % 3)
		var dx := curve * t * t
		match pat % 4:
			0: line([x + dx + 3, -h * t, x + w + dx - 3, -h * t])
			1: circ(x + w * 0.5 + dx, -h * t, 3.4, "a")
			2: box(x + dx + w * 0.2, -h * t - 4, w * 0.6, 7, "d", 1)
			3: line([x + dx + 4, -h * t - 5, x + w + dx - 4, -h * t + 5])
	box(x + curve - 3, -h - 9 - curve * 0.06, w + 8, 10, "l", 2)
	for i in 2:
		box(x + 4, 1 + i * 6, w - 6 + i * 3, 5, "a", 2)

func _magazine(fam: String) -> void:
	var cap := _cap()
	if fam.contains("drum"):
		var R := clampf(28.0 + cap * 0.32, 34.0, 66.0)
		box(-14, 0, 28, 34, "l", 2)
		if named("pan|flat"):
			box(-R, -26, R * 2, 28, "b", 9)
			pattern(-R + 6, -22, R * 2 - 12, 20, 3 if named("hush") else 2, 7)
		elif named("snail"):
			circ(0, -R, R, "b")
			arc(6, -R, R * 0.68, 0, 300)
			arc(2, -R, R * 0.4, 30, 330)
			circ(0, -R, 6, "a")
		else:
			circ(0, -R, R, "b")
			circ(0, -R, R * 0.72, "")
			circ(0, -R, 8, "a" if ix % 2 == 0 else "l")
			var n := 4 + ix
			for i in n:
				var v := Vector2.from_angle(TAU * i / n)
				if ix % 3 == 0:
					circ(v.x * R * 0.5, -R + v.y * R * 0.5, 5, "d")
				else:
					line([v.x * R * 0.24, -R + v.y * R * 0.24, v.x * R * 0.68, -R + v.y * R * 0.68])
		return
	if fam.contains("helical"):
		var L := 150.0 + ix % 4 * 14.0
		var R := 18.0 + ix % 3 * 3.0
		if named("flat|ribbon"):
			R = 12.0
		box(L * 0.7, R, 26, 22, "l", 2)
		box(0, -R, L, R * 2, "b", 6)
		pattern(8, -R, L - 16, R * 2, 5 if ix % 2 == 0 else 6, 7 + ix % 4)
		if named("dual"):
			box(0, -R * 3 - 3, L, R * 2, "b", 6)
			pattern(8, -R * 3 - 3, L - 16, R * 2, 5, 8)
		box(-9, -R * 0.7, 10, R * 1.4, "l", 2)
		return
	if fam.contains("well_adapters") or fam.contains("ext_") and named("funnel"):
		poly([0, 0, 60, 0, 60 + ix % 3 * 6, -52, -ix % 3 * 6, -52], "b")
		box(10, -8, 40, 14, "l", 2)
		pattern(6, -46, 48, 32, 1 + ix % 7, 3)
		if named("funnel"):
			poly([0, -52, 60, -52, 82, -80, -22, -80], "l")
		if named("dual|universal"):
			line([30, 0, 30, -52], "a", 2.0)
		if named("lock|collar"):
			circ(62, -24, 9, "a")
		return
	if fam.contains("couplers"):
		var n := 3 if named("three|rack|carousel") else 2
		if named("end-to-end"):
			_box_mag(0, 74, 30, 0, 0)
			box(-6, -98, 44, 16, "a", 3)
			box(0, -166, 30, 68, "b", 2)
			return
		for i in n:
			_box_mag(i * 48, 100 - (ix % 3) * 10 * (i % 2), 32, 10, ix, "b" if i % 2 == 0 else "l")
		var y := -34.0 - ix % 4 * 12.0
		if named("strap"):
			line([-8, y, n * 48 + 4, y - 14], "a", 4.0)
		elif named("carousel|swing|auto"):
			circ(n * 24 - 6, y, 15, "a")
			if named("auto"):
				arc(n * 24 - 6, y, 24, 20, 300, "a")
		else:
			box(-6, y - 8, n * 48 + 4, 15, "a", 3)
		return
	var h := clampf(40.0 + cap * 3.3, 52.0, 190.0)
	var w := 34.0 if fam.contains("single") else 44.0
	if named("heavy|shell|wide|siege"):
		w *= 1.25
	if named("needle|slim"):
		w *= 0.75
	var curve := 0.0
	if named("curve|harrow|squad|stagger|twin-tier"):
		curve = 26.0
	elif ix % 4 == 2:
		curve = 10.0
	_box_mag(0, h, w, curve, ix)
	if named("split|dual"):
		line([w * 0.5, -2, w * 0.5 + curve, -h], "a", 1.6)
	if named("burst"):
		for i in 3:
			circ(w + 12, -h * 0.4 - i * 12, 3.5, "a")
	if named("sealed|trench"):
		box(-5, -16, w + 10, 8, "a", 2)

func _feed(fam: String) -> void:
	if fam.contains("tube"):
		var L := 190.0 + ix % 5 * 18.0
		var R := 11.0
		box(0, -R, L, R * 2, "b", 3)
		for i in 3 + ix % 4:
			box(14 + i * 24, -R * 0.55, 18, R * 1.1, "a", 3)
		box(L, -R * 0.8, 12, R * 1.6, "l", 2)
		if named("twin|dual"):
			box(0, R + 4, L, R * 2, "b", 3)
		if named("butt"):
			poly([0, 26, -90, 30, -94, -70, 0, -18], "l")
			if named("reservoir"):
				circ(-52, -14, 18, "a")
		if named("side"):
			for i in 5:
				box(20 + i * 26, 16, 12, 34, "a", 3)
		if named("gate"):
			box(20, -26, 54, 14, "l", 4)
		if named("pump"):
			box(70, -20, 80, 40, "l", 7)
			pattern(70, -20, 80, 40, 3, 5)
		if named("lever"):
			arc(20, -30, 24, 90, 400, "l", 3.0)
		if named("sleeve"):
			box(L * 0.45, -R - 5, 46, R * 2 + 10, "l", 3)
		if named("limit"):
			box(L * 0.55, -R, 12, R * 2, "a")
		return
	if named("rotary|cylinder|revolv|cluster"):
		var R := 42.0 + (12 if named("magnum") else 0)
		circ(0, 0, R, "b")
		var n := 5 + ix % 4
		for i in n:
			var v := Vector2.from_angle(TAU * i / n + PI / 2)
			circ(v.x * R * 0.62, v.y * R * 0.62, R * 0.21, "d" if ix % 2 == 0 else "a")
		circ(0, 0, R * 0.16, "l")
		if named("gate"):
			box(R - 6, -14, 26, 28, "l", 4)
		if named("internal"):
			line([-R - 12, -R - 6, -R - 12, R + 6, R + 12, R + 6, R + 12, -R - 6], "", 2.0)
		return
	if fam.contains("auxiliary"):
		box(0, 0, 110, 32, "b", 5)
		var n := 2 + ix % 3
		for i in n:
			circ(110 + 8, 8 + i * 15, 7, "d")
			box(12, 4 + i * 9, 40 + ix * 5 % 34, 6, "a", 2)
		if named("sidecar|pod|cassette"):
			box(20, -30, 66, 30, "l", 6)
		if named("break"):
			circ(60, 0, 9, "a")
		if named("toggle|reserve"):
			line([80, 32, 92, 52], "a", 3.0)
			circ(93, 54, 4, "a")
		if named("under"):
			_guard(20, 0, 1.2)
		return
	# internal and fixed boxes
	var w := 74.0 + ix % 3 * 10.0
	poly([0, 0, w, 0, w - 4, -46 - ix % 4 * 7, 8, -38 - ix % 3 * 6], "b")
	for i in 3:
		box(8, -8 - i * 11, w - 24, 8, "a", 3)
	if named("hinge|floor"):
		line([w - 4, -52, w + 26, -72], "l", 3.5)
		circ(w - 4, -50, 5, "a")
	if named("stagger"):
		box(20, -14, w - 24, 8, "l", 3)
	if named("cut-off"):
		line([-10, -6, w + 12, -6], "a", 2.0)
	if named("tilt"):
		poly([w, 6, w + 26, 26, w + 8, 34, w - 18, 14], "l")
	if named("throat"):
		poly([-8, 0, w + 8, 0, w + 24, 24, -24, 24], "l")

func _round(x: float, y: float, l: float, r: float, f := "a") -> void:
	poly([x, y - r, x + l * 0.62, y - r, x + l * 0.7, y - r * 0.7, x + l, y, x + l * 0.7, y + r * 0.7, x + l * 0.62, y + r, x, y + r], f)

func _belt() -> void:
	var n := 7 + ix % 3
	var r := 5.0 + (3.0 if named("tank|chain|crate|shell") else 0.0)
	var pitch := r * 2.5
	var f := "a" if ix % 2 == 0 else "l"
	if named("box|crate|pouch"):
		box(0, -72, 96, 66, "b", 12 if named("pouch") else 4)
		pattern(8, -60, 80, 44, 3 if named("crate") else (0 if named("pouch") else 4), 4)
		n = 5
		for i in n:
			_round(20 + i * 4, 4 + i * pitch * 0.8, 52, r, f)
		if named("crate"):
			line([30, -72, 30, -84, 66, -84, 66, -72], "", 2.0)
		return
	var rows := 2 if named("dual|switch") else 1
	for q in rows:
		for i in n:
			var y := -i * pitch
			var x := q * 72.0 + (sin(i * 0.8) * 16.0 if named("shoulder|cloth|quiet") else 0.0)
			_round(x, y, 60, r, f if q == 0 else "g")
			if named("cloth"):
				box(x + 14, y - pitch * 0.5, 16, pitch, "b")
			else:
				box(x + 10 + ix % 3 * 5, y - pitch * 0.62, 9, pitch * 0.8, "b", 1)
				if named("reinforced|tank"):
					box(x + 34, y - pitch * 0.62, 8, pitch * 0.8, "b", 1)

func _loader() -> void:
	if named("speedloader|moon|chime"):
		var half := named("half")
		var n := 6 if not half else 3
		circ(0, 0, 40, "b")
		for i in n:
			var v := Vector2.from_angle((TAU if not half else PI) * i / (n if not half else n - 1))
			circ(v.x * 26, v.y * 26, 9, "a")
		if half:
			box(-42, -42, 84, 38, "d")
		if named("twist"):
			circ(0, 0, 12, "l")
			line([-10, 0, 10, 0], "", 2.0)
		else:
			circ(0, 0, 8, "d")
		if named("chime"):
			arc(0, 0, 50, 20, 70, "a")
		return
	if named("pouch|hopper|packet"):
		box(0, 0, 74, 74, "b", 10 if named("pouch") else 3)
		if named("pouch|hopper"):
			poly([0, 74, 74, 74, 96, 104, -22, 104], "l")
		else:
			line([0, 74, 37, 40, 74, 74])
			line([0, 24, 74, 24], "a", 2.0)
		for i in 3:
			_round(12, 14 + i * 16, 48, 5)
		return
	if named("sleeve|belt|bandoleer"):
		if named("sleeve"):
			poly([0, 0, 130, 10, 130, 70, 0, 80], "b")
		else:
			box(0, 24, 150, 22, "b", 4)
		for i in 6:
			box(10 + i * 20, 14, 13, 48, "a", 4)
			if named("bandoleer"):
				line([10 + i * 20, 62, 23 + i * 20, 62], "", 2.5)
		return
	if named("tool"):
		box(0, 0, 40, 100, "b", 6)
		box(-34, 60, 40, 18, "l", 6)
		_round(-6, 108, 52, 7)
		return
	var n := 5 + ix % 4
	if named("en-bloc"):
		line([-6, 6, -6, -(n - 1) * 13.0 - 8, 44, -(n - 1) * 13.0 - 8], "l", 3.0)
	elif named("guide|block|triple"):
		box(-16, -(n - 1) * 13.0 - 10, 40, n * 13.0 + 8, "b", 4)
		if named("twin|triple"):
			box(60, -(n - 1) * 13.0 - 10, 12, n * 13.0 + 8, "b", 3)
	else:
		box(-5, -(n - 1) * 13.0 - 14, 9, n * 13.0 + 16, "l", 1)
	for i in n:
		_round(0, -i * 13.0, 66 - (14 if named("strip loader") else 0), 5.4, "a" if ix % 2 == 0 else "g")

func _base_plate() -> void:
	var h := 14.0 + ix % 3 * 4.0
	if named("extender|extension|grip|fold-out"):
		h = 40.0
	box(8, 0, 64, 26, "d", 2)
	line([8, 0, 8, 26], "", 1.5)
	box(0, -h, 82, h, "b", 4)
	pattern(6, -h, 70, h, [0, 3, 5, 6, 2, 4, 1, 7][ix % 8], 5)
	if named("rubber|bumper"):
		box(-5, -h - 9, 92, 10, "l", 4)
	if named("pull"):
		arc(41, -h - 10, 16, 160, 380, "a", 3.0)
	if named("fold"):
		circ(78, -4, 6, "a")
	if named("spring"):
		coil(16, 13, 50, 9, 6)
	if named("hex"):
		poly([10, -h, 72, -h, 82, -h - 12, 72, -h - 24, 10, -h - 24, 0, -h - 12], "l")
	if named("rail"):
		rail(6, -h, 70, -1.0)
	if named("weight|magnet"):
		box(24, -h + 3, 34, maxf(h - 6, 6), "a", 2)
	if named("release"):
		circ(41, -h * 0.5, 5, "a")

func _follower() -> void:
	poly([0, 0, 64, 0, 64, 12, 48, 24 + ix % 3 * 4, 6, 14], "b")
	for i in 2:
		box(6 + i * 46, -34 - ix % 3 * 6, 10, 34 + ix % 3 * 6, "l", 2)
	coil(16, -20, 32, 9, 4)
	if named("roller"):
		circ(30, 24, 9, "a")
	elif named("glow"):
		box(10, 2, 40, 9, "a", 2)
	elif named("hold"):
		box(-14, 2, 16, 9, "a", 1)
	elif named("weight"):
		box(20, -16, 26, 16, "a", 2)
	elif named("silent"):
		line([6, 17, 48, 30], "g", 3.5)
	else:
		pattern(10, 1, 42, 11, [0, 3, 5, 2][ix % 4], 4)

func _spring() -> void:
	var n := 8 + ix % 6
	var r := 13.0 + ix % 3 * 3.0
	var tap := 0.0
	var sq := 0.0
	if named("progressive|variable"):
		sq = 0.7
	if named("dual"):
		n = 8
	if named("light|match|competition"):
		r = 10.0
		n = 14
	if named("stout|overbuilt|strong|overcharge|heavy"):
		r = 20.0
		n = 7
	if named("wide"):
		r = 24.0
	if named("glass|smooth|silent"):
		tap = 0.35
	coil(0, 0, 150, r, n, tap, sq)
	if named("dual"):
		coil(150, 0, 60, r, 9)
	line([0, -r - 3, 0, r + 3], "", 2.0)
	var e := 210.0 if named("dual") else 150.0
	line([e, -r - 3, e, r + 3], "", 2.0)
	if ix % 2 == 1:
		box(-20, -4, e + 40, 8, "b", 2)
	if named("tunable|adjust"):
		box(e, -r - 4, 14, r * 2 + 8, "a", 2)
	if named("chime"):
		circ(e + 16, 0, 11, "a")
	if named("coil"):
		box(-14, -r, 13, r * 2, "l", 3)

# --- working parts --------------------------------------------------------------------------------------

func _trigger(fam: String) -> void:
	# housing outline, blade, and what sets the group apart
	var kind := 0
	if fam.contains("two_stage"):
		kind = 1
	elif fam.contains("match"):
		kind = 2
	elif fam.contains("burst"):
		kind = 3
	elif fam.contains("rhythm"):
		kind = 4
	if named("shoe"):
		poly([0, 0, 18, 0, 24, -50, 6, -60, -4, -30], "a")
		return
	var W := 92.0 + ix % 4 * 6.0
	match kind:
		0: box(0, 0, W, 34, "b", 4)
		1: poly([0, 0, W, 0, W, 24, W * 0.6, 24, W * 0.6, 38, 0, 38], "b")
		2: poly([0, 0, W, 0, W - 10, 36, 10, 36], "b")
		3: box(0, 0, W, 42, "b", 2)
		4: box(0, 0, W, 34, "b", 14)
	circ(16, 12, 4, "d")
	circ(W - 16, 12, 4, "d")
	# blade: straight, curved, wide or shaped
	var bx := W * 0.42
	match ix % 5:
		0: poly([bx, 0, bx + 14, 0, bx + 8, -24, bx + 18, -50, bx + 8, -52, bx - 4, -24], "l")
		1: poly([bx, 0, bx + 12, 0, bx + 12, -50, bx + 2, -54], "l")
		2: poly([bx, 0, bx + 15, 0, bx + 4, -20, bx + 12, -44, bx + 26, -52, bx + 6, -56, bx - 8, -24], "l")
		3: poly([bx - 2, 0, bx + 14, 0, bx + 18, -30, bx + 14, -54, bx + 4, -54, bx + 6, -30], "l")
		4:
			poly([bx, 0, bx + 12, 0, bx + 8, -46, bx, -50], "l")
			circ(bx + 5, -50, 7, "l")
	match kind:
		0:
			if ix % 2 == 0:
				poly([W * 0.55, 34, W * 0.72, 34, W * 0.84, 58, W * 0.74, 60], "l")
			else:
				box(W * 0.5, 34, 24, 10, "l", 2)
		1:
			line([bx + 26, -6, bx + 26, -46], "a")
			line([bx + 26 + 7 + ix % 3 * 3, -6, bx + 26 + 7 + ix % 3 * 3, -46], "a")
		2:
			circ(W * 0.7, 20, 9, "a")
			circ(W * 0.7, 20, 4, "d")
		3:
			for i in 2 + ix % 3:
				circ(20 + i * 14, 30, 4.5, "a")
		4:
			var pts := []
			for i in 9:
				pts.append_array([10 + i * (W - 20) / 8.0, 17 + 9 * sin(i * (1.0 + ix % 3 * 0.5))])
			line(pts, "a", 1.6)
	if named("shield|guard"):
		_guard(bx - 14, 0, 1.6)
	if named("seal|dirt"):
		box(-4, -6, W + 8, 6, "a", 2)
	if named("dial|tuned|variable"):
		circ(W + 6, 18, 9, "l")
	if named("roll"):
		circ(bx + 6, -4, 6, "a")
	if named("spring|reset"):
		coil(W * 0.55, 42, 36, 6, 5)
	if named("heavy"):
		box(W * 0.05, 34, W * 0.4, 12, "l", 2)

func _selector() -> void:
	circ(0, 0, 24, "b")
	circ(0, 0, 9, "l")
	var ang := deg_to_rad([200, 160, 230, 180, 140][ix % 5])
	var L := 46.0
	if named("short"):
		L = 32.0
	if named("extender|paddle"):
		L = 62.0
	var v := Vector2.from_angle(ang)
	var p := Vector2(-v.y, v.x) * (5.0 + ix % 3 * 2.0)
	if named("crossbolt|push"):
		ops.clear()
		box(-40, -11, 80, 22, "b", 5)
		box(-52, -8, 14, 16, "a", 2)
		box(-14, -22, 28, 44, "l", 3)
		return
	if named("grip safety|dead-man"):
		ops.clear()
		poly([0, 0, 34, 0, 20, -90, -18, -86], "b")
		poly([-2, -8, -18, -16, -34, -76, -18, -80], "a")
		if named("dead"):
			circ(14, -20, 6, "a")
		return
	if named("tang"):
		ops.clear()
		poly([-60, 0, 60, 0, 40, 22, -44, 14], "b")
		box(-18, 14, 34, 14, "a", 4)
		pattern(-16, 15, 30, 12, 3, 3)
		return
	poly([-p.x, -p.y, v.x * L - p.x * 0.6, v.y * L - p.y * 0.6, v.x * L + p.x * 0.6, v.y * L + p.y * 0.6, p.x, p.y], "l")
	if named("paddle|extender"):
		circ(v.x * L, v.y * L, 12, "l")
	var stops := 3 if named("tri|mode") else 2
	for i in stops:
		var a := deg_to_rad(20 + i * 35)
		circ(cos(a) * 36, sin(a) * 36, 4, "a" if i % 2 == ix % 2 else "l")
	if named("ambi"):
		poly([p.x, p.y, -v.x * L + p.x * 0.6, -v.y * L + p.y * 0.6, -v.x * L - p.x * 0.6, -v.y * L - p.y * 0.6, -p.x, -p.y], "l")
	if named("key|lock|owner"):
		circ(0, 3, 4, "a")
		line([0, 2, 0, -7], "a", 2.0)
	if named("illum|glow"):
		arc(0, 0, 30, 0, 360, "a", 2.0)
	if named("decock"):
		arc(0, 0, 44, 250, 320, "a", 1.6)
	if named("sprint"):
		line([22, -30, 34, -38, 22, -46], "a", 2.0)

func _charging() -> void:
	var L := 120.0 + ix % 3 * 14.0
	if named("side|mirror|bolt-knob|weighted|pump"):
		box(0, 0, 100, 26, "b", 5)
		box(20, 8, 60, 10, "d", 3)
		line([60, 13, 60 + 10 * (ix % 3 - 1), 52], "l", 4.0)
		circ(60 + 10 * (ix % 3 - 1), 58, 9.0 + (6 if named("weight") else 0), "a" if named("weight|match") else "l")
		if named("pump"):
			box(-60, -6, 52, 38, "l", 6)
		if named("mirror"):
			poly([88, 13, 104, 30, 112, 22, 100, 6], "a")
		return
	box(0, -6, L, 12, "b", 2)
	var gw := 26.0
	if named("over|extender|seat"):
		gw = 42.0
	if named("nub|compact"):
		gw = 15.0
	poly([-14, -gw, 4, -gw, 10, -8, 10, 8, 4, gw, -14, gw, -20, 0], "l")
	pattern(-14, -gw, 14, gw * 2, 3, 2)
	pattern(24, -6, L - 34, 12, [0, 1, 2, 5, 3][ix % 5], 4)
	if named("fold"):
		circ(6, 0, 6, "a")
	if named("latch|hold|ratchet"):
		poly([L * 0.4, 6, L * 0.55, 6, L * 0.5, 20], "a")
		if named("ratchet"):
			poly([L * 0.6, 6, L * 0.75, 6, L * 0.7, 20], "a")
	if named("quiet"):
		box(L - 16, -9, 14, 18, "g", 4)

func _release() -> void:
	# a lever plate on its pivot
	var w := 30.0 + ix % 4 * 6.0
	var h := 26.0 + ix % 3 * 8.0
	if named("wide|extended|paddle"):
		w = 58.0
	if named("slim|flush"):
		h = 14.0
	line([0, 0, 60 + ix % 3 * 8, -6 - ix % 4 * 5], "l", 5.0)
	circ(30, -3, 7, "b")
	if named("triangle"):
		poly([-34, -24, 8, 0, -34, 26], "b")
	elif named("thumb|heel|button"):
		circ(-12, 0, 20, "b")
		pattern(-26, -14, 28, 28, 6, 3)
	else:
		box(-w, -h * 0.5, w + 4, h, "b", 4 + ix % 3 * 2)
		pattern(-w, -h * 0.5, w, h, [3, 5, 6, 2, 0, 4, 7][ix % 7], 3)
	if named("ambi|twin|mirror"):
		box(66, -h * 0.5 - 6, w, h, "b", 4)
	if named("lock|fail|latch"):
		box(18, 4, 22, 13, "a", 3)
	if named("auto|drop"):
		line([-12, -h * 0.5 - 6, -12, -h * 0.5 - 28], "a", 2.0)
		line([-20, -h * 0.5 - 19, -12, -h * 0.5 - 28, -4, -h * 0.5 - 19], "a", 2.0)
	if named("two|staged"):
		line([10, 12, 10, 24], "a", 2.0)
		line([18, 12, 18, 24], "a", 2.0)
	if named("hold"):
		box(56, -22, 16, 12, "a", 2)
	if named("quiet|silent"):
		box(-w - 6, -h * 0.5, 7, h, "g", 2)

func _buffer() -> void:
	var L := 130.0
	var R := 17.0
	box(0, -R, L, R * 2, "b", 4)
	box(L, -R - 6, 11, R * 2 + 12, "l", 2)
	box(-12, -R * 0.6, 13, R * 1.2, "l", 2)
	if named("flywheel"):
		circ(L * 0.45, 0, 29, "l")
		circ(L * 0.45, 0, 8, "a")
	elif named("hydraulic"):
		box(18, -9, 58, 18, "g", 2)
		line([76, 0, L, 0], "", 2.5)
	elif named("stack|weight"):
		for i in 4 if named("weight") else 6:
			box(14 + i * 19, -12, 13, 24, "a" if named("weight") else "l", 2)
	elif named("dual"):
		box(12, -12, 46, 24, "a", 3)
		box(68, -12, 46, 24, "l", 3)
	elif named("tungsten"):
		box(20, -10, 86, 20, "a", 3)
	elif named("sleeve|adaptive"):
		box(26, -R - 6, 70, R * 2 + 12, "l", 4)
	elif named("extender"):
		box(-60, -R + 4, 48, R * 2 - 8, "l", 2)
	elif named("snap"):
		coil(12, 0, 100, 12, 8)
	else:
		pattern(10, -R, L - 20, R * 2, [2, 3, 5, 4, 7][ix % 5], 5)

func _bolt() -> void:
	var L := 150.0
	var R := 17.0 + ix % 3 * 2.0
	box(0, -R, L, R * 2, "b", 4)
	box(L, -R * 0.7, 26, R * 1.4, "l", 1)
	for i in 3:
		box(L + 14, -R * 0.7 + i * R * 0.5, 12, R * 0.28, "d")
	if named("quick|throw"):
		line([24, 0, 8, -46], "l", 4.0)
		circ(7, -50, 9, "a")
	if named("cam|rotating"):
		arc(L * 0.5, 0, R * 0.8, 20, 200, "a", 3.0)
	elif named("dual"):
		box(14, -10, 46, 20, "a", 3)
		box(72, -10, 46, 20, "l", 3)
	elif named("tungsten"):
		box(20, -9, 92, 18, "a", 3)
	elif named("float"):
		box(16, -R - 8, 90, R * 2 + 16, "", 6)
	elif named("strip"):
		line([L * 0.5, -R, L * 0.5, R], "a", 2.0)
		box(L * 0.5 - 8, R, 16, 8, "a", 2)
	else:
		pattern(12, -R, L - 30, R * 2, [4, 3, 5, 2, 1, 6, 7][ix % 7], 5)

func _hammer() -> void:
	if named("striker"):
		box(0, -7, 110, 14, "b", 2)
		box(110, -2.5, 34, 5, "l")
		coil(14, 0, 60, 12, 6)
		if named("block"):
			box(84, -26, 14, 52, "a", 2)
		else:
			box(-10, -14, 12, 28, "l", 3)
		return
	circ(0, 0, 13, "l")
	circ(0, 0, 5, "d")
	poly([-9, 9, 10, 9, 18, 52, 40, 62, 38, 78, -6, 76, -10, 50], "b")
	if not named("spurless"):
		poly([-6, 76, -30 - (22 if named("extender") else ix % 4 * 5), 88, -26, 74, -9, 60], "l")
	if named("weight"):
		circ(12, 62, 9, "a")
	if named("dead"):
		for i in 5:
			circ(-1 + i % 3 * 9, 56 + i / 3 * 10, 3, "a")
	if named("cock"):
		arc(0, 0, 92, 60, 105, "a", 1.6)
	if named("double"):
		arc(0, 0, 92, 30, 110, "a", 1.6)
		arc(0, 0, 100, 30, 110, "a", 1.6)

func _gas() -> void:
	var L := 150.0
	box(-10, -22, L + 30, 14, "l", 1)
	if named("piston|short"):
		box(0, 0, 60, 20, "b", 3)
		box(60, 5, L - 60, 10, "l", 2)
		if named("dual"):
			box(0, 24, 60, 20, "b", 3)
			box(60, 29, L - 60, 10, "l", 2)
	else:
		line([0, 8 + ix % 3 * 4, L - 20, 8 + ix % 3 * 4], "", 4.0)
	box(L - 24, -26, 34, 48 + ix % 3 * 6, "b", 3)
	if named("adjust|valve|reg"):
		circ(L - 7, 30, 11, "a")
		line([L - 7, 30, L - 1, 37], "", 2.0)
	if named("heat|sink"):
		for i in 6:
			box(8 + i * 18, -2, 7, 34, "l")
	if named("over"):
		for i in 3:
			line([L + 14, -6 + i * 12, L + 34, -6 + i * 12], "a", 2.5)
	if named("under"):
		line([L + 14, 6, L + 28, 6], "a", 1.2)
	if named("quiet"):
		box(L + 10, -8, 22, 26, "g", 5)
	if named("burst"):
		for i in 3:
			circ(20 + i * 18, 26, 5, "a")
	if named("mid"):
		circ(L * 0.5, -15, 5, "a")

func _port() -> void:
	box(-14, -14, 148, 74, "b", 8)
	box(10, 6, 100, 34, "d", 7)
	if named("top"):
		box(20, 52, 80, 18, "d", 4)
	if named("dust|seal"):
		poly([10, 6, 110, 6, 122, -26, -2, -26], "l")
	elif named("catch"):
		poly([10, 6, 110, 6, 100, -44, 60, -58, 20, -44], "l")
		pattern(20, -40, 80, 40, 6, 5)
	elif named("vent|heat"):
		pattern(6, 42, 108, 16, 1, 6)
	elif named("magnet"):
		arc(60, 24, 16, 180, 360, "a", 5.0)
	if named("forward|kick|top|hold|standard"):
		var a: float = {"f": 20.0, "k": 65.0, "t": 95.0, "h": 150.0, "s": 45.0}[nm[0]]
		var v := Vector2.from_angle(deg_to_rad(a))
		line([60, 24, 60 + v.x * 62, 24 + v.y * 62], "a", 2.4)
		circ(60 + v.x * 62, 24 + v.y * 62, 7, "a")

func _chamber() -> void:
	# cutaway: a block with the round (or rounds) it takes
	box(0, -34, 130, 68, "b", 6)
	box(0, -20, 122, 40, "d")
	var n := 1
	if named("twin"):
		n = 2
	if named("triple|quarter"):
		n = 3
	for i in n:
		var l := 100.0 - i * 24.0
		if named("carbine|step"):
			l = 70.0
		var y := 0.0 if n == 1 else lerpf(-12.0, 12.0, float(i) / (n - 1))
		_round(6, y, l, (14.0 if n == 1 else 22.0 / n), ["a", "g", "l"][i])
	if named("step"):
		line([78, -20, 78, -10, 122, -10], "", 2.0)
	if named("bridge|any"):
		line([10, 27, 114, 27], "a", 1.6)
		line([18, 31, 10, 27, 18, 23], "a", 1.6)
		line([106, 31, 114, 27, 106, 23], "a", 1.6)
	if named("heavy"):
		box(0, 34, 130, 9, "l", 2)
	if named("quarter"):
		box(40, 34, 50, 12, "l", 2)

func _cassette() -> void:
	var W := 104.0 + ix % 3 * 8.0
	box(0, 0, W, 56, "b", 5)
	circ(16, 14, 5, "d")
	circ(W - 16, 14, 5, "d")
	poly([W * 0.4, 0, W * 0.4 + 12, 0, W * 0.4 + 16, -34, W * 0.4 + 4, -36], "l")
	if named("smart"):
		box(22, 24, W - 44, 24, "g", 3)
		line([30, 34, 42, 34, 48, 42, 56, 28, 62, 34, 74, 34], "a", 1.4)
	elif named("dial|governor|cadence"):
		circ(W * 0.5, 34, 16, "l")
		line([W * 0.5, 34, W * 0.5 + 9, 45], "a", 2.5)
		for i in 3:
			var v := Vector2.from_angle(deg_to_rad(40 + i * 50))
			circ(W * 0.5 + v.x * 22, 34 + v.y * 22, 2.5, "a")
	else:
		pattern(26, 22, W - 52, 26, [0, 2, 3, 1, 4, 5, 6, 7][ix % 8], 4)
	if named("dual|mode"):
		line([W * 0.75, 56, W * 0.83, 74], "a", 3.0)
	if named("swap"):
		arc(W * 0.5, 60, 16, 0, 180, "a", 3.0)

func _unit() -> void:
	# one fire unit per barrel: breech blocks with their bores, seen from the side and the front
	var n := maxi(1, int(rec.get("fire_unit_slots", 0)))
	if named("pair|duet"):
		n = 2
	if named("triple"):
		n = 3
	if named("pepper"):
		n = 5
	if named("stack"):
		for i in 2:
			box(0, i * 24, 150, 18, "b", 3)
			circ(170, 9 + i * 24, 9, "d")
		return
	if n == 1:
		box(0, 0, 60, 40, "b", 4)
		box(60, 11, 90, 18, "l")
		if named("breech"):
			circ(60, 4, 9, "a")
			poly([-10, 0, 0, 40, -26, 34], "l")
		elif named("tube"):
			box(60, -8, 90, 12, "l")
		elif named("belt"):
			for i in 5:
				_round(4 + i * 2, -8 - i * 11, 46, 4)
		elif named("cylinder"):
			box(14, -8, 40, 56, "l", 7)
			line([18, 10, 50, 10])
			line([18, 30, 50, 30])
		else:
			box(12, -34, 26, 34, "l", 2)
		return
	box(0, 0, 50, 50, "b", 5)
	for i in n:
		var a := TAU * i / n + PI / 2
		var v := Vector2.from_angle(a) * 20.0 if n > 2 else Vector2((i * 2 - 1) * 14.0, 0)
		circ(110 + v.x, 25 + v.y, 13 if n < 5 else 10, "l")
		circ(110 + v.x, 25 + v.y, 7 if n < 5 else 5, "d")
	line([50, 25, 72, 25], "", 2.0)
	if named("coach"):
		box(8, 50, 34, 10, "a", 3)
	if named("hunter|break"):
		circ(25, 0, 9, "a")
	if named("rimfire"):
		pattern(4, 8, 40, 34, 6, 3)

# --- accessories --------------------------------------------------------------------------------------------

func _light(laser: bool) -> void:
	var L := 74.0 + ix % 4 * 8.0
	var R := 13.0 + ix % 3 * 2.0
	rail(8, R + 9, 46, 1.0)
	box(14, R, 34, 9, "l", 1)
	if laser:
		box(0, -R, L, R * 2, "b", 4)
		circ(L * 0.3, 0, 6, "l")
		box(L, -4, 6, 8, "a")
		if named("fan|spread"):
			for i in 4:
				line([L + 6, 0, L + 60, -24 + i * 16], "a", 1.4)
		elif named("pulse|strobe"):
			for i in 4:
				line([L + 10 + i * 14, 0, L + 18 + i * 14, 0], "a", 2.2)
		elif named("rainbow"):
			for i in 3:
				line([L + 6, -5 + i * 5, L + 60, -5 + i * 5], ["a", "g", "l"][i], 1.6)
		else:
			line([L + 6, 0, L + 60, 0], "g" if named("green|ir ") else "a", 1.8)
		if named("range|ping"):
			arc(L + 62, 0, 9, 0, 360, "a")
		if named("combo"):
			box(0, -R - 26, L * 0.9, 24, "b", 5)
			poly([L * 0.9, -R - 24, L * 1.12, -R - 32, L * 1.12, -R + 4, L * 0.9, -R - 4], "l")
		if named("grip|frame|clip|guard"):
			box(6, -R - 26, 24, 27, "l", 3)
		pattern(L * 0.45, -R, L * 0.45, R * 2, ix % 5 + 1, 3)
		return
	var bell := 1.35
	if named("flood|beacon|solar"):
		bell = 1.9
	if named("pin|micro"):
		bell = 1.05
		L *= 0.75
	box(0, -R, L, R * 2, "b", 3)
	box(-9, -R * 0.8, 10, R * 1.6, "l", 3)
	pattern(8, -R, L * 0.6, R * 2, [6, 3, 5, 4, 7, 2, 1][ix % 7], 4)
	poly([L, -R, L + 20, -R * bell, L + 20, R * bell, L, R], "l")
	box(L + 20, -R * bell + 1, 4, R * bell * 2 - 2, "a" if named("red|beacon|strobe") else "g")
	if named("strobe"):
		for i in 3:
			line([L + 32 + i * 10, -14, L + 32 + i * 10, 14], "a", 1.6)
	elif not named("infra|ir "):
		var s := 0.25 if named("pin") else 0.8
		line([L + 30, R * s, L + 54, R * s * 2], "a")
		line([L + 30, 0, L + 58, 0], "a")
		line([L + 30, -R * s, L + 54, -R * s * 2], "a")
	if named("solar"):
		box(4, -R - 7, L * 0.8, 6, "g")

func _bipod() -> void:
	rail(-22, 8, 44, 1.0)
	box(-20, -6, 40, 14, "b", 3)
	var h := 92.0
	if named("tall"):
		h = 128.0
	if named("stub"):
		h = 48.0
	var s := h * 0.42
	var tilt := 14.0 if named("cant") else 0.0
	var legs := [-1, 1] if not named("tripod") else [-1, 0, 1]
	for d in legs:
		var ex: float = d * s + tilt
		var ey: float = -h + (tilt * d)
		line([d * 12, -6, ex, ey], "l", 4.0)
		if named("tall|spring"):
			line([lerpf(d * 12, ex, 0.5), lerpf(-6, ey, 0.5), ex, ey], "a" if named("spring") else "", 2.0)
		box(ex - 9, ey - 6, 18, 7, "b", 2)
	if named("swivel"):
		circ(0, 0, 10, "a")
	if named("fold"):
		arc(0, -6, 50, 215, 325, "a")
	if named("shield"):
		poly([-52, -60, 52, -60, 60, 30, -60, 30], "")

func _sling() -> void:
	# strap loop with its hardware
	var pts := []
	var k := 34.0 + ix % 4 * 6.0
	for i in 13:
		var t := i / 12.0
		pts.append_array([t * 170.0, -sin(t * PI) * k - (8.0 * sin(t * TAU * 3) if named("bungee") else 0.0)])
	line(pts, "l", 7.0 if named("battle|haul|wide") else 4.5)
	circ(0, 4, 8, "")
	if not named("single"):
		circ(170, 4, 8, "")
	else:
		box(162, -8, 16, 18, "a", 3)
	if named("haul|pack"):
		box(50, -k - 22, 70, 20, "b", 7)
	if named("battle|competition"):
		box(76, -k - 8, 20, 15, "a", 2)
	if named("silent"):
		box(60, -k - 7, 50, 13, "g", 5)
	if named("pack"):
		box(66, -k - 48, 38, 28, "b", 4)
	if named("compet"):
		arc(40, -k - 6, 22, 180, 360, "l", 3.0)

func _novelty() -> void:
	box(-6, 14, 40, 8, "l", 1)
	var L := 78.0 + ix % 3 * 12.0
	box(0, -14, L, 28, "b", 7)
	poly([L, -14, L + 24, -24, L + 24, 24, L, 14], "l")
	match ix % 8:
		0:
			for i in 3:
				circ(L + 38 + i * 13, -10 + i * 13 % 26, 6 + i, "g")
		1:
			for i in 7:
				box(L + 32 + i * 8, -20 + i * 17 % 42, 5, 5, ["a", "g", "l"][i % 3])
		2: _round(L + 28, 0, 48, 11, "a")
		3: circ(L + 44, 0, 13, "g")
		4:
			for i in 5:
				var v := Vector2.from_angle(i * TAU / 5)
				line([L + 46 + v.x * 5, v.y * 5, L + 46 + v.x * 17, v.y * 17], "a", 2.0)
		5:
			for i in 4:
				circ(L + 40 + i * 9, -8 + i * 11 % 20, 5, "a")
		6:
			circ(L + 44, 6, 12, "l")
			circ(L + 58, 0, 14, "l")
			circ(L + 46, -9, 10, "l")
		7:
			for i in 3:
				arc(L + 24, 0, 14 + i * 11, -40, 40, "a", 1.8)

func _gadget(fam: String) -> void:
	if fam.contains("sleeves"):
		var L := 130.0
		if named("lanyard|tether"):
			line([0, 0, 20, 26, 44, -8, 70, 24, 96, 0], "l", 4.0)
			circ(-8, -2, 9, "")
			box(94, -9, 20, 18, "a", 3)
			return
		if named("cap"):
			box(0, -22, 34, 44, "b", 8)
			box(34, -16, 10, 32, "l", 2)
			return
		box(0, -24, L, 48, "b", 10)
		pattern(10, -20, L - 20, 40, [0, 3, 6, 7, 5, 4, 1, 2][ix % 8], 6)
		box(-6, -18, 8, 36, "l", 3)
		box(L - 2, -18, 8, 36, "l", 3)
		return
	if fam.contains("optic_add"):
		if named("cloth"):
			poly([0, 0, 70, 8, 64, 72, 6, 64], "g")
			pattern(12, 14, 46, 44, 6, 4)
			return
		if named("level"):
			box(0, 0, 90, 26, "b", 9)
			box(12, 6, 66, 14, "g", 6)
			circ(46, 13, 5, "l")
			return
		if named("cell"):
			box(0, 0, 46, 40, "b", 5)
			circ(23, 20, 13, "a")
			return
		circ(0, 0, 40, "b")
		circ(0, 0, 30, "g")
		if named("hood|eyecup|skirt"):
			poly([34, 22, 84, 34 - ix % 3 * 8, 84, -34 + ix % 3 * 8, 34, -22], "l")
			pattern(42, -20, 36, 40, 3 if named("eyecup") else 4, 3)
		if named("flip"):
			circ(46, 46, 26, "l")
			circ(24, 26, 5, "a")
		if named("glint|screen"):
			pattern(-22, -22, 44, 44, 6, 4)
		if named("fog|coat"):
			line([-18, -8, 0, 14, 16, 18], "l", 2.0)
			line([-10, -18, 12, 4], "l", 2.0)
		if named("scratch"):
			arc(0, 0, 35, 0, 360, "a", 2.0)
		return
	if fam.contains("capacity"):
		_box_mag(0, 96, 40, 6, 0)
		if named("window"):
			box(12, -84, 18, 70, "g", 4)
		elif named("digital"):
			box(4, -64, 36, 24, "g", 2)
			line([12, -52, 18, -52], "a", 2.0)
			line([26, -46, 26, -58], "a", 2.0)
		elif named("click"):
			circ(24, -50, 13, "a")
		elif named("tracer"):
			for i in 3:
				circ(22, -72 + i * 12, 4, "a")
		elif named("notch"):
			for i in 6:
				line([30, -84 + i * 12, 44, -84 + i * 12], "a", 2.0)
		else:
			for i in 3:
				box(2, -70 + i * 18, 38, 9, ["a", "g", "l"][i])
		return
	# electronic modules
	rail(6, -3, 60, -1.0)
	box(0, 0, 76, 42, "b", 6)
	if named("counter|tracker"):
		box(10, 10, 56, 24, "g", 3)
		for i in 3 if named("counter") else 5:
			box(16 + i * 10, 14, 5, 6 + i * 3, "a")
	elif named("gyro"):
		circ(38, 21, 15, "l")
		line([18, 10, 58, 32], "a", 2.0)
	elif named("cooler"):
		circ(38, 21, 16, "d")
		for i in 4:
			var v := Vector2.from_angle(i * TAU / 4 + 0.4) * 13.0
			line([38, 21, 38 + v.x, 21 + v.y], "g", 4.0)
	elif named("ping"):
		for i in 3:
			arc(76, 21, 12 + i * 9, -45, 45, "a", 1.8)
	elif named("flag"):
		line([38, 42, 38, 92], "", 2.0)
		poly([38, 92, 88, 82, 38, 68], "a")
	elif named("owner|lock"):
		circ(38, 24, 9, "a")
		poly([34, 20, 42, 20, 45, 6, 31, 6], "a")
	else:
		box(14, 42, 48, 14, "l", 3)
		line([22, 12, 54, 30], "a", 2.0)

# --- marks ----------------------------------------------------------------------------------------------------

## Small theme icon, drawn in a square.
static func draw_mark(ci: CanvasItem, mark: String, r: Rect2, col: Color) -> void:
	var s := r.size.x
	var o := r.position
	var w := maxf(1.0, s * 0.1)
	var P := func(a: Array) -> PackedVector2Array:
		var out := PackedVector2Array()
		for i in range(0, a.size(), 2):
			out.append(o + Vector2(a[i], a[i + 1]) * s)
		return out
	var C := func(x: float, y: float, rad: float) -> void:
		ci.draw_circle(o + Vector2(x, y) * s, rad * s, col, true, -1.0, true)
	var A := func(x: float, y: float, rad: float, a0: float, a1: float) -> void:
		ci.draw_arc(o + Vector2(x, y) * s, rad * s, a0, a1, 16, col, w, true)
	var L := func(a: Array) -> void:
		ci.draw_polyline(P.call(a), col, w, true)
	match mark:
		"heat": ci.draw_colored_polygon(P.call([0.5, 0.0, 0.62, 0.3, 0.8, 0.22, 0.88, 0.65, 0.68, 0.95, 0.32, 0.95, 0.12, 0.65, 0.3, 0.4]), col)
		"quiet":
			ci.draw_colored_polygon(P.call([0.05, 0.35, 0.25, 0.35, 0.5, 0.1, 0.5, 0.9, 0.25, 0.65, 0.05, 0.65]), col)
			L.call([0.65, 0.35, 0.95, 0.65])
			L.call([0.95, 0.35, 0.65, 0.65])
		"weight":
			ci.draw_colored_polygon(P.call([0.25, 0.35, 0.75, 0.35, 0.95, 0.95, 0.05, 0.95]), col)
			A.call(0.5, 0.22, 0.14, 0.0, TAU)
		"feather":
			L.call([0.1, 0.95, 0.85, 0.1])
			ci.draw_colored_polygon(P.call([0.9, 0.05, 0.85, 0.5, 0.45, 0.75, 0.3, 0.6, 0.5, 0.2]), col)
		"fast":
			L.call([0.1, 0.15, 0.45, 0.5, 0.1, 0.85])
			L.call([0.5, 0.15, 0.85, 0.5, 0.5, 0.85])
		"lock":
			ci.draw_colored_polygon(P.call([0.15, 0.45, 0.85, 0.45, 0.85, 0.95, 0.15, 0.95]), col)
			A.call(0.5, 0.42, 0.24, PI, TAU)
		"dial":
			A.call(0.5, 0.55, 0.38, 0.0, TAU)
			L.call([0.5, 0.55, 0.75, 0.3])
		"target":
			A.call(0.5, 0.5, 0.42, 0.0, TAU)
			C.call(0.5, 0.5, 0.16)
		"water": ci.draw_colored_polygon(P.call([0.5, 0.0, 0.78, 0.5, 0.74, 0.82, 0.5, 0.98, 0.26, 0.82, 0.22, 0.5]), col)
		"shield": ci.draw_colored_polygon(P.call([0.5, 0.0, 0.92, 0.15, 0.85, 0.65, 0.5, 1.0, 0.15, 0.65, 0.08, 0.15]), col)
		"burst":
			for i in 3:
				C.call(0.17 + i * 0.33, 0.5, 0.13)
		"pair":
			C.call(0.27, 0.5, 0.21)
			A.call(0.73, 0.5, 0.18, 0.0, TAU)
		"screen":
			L.call([0.05, 0.15, 0.95, 0.15, 0.95, 0.75, 0.05, 0.75, 0.05, 0.15])
			L.call([0.25, 0.6, 0.45, 0.35, 0.6, 0.52, 0.78, 0.3])
			L.call([0.3, 0.95, 0.7, 0.95])
		"glow":
			C.call(0.5, 0.5, 0.2)
			for i in 8:
				var v := Vector2.from_angle(i * TAU / 8)
				L.call([0.5 + v.x * 0.32, 0.5 + v.y * 0.32, 0.5 + v.x * 0.48, 0.5 + v.y * 0.48])
		"flip":
			A.call(0.5, 0.65, 0.4, PI, TAU)
			ci.draw_colored_polygon(P.call([0.72, 0.6, 1.0, 0.6, 0.88, 0.9]), col)
		"cycle":
			A.call(0.5, 0.5, 0.38, 0.6, TAU - 0.4)
			ci.draw_colored_polygon(P.call([0.72, 0.3, 1.0, 0.3, 0.92, 0.6]), col)
		"air":
			for i in 3:
				L.call([0.05, 0.25 + i * 0.27, 0.3, 0.15 + i * 0.27, 0.6, 0.32 + i * 0.27, 0.95, 0.2 + i * 0.27])
		"small":
			L.call([0.0, 0.2, 0.3, 0.5, 0.0, 0.8])
			L.call([1.0, 0.2, 0.7, 0.5, 1.0, 0.8])
		"long":
			L.call([0.25, 0.25, 0.0, 0.5, 0.25, 0.75])
			L.call([0.75, 0.25, 1.0, 0.5, 0.75, 0.75])
			L.call([0.0, 0.5, 1.0, 0.5])
		"dust":
			for p in [[0.2, 0.3], [0.55, 0.2], [0.85, 0.45], [0.35, 0.65], [0.7, 0.8], [0.12, 0.85]]:
				C.call(p[0], p[1], 0.09)
		"soft":
			for i in 2:
				A.call(0.27 + i * 0.46, 0.6, 0.23, PI, TAU)
			L.call([0.04, 0.8, 0.96, 0.8])
		"leaf":
			ci.draw_colored_polygon(P.call([0.05, 0.95, 0.12, 0.4, 0.5, 0.08, 0.95, 0.05, 0.92, 0.5, 0.6, 0.88]), col)
		"star":
			var a := []
			for i in 10:
				var v := Vector2.from_angle(-PI / 2 + i * TAU / 10) * (0.5 if i % 2 == 0 else 0.21)
				a.append_array([0.5 + v.x, 0.52 + v.y])
			ci.draw_colored_polygon(P.call(a), col)
