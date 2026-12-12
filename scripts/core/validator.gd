class_name Validator
extends RefCounted
## Declarative compatibility checks. Hard rules (slot, standard, tags) block an install and return a reason.
## Soft rules (caliber chain) produce warnings; the part can still be installed and the problem is flagged.

const CALIBER_CHAIN := ["receiver", "barrel", "internals_bolt", "magazine"]

static func chain_key(part: Dictionary) -> String:
	if part["category"] == "internals" and part["fits"]["slot"] == "bolt":
		return "internals_bolt"
	return part["category"]

## Returns {"ok": bool, "reasons": [String], "warnings": [String]}
static func can_install(build: Build, parent_node: Dictionary, offer: Dictionary, part_id: String) -> Dictionary:
	var part := PartDB.get_part(part_id)
	var res := {"ok": true, "reasons": [], "warnings": []}
	if part.is_empty():
		res["ok"] = false
		res["reasons"].append("unknown part")
		return res
	var old = parent_node["children"].get(offer["anchor"])
	if part["fits"]["slot"] != offer["slot"]:
		res["ok"] = false
		res["reasons"].append("wrong slot type (%s vs %s)" % [part["fits"]["slot"], offer["slot"]])
	var stds = part["fits"].get("standard", [])
	if stds is String:
		stds = [stds]
	if offer.get("standard", "") != "" and not stds.is_empty() and not (offer["standard"] in stds):
		res["ok"] = false
		res["reasons"].append("needs %s mount, slot is %s" % [", ".join(stds), offer["standard"]])
	var tags := build.tags_without(old if old != null else {})
	for r in part.get("requires", []):
		if not tags.has(r):
			res["ok"] = false
			res["reasons"].append("requires %s" % r)
	for f in part.get("forbids", []):
		if tags.has(f):
			res["ok"] = false
			res["reasons"].append("conflicts with %s" % f)
	# parts already installed may forbid this part's tags
	for t in part.get("tags", []):
		for n in build.all_nodes():
			if old != null and n["uid"] == old["uid"]:
				continue
			if t in PartDB.get_part(n["id"]).get("forbids", []):
				res["ok"] = false
				res["reasons"].append("blocked by %s" % PartDB.get_part(n["id"])["name"])
	# caliber chain (soft)
	if part.has("caliber"):
		var shared := usable_calibers(build, old, part)
		if shared.is_empty():
			res["warnings"].append("caliber mismatch with the rest of the feed chain")
	return res

static func usable_calibers(build: Build, replacing, extra_part: Dictionary = {}) -> Array:
	var sets := []
	for n in build.all_nodes():
		if replacing != null and n["uid"] == replacing["uid"]:
			continue
		var p := PartDB.get_part(n["id"])
		if p.has("caliber") and chain_key(p) in CALIBER_CHAIN:
			sets.append(p["caliber"])
	if not extra_part.is_empty() and extra_part.has("caliber"):
		sets.append(extra_part["caliber"])
	if sets.is_empty():
		return []
	var out: Array = []
	for c in sets[0]:
		var ok := true
		for s in sets:
			if not (c in s):
				ok = false
		if ok:
			out.append(c)
	return out

## Audit the whole build. Returns an Array of {path_text, message}.
static func audit(build: Build) -> Array:
	var issues := []
	build.walk(func(n, path):
		var p := PartDB.get_part(n["id"])
		for o in p.get("offers", []):
			if o.get("required", false) and not n["children"].has(o["anchor"]):
				issues.append("%s: empty required slot '%s'" % [p["name"], o["slot"]])
		for aid in n["children"]:
			var child: Dictionary = n["children"][aid]
			var offer := {}
			for o in p.get("offers", []):
				if o["anchor"] == aid:
					offer = o
			if offer.is_empty():
				issues.append("%s: slot %s no longer exists" % [PartDB.get_part(child["id"])["name"], aid])
				continue
			var r := can_install(build, n, offer, child["id"])
			for reason in r["reasons"]:
				issues.append("%s: %s" % [PartDB.get_part(child["id"])["name"], reason])
			for w in r["warnings"]:
				issues.append("%s: %s" % [PartDB.get_part(child["id"])["name"], w]))
	if usable_calibers(build, null).is_empty() and not build.root.is_empty():
		issues.append("No caliber is shared by receiver, barrel, bolt and magazine: the gun cannot fire")
	return issues
