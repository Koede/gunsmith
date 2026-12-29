class_name Autofill
extends RefCounted
## Fills a build with the first parts that validate: every required slot plus a few common optional ones.
## Candidate order: no caliber warning, a feed of the kind the receiver takes and a barrel of a length usual for its class, the parts
## data/quick_fill.json lists for the receiver's look, lowest rarity, parts with a detailed model, lowest price, then name. Used by presets and when a new receiver leaves a gun that cannot fire.

const COMMON := ["handguard", "stock", "grip", "rail_top", "sight_front", "sight_rear", "muzzle", "selector", "charging_handle", "bolt_release", "pin"]

const BARREL_MM := {"pistol": 110, "revolver": 130, "smg": 260, "carbine": 330, "rifle": 400, "dmr": 500, "bolt": 600,
	"lever": 500, "shotgun": 480, "support": 500, "exotic": 300}

## 0 for a natural match; higher the further the part is from what the receiver was made for.
static func _misfit(build: Build, offer: Dictionary, rec: Dictionary) -> int:
	var host := PartDB.get_part(build.root["id"])
	var gives: Array = rec.get("offers", []).map(func(o): return o["id"])
	if rec.get("part_family", "") != "" and rec["part_family"] == host.get("part_family", ""):
		return -1                          # drawn as a set with this receiver
	match offer["type"]:
		"fire_unit":
			return 0 if rec["id"] in host.get("defaults", {}).values() else 1
		"barrel":
			# a barrel with a threaded nose leaves more to build on
			var plain := 0 if "muzzle" in gives or "choke" in gives else 1
			return plain + int(absf(float(rec.get("ammo", {}).get("length_mm", 0)) - float(BARREL_MM.get(host.get("class", ""), 400))) / (float(BARREL_MM.get(host.get("class", ""), 400)) * 0.3))
		"feed", "magazine_well":
			var want: Array = host.get("tags", []).filter(func(t): return t.begins_with("feed:"))
			var has: Array = rec.get("tags", []) + rec.get("requires", []).map(func(e): return e if e is String else e["tag"])
			var miss := 0
			for t in want:
				if not t in has:
					miss += 2
			for t in has:
				if String(t).begins_with("cycle:"):
					miss -= 1                      # made for this very action (it could not be installed otherwise)
			var wells: Array = host.get("wells", [])   # the well the receiver was made for comes first in its list
			miss += maxi(0, wells.find(rec.get("fits", {}).get("standard", "")))
			return miss + (4 if "magazine_well" in gives else 0)   # adapters only when chosen by hand
		"handguard":
			# a guard that reaches past the muzzle would swallow whatever is screwed on there
			var over := float(rec.get("length_mm", 0)) + 30.0 - _barrel_mm(build)
			return 0 if over <= 0.0 else 1 + int(over / 20.0)
	return 0

## Length of the first barrel on the gun, or a long one when there is none.
static func _barrel_mm(build: Build) -> float:
	for u in build.fire_units():
		var b: Dictionary = u["node"].get("children", {}).get("barrel", {})
		if not b.is_empty():
			return float(PartDB.get_part(b["id"]).get("ammo", {}).get("length_mm", 1000))
	return 1000.0

static var _likes := {}

static func _load_likes() -> void:
	if _likes.is_empty():
		_likes = JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/quick_fill.json"))

## Place of a part in the list for this receiver's look; parts not listed come after every listed one.
static func _taste(build: Build, slot: Dictionary, pid: String) -> int:
	_load_likes()
	var rid: String = build.root["id"]
	var look: Dictionary = _likes["picks"][_likes["styles"].get(rid, "modern")]
	var offer: Dictionary = slot["offer"]
	var list: Array = look.get(slot["id"], look.get(offer["type"], _likes["common"].get(offer["type"], [])))
	if slot["id"] in ["rail_top", "optic_cut"] and PartDB.get_part(rid).get("class", "") in ["pistol", "revolver"]:
		list = _likes["common"]["small_optic"]
	var at := list.find(pid)
	if slot["id"] == "sight_rear" and at >= 0:     # the lists pair front and rear sights by place
		var front: int = look.get("sight_front", []).find(_front_sight(build.root))
		if front >= 0:
			return absi(at - front)
	return 99 if at < 0 else posmod(at - absi(rid.hash()) % list.size(), list.size())

static func pick(build: Build, parent: Dictionary, slot: Dictionary) -> String:
	var offer: Dictionary = slot["offer"]
	var best := ""
	var best_key := []
	for pid in PartDB.candidates(offer["type"], offer["standard"], offer.get("also_accepts", [])):
		var r := Validator.can_install(build, parent, slot, pid)
		if not r["ok"]:
			continue
		var rec := PartDB.get_part(pid)
		if rec.get("kind", "") == "extender" and offer["type"] != "fire_unit":
			continue
		var guessed: bool = rec.get("price_guessed", false)      # worked out from what the part does: no sign of a plain part
		var key := [r["warnings"].size(), _misfit(build, offer, rec), _taste(build, slot, pid), 0 if guessed else int(rec.get("rarity", 0)), 0 if PartDB.has_model(pid) else 1, 100.0 if guessed else float(rec.get("price", 0)), rec["name"]]
		if best == "" or _less(key, best_key):
			best = pid
			best_key = key
	return best

static func _less(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] != b[i]:
			return a[i] < b[i]
	return false

## Make a gun fire again after its receiver was changed: what does not go with the new one makes room on the shelf, and the
## places in `keys` are filled anew. Nothing is thrown away.
static func make_work(build: Build, keys: Array) -> void:
	for u in build.fire_units():
		for host in [u["node"], build.root]:
			for key in ["barrel", "feed", "bolt"]:
				if host.get("children", {}).has(key):
					build.remove(host, key)
	var own: String = PartDB.get_part(build.root["id"]).get("part_family", "")
	for i in range(build.stash.size() - 1, -1, -1):          # its own barrel and feed may still be on the shelf
		if i < build.stash.size() and own != "" and PartDB.get_part(build.stash[i]["node"]["id"]).get("part_family", "") == own:
			build.put_back(i)
	fill(build, keys)

static func fill(build: Build, optional_ids: Array = COMMON, depth := 0) -> void:
	if depth > 6:
		return
	_load_likes()
	_fill_node(build, build.root, optional_ids, 0)
	if "rail_top" in optional_ids and not _has_sight(build.root):
		_fill_node(build, build.root, ["optic_cut"], 0)   # no iron sights and no rail: the sight goes in the slide's own cut

static func _fill_node(build: Build, node: Dictionary, optional_ids: Array, depth: int) -> void:
	if depth > 7:
		return
	var handgun: bool = PartDB.get_part(build.root["id"]).get("class", "") in ["pistol", "revolver"]
	for slot in build.slots_of_node(node):
		# a rail with room for several devices takes the sight in its middle, clear of the rear iron sight and the ejection side
		if slot["pos"] != (2 if slot["id"] == "rail_top" and int(slot["offer"].get("capacity", 1)) >= 3 else 1):
			continue
		var want: bool = slot["offer"].get("rule", "optional") == "required" or (slot["id"] in optional_ids)
		if slot["id"] == "sight_front" and _has_front_sight(build.root):
			want = false                           # the guard and the barrel both have a place for one
		if slot["id"] == "rail_top" and (node != build.root or node["children"].keys().any(func(k): return String(k).begins_with("rail_top"))):
			want = false                           # one sight, on the receiver, not far out on the guard
		if slot["id"] in ["grip", "muzzle"] and handgun:
			want = false                           # a sidearm looks finished with its own grip and a bare muzzle
		if slot["id"] == "pin" and not PartDB.get_part(build.root["id"]).get("asset", {}).get("unit_anchors", {}).has("pin"):
			want = false                           # the other receivers are drawn with a hammer or striker of their own
		if slot["id"] in _likes["skip"].get(build.root["id"], []) and node == build.root:
			want = false
		if want and not node["children"].has(slot["key"]):
			var pid := pick(build, node, slot)
			if pid != "":
				build.install(node, slot["key"], pid)
		if node["children"].has(slot["key"]):
			_fill_node(build, node["children"][slot["key"]], optional_ids, depth + 1)

static func _front_sight(node: Dictionary) -> String:
	for key in node["children"]:
		var c: Dictionary = node["children"][key]
		var got := String(c["id"]) if String(key).begins_with("sight_front") else _front_sight(c)
		if got != "":
			return got
	return ""

## Anything to aim with: an optic, or an iron sight at the back.
static func _has_sight(node: Dictionary) -> bool:
	for key in node["children"]:
		var c: Dictionary = node["children"][key]
		if PartDB.get_part(c["id"]).get("category", "") == "optic" and not String(key).begins_with("sight_front"):
			return true
		if _has_sight(c):
			return true
	return false

static func _has_front_sight(node: Dictionary) -> bool:
	for key in node["children"]:
		if String(key).begins_with("sight_front") or _has_front_sight(node["children"][key]):
			return true
	return false
