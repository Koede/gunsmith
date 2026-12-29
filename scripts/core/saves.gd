class_name Saves
extends RefCounted
## Builds on disk (user://builds/<id>.json, with a photo <id>.png), the build left on the bench, and build codes: the same
## build as a line of text to pass on. Whatever is read here may be old or made by hand, so it is cleaned before use.

const VERSION := 1
const CODE_HEAD := "GS1-"
const MAX_PARTS := 300
const MAX_DEPTH := 80
const NAME_MAX := 32

static var dir := "user://builds/"          # tests point this elsewhere
static var trouble := ""                 # what the last read had to leave out, in words
static var _lost := 0
static var bench_file := "user://bench.json"

static func pack(build: Build, name := "") -> Dictionary:
	return {"schema_version": VERSION, "name": name, "finish": build.default_finish, "root": build.to_dict(),
		"stash": build.stash.map(func(e): return {"tree": build.to_dict(e["node"]), "reason": e["reason"], "path": e.get("path", [])}),
		"updated": int(Time.get_unix_time_from_system())}

## The build in a record, or null when there is no receiver to start from.
static func unpack(d) -> Build:
	trouble = ""
	_lost = 0
	if not d is Dictionary:
		return null
	var budget := [MAX_PARTS]
	var tree := _clean(d.get("root"), 0, budget)
	if tree.is_empty() or PartDB.get_part(tree["id"]).get("category", "") != "receiver":
		return null
	var b := Build.new()
	b.root = b.from_dict(tree)
	var fin = d.get("finish", "")
	if fin is String and Mats.finishes.has(fin):
		b.default_finish = fin
	if _lost > 0:
		trouble = "%d part%s no longer in the game and left out." % [_lost, " is" if _lost == 1 else "s are"]
	var shelf = d.get("stash", [])
	if shelf is Array:
		for i in range(shelf.size() - 1, -1, -1):          # what came off last matters most, should the room run out
			var e = shelf[i]
			var t := _clean(e.get("tree") if e is Dictionary else null, 0, budget)
			if not t.is_empty():
				b.stash.push_front({"node": b.from_dict(t), "reason": str(e.get("reason", "")), "path": e["path"] if e.get("path") is Array else []})
	return b

## Only known parts, in places the part they sit on really has.
static func _clean(d, depth: int, budget: Array) -> Dictionary:
	if not d is Dictionary or not d.get("id") is String or depth > MAX_DEPTH or budget[0] <= 0:
		return {}
	var id: String = PartDB.renames.get(d["id"], d["id"])
	if PartDB.get_part(id).is_empty():
		_lost += 1
		return {}
	budget[0] -= 1
	var out := {"id": id, "finish": d["finish"] if d.get("finish") is String and Mats.finishes.has(d["finish"]) else "", "children": {}}
	for k in Build.EXTRA:
		if d.get(k) is String:
			out[k] = d[k]
	if d.get("state") is Dictionary:
		var s := {}
		for k in ["chamber", "mag", "heat", "foul", "shots", "used", "loads", "other", "up"]:
			if d["state"].get(k) is float or d["state"].get(k) is int:
				s[k] = clampf(float(d["state"][k]), 0.0, 100.0 if k in ["heat", "foul"] else 1.0 if k == "chamber" else 1e7)
		if d["state"].get("at") is float or d["state"].get("at") is int:         # when it was last hot: see GunCycle
			s["at"] = clampf(float(d["state"]["at"]), 0.0, 1e11)
		s["stop"] = str(d["state"].get("stop", ""))
		if d["state"].get("causes") is Array:
			s["causes"] = d["state"]["causes"].filter(func(c): return c is Array and c.size() == 2 and c[0] is String and (c[1] is float or c[1] is int)).slice(0, 6)
		out["state"] = s
	var keys := PartDB.slots_of(id).map(func(s): return s["key"])
	var kids = d.get("children", {})
	if kids is Dictionary:
		for k in kids:
			if k in keys:
				var c := _clean(kids[k], depth + 1, budget)
				if not c.is_empty():
					out["children"][k] = c
	return out

# ---------------------------------------------------------------- files

static func _read(path: String):
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()                     # parse_string would print an error for a damaged file
	return j.data if j.parse(FileAccess.get_file_as_string(path)) == OK else null

static func _write(path: String, d: Dictionary) -> bool:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)       # a write that breaks off must not cost the old file
	if f == null:
		return false
	f.store_string(JSON.stringify(d))
	f.close()
	return DirAccess.rename_absolute(path + ".tmp", path) == OK

static func save_bench(build: Build, base: String) -> bool:
	var d := pack(build)
	d["base"] = base
	return _write(bench_file, d)

## What was left on the bench: {"build", "base": the build it came from}, or {} when there is nothing to go on with.
static func load_bench() -> Dictionary:
	var d = _read(bench_file)
	var b := unpack(d)
	if b == null and FileAccess.file_exists(bench_file):
		DirAccess.rename_absolute(bench_file, bench_file + ".bad")         # kept, in case a later version can read it
		trouble = "The gun from last time could not be read."
	return {} if b == null else {"build": b, "base": str(d.get("base", ""))}

## Save under `id` ("" makes a new one). Returns the id, or "" when it could not be written.
static func save(build: Build, name: String, id := "") -> String:
	DirAccess.make_dir_recursive_absolute(dir)
	if id == "":
		id = "bld_%x" % (Time.get_unix_time_from_system() * 1000.0)
	if not _write(dir + id + ".json", pack(build, name)):
		return ""
	return id

## Give a saved build another name. Returns the name it got, or "" when nothing changed.
static func rename(id: String, name: String) -> String:
	var d = _read(dir + id + ".json")
	name = name.replace("\n", " ").replace("[", "(").replace("]", ")").strip_edges().left(NAME_MAX).strip_edges()
	if not d is Dictionary or name == "" or name == d.get("name", ""):
		return ""
	d["name"] = fresh_name(name)
	return d["name"] if _write(dir + id + ".json", d) else ""

static func save_photo(id: String, img: Image) -> void:
	if FileAccess.file_exists(dir + id + ".json"):            # the build may have been deleted meanwhile
		img.save_png(dir + id + ".png")

## Saved builds, newest first: [{id, name, updated, tree}].
static func list() -> Array:
	var out := []
	for f in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
		if not f.ends_with(".json"):
			continue
		var d = _read(dir + f)
		if d is Dictionary and d.get("root") is Dictionary:
			out.append({"id": f.trim_suffix(".json"), "name": str(d.get("name", "My build")).left(60), "updated": float(d.get("updated", 0)) if d.get("updated") is float else 0.0})
	out.sort_custom(func(a, b): return a["updated"] > b["updated"] or a["updated"] == b["updated"] and a["id"] > b["id"])
	return out

static func load_build(id: String) -> Build:
	return unpack(_read(dir + id + ".json"))

static func photo_of(id: String) -> Texture2D:
	var p := dir + id + ".png"
	if not FileAccess.file_exists(p):
		return null
	var img := Image.new()
	return ImageTexture.create_from_image(img) if img.load_png_from_buffer(FileAccess.get_file_as_bytes(p)) == OK else null

static func erase(id: String) -> void:
	for ext in [".json", ".png"]:
		if FileAccess.file_exists(dir + id + ext):
			DirAccess.remove_absolute(dir + id + ext)

## A name nobody has used yet: "Ridge R1", "Ridge R1 2"...
static func fresh_name(base: String) -> String:
	var taken := list().map(func(b): return b["name"])
	var n := 1
	var t := base
	while t in taken:
		n += 1
		t = "%s %d" % [base, n]
	return t

# ---------------------------------------------------------------- codes

static func to_code(build: Build) -> String:
	var raw := JSON.stringify([build.default_finish, _short(build.root, build.default_finish)]).to_utf8_buffer()
	var body := Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE)).replace("+", "-").replace("/", "_").trim_suffix("=").trim_suffix("=")
	return CODE_HEAD + body.sha1_text().left(4) + body                # the four letters tell a cut or mistyped code apart

static func _short(n: Dictionary, finish: String) -> Array:
	var kids := {}
	for k in n["children"]:
		kids[k] = _short(n["children"][k], finish)
	var extra := {}
	for k in Build.EXTRA:
		if n.has(k) and k != "state":        # a code is the gun, not how dirty it is
			extra[k] = n[k]
	if n["finish"] != "" and n["finish"] != finish:
		extra["finish"] = n["finish"]
	return [n["id"], kids] if extra.is_empty() else [n["id"], kids, extra]

static func _long(a, depth := 0) -> Dictionary:
	if not a is Array or a.size() < 2 or not a[1] is Dictionary or depth > MAX_DEPTH:
		return {}
	var d := {"id": a[0], "finish": "", "children": {}}
	for k in a[1]:
		d["children"][k] = _long(a[1][k], depth + 1)
	if a.size() > 2 and a[2] is Dictionary:
		for k in a[2]:
			if (k in Build.EXTRA and k != "state") or k == "finish":        # a shared gun arrives clean and full
				d[k] = a[2][k]
	return d

## The build a code stands for, or null when it is not one.
static func from_code(text: String) -> Build:
	if text.length() > 40000:
		return null
	# chat apps break lines and add quotes: find the code in whatever came along
	var find := RegEx.create_from_string("GS1-[A-Za-z0-9_-]+")
	for from in [text, RegEx.create_from_string("\\s+").sub(text, "", true)]:
		var m := find.search(from)
		var b := _decode(m.get_string()) if m != null else null
		if b != null:
			return b
	return null

static func _decode(code: String) -> Build:
	var t := code.substr(CODE_HEAD.length())
	if t.length() < 8 or t.substr(4).sha1_text().left(4) != t.left(4):
		return null
	t = t.substr(4).replace("-", "+").replace("_", "/")
	if RegEx.create_from_string("[^A-Za-z0-9+/]").search(t) != null or t.length() % 4 == 1:
		return null
	t += "=".repeat((4 - t.length() % 4) % 4)
	var raw := Marshalls.base64_to_raw(t).decompress_dynamic(400000, FileAccess.COMPRESSION_DEFLATE)
	var j := JSON.new()
	if raw.is_empty() or j.parse(raw.get_string_from_utf8()) != OK or not j.data is Array or j.data.size() != 2 or not j.data[0] is String:
		return null
	return unpack({"finish": j.data[0], "root": _long(j.data[1])})
