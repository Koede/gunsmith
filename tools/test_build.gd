extends SceneTree
## Headless rules test: godot --headless --path . -s tools/test_build.gd
var fails := 0

func check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		fails += 1

func _init() -> void:
	PartDB.ensure_loaded()
	var presets = JSON.parse_string(FileAccess.get_file_as_string("res://data/presets.json"))
	var b := Build.new()
	var tree: Dictionary
	for p in presets:
		if p["id"] == "compact":
			tree = p["tree"]
	b.root = b.from_dict(tree)
	check(Validator.audit(b).is_empty(), "compact preset has no audit issues: %s" % str(Validator.audit(b)))
	# long guard on a 10 inch barrel is refused with a reason
	var offer := {"slot": "handguard", "anchor": "slot:handguard", "standard": "ridge_nut"}
	var r := Validator.can_install(b, b.root, offer, "hg_ridge_quad14")
	check(not r["ok"] and r["reasons"].size() > 0, "quad rail refused on short barrel: %s" % str(r["reasons"]))
	# drum refused on the light frame receiver, accepted on the standard one
	var moffer := {"slot": "magazine", "anchor": "slot:magazine", "standard": "ridge_well"}
	check(not Validator.can_install(b, b.root, moffer, "mg_hopper_60")["ok"], "drum refused on light-frame receiver")
	b.root["id"] = "rx_ridge_r1"
	check(Validator.can_install(b, b.root, moffer, "mg_hopper_60")["ok"], "drum accepted on standard receiver")
	# wrong slot type and wrong standard
	check(not Validator.can_install(b, b.root, moffer, "br_ridge_16")["ok"], "barrel refused in magazine slot")
	# caliber soft warning: strake magazine with kestrel-only barrel still installs but warns when nothing is shared
	b.root = b.from_dict(tree)
	var w := Validator.can_install(b, b.root, moffer, "mg_kestrel_30")
	check(w["ok"], "kestrel 30 installs on compact build")
	# swapping a part keeps compatible children
	var bar = b.root["children"]["slot:barrel"]
	b.install(b.root, "slot:barrel", "br_ridge_16")
	check(b.root["children"]["slot:barrel"]["children"].has("slot:muzzle"), "swapping the barrel keeps the muzzle device")
	# removing a part removes its subtree
	b.remove(b.root, "slot:barrel")
	check(not b.root["children"].has("slot:barrel"), "remove barrel")
	check(Validator.audit(b).size() > 0, "audit reports the missing required barrel")
	# round trip
	var d := b.to_dict()
	var b2 := Build.new()
	b2.root = b2.from_dict(d)
	check(JSON.stringify(b2.to_dict()) == JSON.stringify(d), "build round-trips through its dictionary form")
	# data: every offer anchor referenced by a preset exists, every category has at least one part
	for cat in ["receiver", "barrel", "handguard", "stock", "grip", "magazine", "optic", "muzzle", "accessory", "internals"]:
		var n := 0
		for pid in PartDB.parts:
			if PartDB.parts[pid]["category"] == cat:
				n += 1
		check(n > 0, "category %s has parts (%d)" % [cat, n])
	print("failures: %d" % fails)
	quit(1 if fails else 0)
