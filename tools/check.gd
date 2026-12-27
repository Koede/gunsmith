extends SceneTree
## Content checker (handoff feature 13 rule 24): ids, fits, standards, slots, placeholders. Errors fail the run.
## Run: godot --headless --path . -s tools/check.gd   (add `-- --models` to also build every placeholder model)
const MOVING := ["receiver", "bolt", "trigger_group", "firing_pin", "selector", "magazine"]

func _init() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	var errors := 0
	if Mats.finishes.size() < 6:
		print("ERROR finishes not loaded (data/finishes.json)")
		errors += 1
	var warns := 0
	var id_re := RegEx.create_from_string("^[a-z][a-z0-9_]{2,47}$")
	var slot_keys := {}
	var fit_keys := {}
	for id in PartDB.parts:
		var rec: Dictionary = PartDB.parts[id]
		if id_re.search(id) == null:
			print("ERROR bad id format: ", id)
			errors += 1
		if rec["category"] != "receiver" and not rec.has("fits"):
			print("ERROR no fits: ", id)
			errors += 1
		for m in rec.get("modifiers", []):
			if not PartDB.stats_def.has(m["stat"]) or not m.has("label"):
				print("ERROR bad modifier on ", id, ": ", m)
				errors += 1
		for o in rec.get("offers", []):
			if o["type"] == "" or o["standard"] == "":
				print("ERROR offer without type or standard: ", id, " ", o["id"])
				errors += 1
			slot_keys["%s|%s" % [o["type"], o["standard"]]] = id
			for a in o.get("also_accepts", []):
				slot_keys["%s|%s" % [o["type"], a]] = id
		if rec.has("fits"):
			fit_keys["%s|%s" % [rec["fits"]["type"], rec["fits"]["standard"]]] = id
		for c in PartDB.accepted_calibers(rec):
			if not PartDB.calibers.has(c):
				print("ERROR unknown caliber ", c, " on ", id)
				errors += 1
	for k in slot_keys:
		if not PartDB.by_fit.has(k):
			print("WARN dead-end slot (nothing fits) ", k, " offered by ", slot_keys[k])
			warns += 1
	for k in fit_keys:
		if not slot_keys.has(k):
			print("WARN no slot offers ", k, " (e.g. ", fit_keys[k], ")")
			warns += 1
	# detailed parts: hand-written records with a model, plus catalog parts that borrow one
	var detailed := {}
	for id in PartDB.parts:
		var rec: Dictionary = PartDB.parts[id]
		if rec.has("asset"):
			detailed[rec["category"]] = detailed.get(rec["category"], 0) + 1
			if not PartDB.BUILDERS.has(rec["asset"].get("builder", "")):
				print("ERROR unknown model builder on ", id)
				errors += 1
	for id in PartDB.shared_models:
		var src: String = PartDB.shared_models[id]
		if not PartDB.parts.has(id) or not PartDB.parts.has(src) or not PartDB.parts[src].has("asset"):
			print("ERROR shared model ", id, " -> ", src, ": part missing or it has no model")
			errors += 1
		elif PartDB.parts[id]["fits"]["type"] != PartDB.parts[src]["fits"]["type"]:
			print("ERROR shared model ", id, " -> ", src, ": different slot type")
			errors += 1
	for old in PartDB.renames:
		if PartDB.parts.has(old) or not PartDB.parts.has(PartDB.renames[old]):
			print("ERROR bad rename ", old, " -> ", PartDB.renames[old])
			errors += 1
	# pictures for the part picker: every part with a model of its own needs a baked one
	for id in PartDB.parts:
		if PartDB.has_model(id) and PartPicture.render_id(id) == "":
			print("ERROR no picture of ", id, ": run tools/bake_previews.gd")
			errors += 1
	var seen_uid := {}
	for id in PartDB.uids:
		if PartDB.uids[id] <= 0 or seen_uid.has(PartDB.uids[id]):
			print("ERROR missing or repeated uid on ", id)
			errors += 1
		seen_uid[PartDB.uids[id]] = true
	var tris := 0
	var cad_tris := 0
	if "--models" in OS.get_cmdline_user_args():
		for id in PartDB.parts:
			var node := PartDB.make_node(id, "black_oxide")
			var rec: Dictionary = PartDB.parts[id]
			for s in PartDB.slots_of(id):
				if node.get_node_or_null(NodePath(s["anchor"])) == null:
					print("ERROR missing anchor ", s["anchor"], " on ", id)
					errors += 1
			if node.get_node_or_null("mount") == null:
				print("ERROR no mount on ", id)
				errors += 1
			if rec.has("asset"):
				cad_tris += int(node.get_meta("tris"))
				var guessed: Array = node.get_meta("model_meta").get("guessed_anchors", [])
				if not guessed.is_empty():
					print("ERROR ", id, " has slots its model does not place: ", guessed)
					errors += 1
				if int(node.get_meta("tris")) < 300:
					print("ERROR ", id, " is nearly empty (", node.get_meta("tris"), " triangles): are its CAD files missing?")
					errors += 1
				# the pieces that move in the firing cycle
				if rec["category"] in MOVING and not "mag:clear" in rec["tags"] and not node.get_children().any(func(c): return c.has_meta("anim") and not (c.get_meta("anim") as Dictionary).is_empty()):
					print("ERROR ", id, " has no moving piece")
					errors += 1
			else:
				tris += int(node.get_meta("tris"))
			node.free()
	print("detailed parts %s" % str(detailed))
	print("parts %d (detailed %d, borrowing a detailed model %d)  calibers %d  loads %d  errors %d  warnings %d" % [PartDB.parts.size(), detailed.values().reduce(func(a, b): return a + b, 0), PartDB.shared_models.size(), PartDB.calibers.size(), PartDB.loads.size(), errors, warns])
	print("triangles: detailed %d, placeholders and borrowed %d" % [cad_tris, tris])
	quit(1 if errors else 0)
