class_name Autofill
extends RefCounted
## Fills a build with the first parts that validate: every required slot plus a few common optional ones.
## Candidate order: no caliber warning, a feed of the kind the receiver takes and a barrel of a length usual for its class, the parts
## data/quick_fill.json lists for the receiver's look, lowest rarity, parts with a detailed model, lowest price, then name. Used by presets and the "Quick build" button.

const COMMON := ["handguard", "stock", "grip", "rail_top", "sight_front", "sight_rear", "muzzle", "selector", "charging_handle", "bolt_release"]

const BARREL_MM := {"pistol": 110, "revolver": 130, "smg": 260, "carbine": 330, "rifle": 400, "dmr": 500, "bolt": 600,
	"lever": 500, "shotgun": 480, "support": 500, "exotic": 300}

## 0 for a natural match; higher the further the part is from what the receiver was made for.
static func _misfit(build: Build, offer: Dictionary, rec: Dictionary) -> int:
	var host := PartDB.get_part(build.root["id"])
	var gives: Array = rec.get("offers", []).map(func(o): return o["id"])
	match offer["type"]:
		"barrel":
			# a barrel with a threaded nose leaves more to build on
			var plain := 0 if "muzzle" in gives or "choke" in gives else 1
			return plain + int(absf(float(rec.get("ammo", {}).get("length_mm", 0)) - float(BARREL_MM.get(host.get("class", ""), 400))) / 120.0)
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
			for o in host.get("offers", []):       # a sidearm's magazine for a sidearm's grip
				if o["type"] == "magazine_well" and o["standard"] != rec.get("fits", {}).get("standard", ""):
					miss += 1
			return miss + (4 if "magazine_well" in gives else 0)   # adapters only when chosen by hand
	return 0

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
	var at := list.find(pid)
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
		var key := [r["warnings"].size(), _misfit(build, offer, rec), _taste(build, slot, pid), int(rec.get("rarity", 0)), 0 if PartDB.has_model(pid) else 1, float(rec.get("price", 0)), rec["name"]]
		if best == "" or _less(key, best_key):
			best = pid
			best_key = key
	return best

static func _less(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] != b[i]:
			return a[i] < b[i]
	return false

static func fill(build: Build, optional_ids: Array = COMMON, depth := 0) -> void:
	if depth > 6:
		return
	_load_likes()
	_fill_node(build, build.root, optional_ids, 0)

static func _fill_node(build: Build, node: Dictionary, optional_ids: Array, depth: int) -> void:
	if depth > 7:
		return
	for slot in build.slots_of_node(node):
		if slot["pos"] != 1:
			continue
		var want: bool = slot["offer"].get("rule", "optional") == "required" or (slot["id"] in optional_ids)
		if slot["id"] == "sight_front" and _has_front_sight(build.root):
			want = false                           # the guard and the barrel both have a place for one
		if slot["id"] == "rail_top" and node != build.root:
			want = false                           # the sight goes on the receiver, not far out on the guard
		if slot["id"] in _likes["skip"].get(build.root["id"], []) and node == build.root:
			want = false
		if want and not node["children"].has(slot["key"]):
			var pid := pick(build, node, slot)
			if pid != "":
				build.install(node, slot["key"], pid)
		if node["children"].has(slot["key"]):
			_fill_node(build, node["children"][slot["key"]], optional_ids, depth + 1)

static func _has_front_sight(node: Dictionary) -> bool:
	for key in node["children"]:
		if String(key).begins_with("sight_front") or _has_front_sight(node["children"][key]):
			return true
	return false
