extends SceneTree
## Slow checks on real builds: every receiver can be filled into a gun that fires, and every part can go on at least one gun.
## Run: godot --headless --path . -s tools/check_fit.gd
## `-- --guns` or `-- --parts` runs only that half, so the two can run side by side.

var errors := 0
var warns := 0
var todo := {}                                 # part id -> true while no gun has taken it yet
var _deep := false
var tried := {}                                # connector|slot type|receiver class already followed

func error(msg: String) -> void:
	print("ERROR ", msg)
	errors += 1

func warn(msg: String) -> void:
	print("WARN ", msg)
	warns += 1

func _init() -> void:
	PartDB.ensure_loaded()
	var a := OS.get_cmdline_user_args()
	if not "--parts" in a:
		_words()
		_guns()
		_swaps()
	if not "--guns" in a:
		_parts()
	print("fit check: errors %d  warnings %d" % [errors, warns])
	quit(1 if errors else 0)

## Tags that rules ask for but nothing on any gun can provide, and quick-fill entries that never apply.
func _words() -> void:
	var given := {"own_well": true}            # worked out per gun, see Validator.tags_in_scope
	for id in PartDB.parts:
		for t in PartDB.tags_of(id):
			given[t] = true
	for table in [PartDB.calibers, PartDB.loads, PartDB.patterns]:
		for id in table:
			for t in table[id].get("tags", []):
				given[t] = true
	for id in PartDB.parts:
		var rec := PartDB.get_part(id)
		var asked: Array = rec.get("requires", []) + rec.get("requires_any", [])
		for m in rec.get("modifiers", []):
			if m.get("when") is Dictionary and not m.has("state"):
				for k in ["has", "any"]:
					var w = m["when"].get(k, [])
					asked.append_array(w if w is Array else [w])
		for e in asked:
			var t: String = e if e is String else e["tag"]
			if not given.has(t) and not t.begins_with("cat:") and not t.begins_with("fam:") and not t.begins_with("cal:"):
				error("%s requires '%s', which nothing provides" % [id, t])
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/quick_fill.json"))
	var lists: Array = [q["common"]] + q["picks"].values()
	for l in lists:
		for slot in l:
			for id in l[slot]:
				if PartDB.get_part(id).is_empty():
					error("quick_fill.json names %s, which does not exist" % id)

func _guns() -> void:
	for rid in PartDB.by_category["receiver"]:
		var b := Build.for_receiver(rid)
		Autofill.fill(b)
		var flags := Validator.audit(b).filter(func(i): return i["severity"] == "flag")
		if not flags.is_empty():
			error("%s: quick-fill leaves a problem: %s" % [rid, flags[0]])
		var units := b.fire_units()
		if units.is_empty():
			error("%s has no fire unit" % rid)
		for u in units:
			var ch := Validator.unit_chain(b, u["node"])
			if ch["usable"].is_empty():
				error("%s: nothing can be fired from %s after quick-fill (%s)" % [rid, u["key"], ch["state"]])
			var feeds := 0
			for s in b.slots_of_node(u["node"]):
				if s["offer"]["role"] != "feed":
					continue
				for pid in PartDB.candidates(s["offer"]["type"], s["offer"]["standard"], s["offer"].get("also_accepts", [])):
					if PartDB.get_part(pid)["kind"] == "part" and Validator.can_install(b, u["node"], s, pid, true)["ok"]:
						feeds += 1
			if feeds < 2:
				warn("%s: %s has only %d magazine or feed to choose from" % [rid, u["key"], feeds])
		# a build must survive being written down and read back
		var copy := Build.new()
		copy.root = copy.from_dict(b.to_dict())
		if JSON.stringify(copy.to_dict()) != JSON.stringify(b.to_dict()):
			error("%s: the build changes when it is saved and loaded" % rid)

## Random builds: parts go on and off and receivers change. Nothing may be lost, and what the game accepts must stay accepted.
func _swaps() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var rids: Array = PartDB.by_category["receiver"]
	for round in 60:
		var b := Build.for_receiver(rids[rng.randi() % rids.size()])
		Autofill.fill(b)
		var trail := [b.root["id"]]
		for step in 12:
			var want := b.all_nodes().size() + _stashed(b)
			if step % 6 == 5:
				var rid: String = rids[rng.randi() % rids.size()]
				trail.append("receiver " + rid)
				var bundles := _bundles(b)
				b.swap_receiver(rid)
				var left := b.all_nodes().size() + _stashed(b) - _bundles(b) - (want - bundles)
				if left < 0:
					error("swap lost %d parts: %s" % [-left, " > ".join(trail)])
					break
				b.stash.clear()
				continue
			var nodes := b.all_nodes()
			var n: Dictionary = nodes[rng.randi() % nodes.size()]
			var slots := b.slots_of_node(n)
			if slots.is_empty():
				continue
			var s: Dictionary = slots[rng.randi() % slots.size()]
			var o: Dictionary = s["offer"]
			var can := PartDB.candidates(o["type"], o["standard"], o.get("also_accepts", []))
			if can.is_empty():
				continue
			var pid: String = can[rng.randi() % can.size()]
			if not Validator.can_install(b, n, s, pid, true)["ok"]:
				continue
			trail.append("%s in %s" % [pid, s["key"]])
			var had := _uids(b)
			var gone: int = n["children"].get(s["key"], {}).get("uid", -1)
			b.install(n, s["key"], pid)
			if n["children"].get(s["key"], {}).get("id", "") != pid:
				error("%s did not stay in %s: %s" % [pid, s["key"], " > ".join(trail)])
			elif not Validator.can_install(b, n, b.slot_for(n, s["key"]), pid, true)["ok"]:
				error("%s is refused once it is on: %s" % [pid, " > ".join(trail)])
			var now := _uids(b)
			for uid in had:                        # everything but the part that was replaced is on the gun or on the shelf
				if uid != gone and not now.has(uid) and not String(had[uid]).begins_with("ext_bundle") and not had[uid] in FRAME_FEEDS:
					error("%s vanished: %s" % [had[uid], " > ".join(trail)])
			Stats.compute(b)
			b.stash.clear()
		for st in Stats.compute(b)["build"].values():
			if st is float and not is_finite(st):
				error("a stat is not a number: %s" % " > ".join(trail))

## Feeds a multi-barrel frame brings along and takes away again.
const FRAME_FEEDS := ["mag_break_action_pair", "mag_multi_barrel_cluster"]

func _uids(b: Build) -> Dictionary:
	var out := {}
	for n in b.all_nodes():
		out[n["uid"]] = n["id"]
	for e in b.stash:
		var t := Build.new()
		t.root = e["node"]
		for n in t.all_nodes():
			out[n["uid"]] = n["id"]
	return out

func _bundles(b: Build) -> int:
	var n := b.all_nodes()
	for e in b.stash:
		var t := Build.new()
		t.root = e["node"]
		n.append_array(t.all_nodes())
	return n.filter(func(x): return PartDB.is_unit(PartDB.get_part(x["id"])) or x["id"] in FRAME_FEEDS).size()

func _stashed(b: Build) -> int:
	var n := 0
	for e in b.stash:
		var t := Build.new()
		t.root = e["node"]
		n += t.all_nodes().size()
	return n

func _parts() -> void:
	for id in PartDB.parts:
		if PartDB.parts[id]["category"] != "receiver":
			todo[id] = true
	# bare receivers first (nothing on them rules a part out), then filled ones (some parts ask for others);
	# the last pass also follows parts that lead to a wanted part only through another part
	for step in [[false, false], [true, false], [true, true]]:
		tried.clear()
		_deep = step[1]
		for rid in PartDB.by_category["receiver"]:
			if todo.is_empty():
				break
			var b := Build.for_receiver(rid)
			if step[0]:
				Autofill.fill(b)
			_explore(b, b.root, 0)
		print("  still to place: ", todo.size())
	for id in todo:
		error("no gun can take %s (%s)" % [id, PartDB.parts[id]["fits"]])

func _explore(b: Build, node: Dictionary, depth: int) -> void:
	for s in b.slots_of_node(node):
		var o: Dictionary = s["offer"]
		if s["pos"] > 1:
			continue
		for pid in PartDB.candidates(o["type"], o["standard"], o.get("also_accepts", [])):
			var rec := PartDB.get_part(pid)
			var key := "%s|%s|%s|%s" % [pid, node["id"], s["key"], b.root["id"] if depth == 0 else PartDB.get_part(b.root["id"])["class"]]
			var follow: bool = depth < 3 and not rec.get("offers", []).is_empty() and not tried.has(key)
			if not todo.has(pid) and not follow:
				continue
			if not Validator.can_install(b, node, s, pid, true)["ok"]:
				continue
			todo.erase(pid)
			if not follow or not _worth(rec):
				continue
			tried[key] = true
			var had = node["children"].get(s["key"])
			var stash := b.stash.size()
			b.install(node, s["key"], pid)
			_explore(b, node["children"][s["key"]], depth + 1)
			b.stash.resize(stash)
			if had == null:
				node["children"].erase(s["key"])
			else:
				node["children"][s["key"]] = had
		if node["children"].has(s["key"]) and depth < 6:
			_explore(b, node["children"][s["key"]], depth + 1)

## A part is only worth fitting for the sake of its own slots while one of them could take a part still on the list.
func _worth(rec: Dictionary) -> bool:
	for o in rec["offers"]:
		for pid in PartDB.candidates(o["type"], o["standard"], o.get("also_accepts", [])):
			if todo.has(pid) or (_deep and not PartDB.get_part(pid).get("offers", []).is_empty()):
				return true
	return false
