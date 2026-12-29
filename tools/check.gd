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
	var alt_ok := {}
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
			if o.get("also_accepts", []).any(func(a): return PartDB.by_fit.has("%s|%s" % [o["type"], a])):
				alt_ok["%s|%s" % [o["type"], o["standard"]]] = true     # nothing of its own standard yet, but others fit
			for a in o.get("also_accepts", []):
				slot_keys["%s|%s" % [o["type"], a]] = id
		if rec.has("fits"):
			fit_keys["%s|%s" % [rec["fits"]["type"], rec["fits"]["standard"]]] = id
		for c in PartDB.accepted_calibers(rec):
			if not PartDB.calibers.has(c):
				print("ERROR unknown caliber ", c, " on ", id)
				errors += 1
	for k in slot_keys:
		if not PartDB.by_fit.has(k) and not alt_ok.has(k):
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
	for id in PartDB.models:
		var path := "res://scripts/models/%s.gd" % PartDB.models[id]
		if not PartDB.parts.has(id) or PartDB.parts[id].has("asset") or PartDB.shared_models.has(id):
			print("ERROR models.json: ", id, " is not a catalog part, or already has a model")
			errors += 1
		elif not ResourceLoader.exists(path) or not (load(path) as GDScript).get_script_method_list().any(func(m): return m["name"] == id):
			print("ERROR models.json: no function ", id, " in ", path)
			errors += 1
	for old in PartDB.renames:
		if PartDB.parts.has(old) or not PartDB.parts.has(PartDB.renames[old]):
			print("ERROR bad rename ", old, " -> ", PartDB.renames[old])
			errors += 1
	# pictures for the part picker: a part with a model should show it, not a drawing
	var unbaked := []
	for id in PartDB.parts:
		if PartDB.has_model(id) and PartPicture.render_id(id) == "":
			unbaked.append(id)
	if not unbaked.is_empty():
		print("WARN the picker still shows a drawing for ", unbaked.size(), " modelled parts, run tools/bake_previews.gd: ", unbaked)
		warns += 1
	var seen_uid := {}
	for id in PartDB.uids:
		if PartDB.uids[id] <= 0 or seen_uid.has(PartDB.uids[id]):
			print("ERROR missing or repeated uid on ", id)
			errors += 1
		seen_uid[PartDB.uids[id]] = true
	var tris := 0
	var cad_tris := 0
	var drawn_tris := 0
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
			if PartDB.models.has(id):
				drawn_tris += int(node.get_meta("tris"))
				var g2: Array = node.get_meta("model_meta").get("guessed_anchors", [])
				if not g2.is_empty():
					print("ERROR ", id, " has slots its model does not place: ", g2)
					errors += 1
				var n_tris := int(node.get_meta("tris"))
				if n_tris < 60 or n_tris > 16000:
					print("ERROR ", id, " has ", n_tris, " triangles (60 to 16000 allowed)")
					errors += 1
				var bb := AABB()
				for c in node.get_children():
					if c is MeshInstance3D and String(c.name).ends_with("lod0"):
						bb = bb.merge(c.mesh.get_aabb())
				if bb.get_longest_axis_size() > 1.1 or not bb.is_finite():
					print("ERROR ", id, " is ", bb.size, " metres big")
					errors += 1
				if rec["category"] in MOVING and rec.get("fits", {}).get("type", "") in ["", "bolt", "trigger_group", "firing_pin", "selector", "magazine_well", "feed"] and not "mag:clear" in rec["tags"] and rec.get("kind", "") != "extender" and not node.get_children().any(func(c): return c.has_meta("anim") and not (c.get_meta("anim") as Dictionary).is_empty()):
					print("ERROR ", id, " has no moving piece")
					errors += 1
			elif rec.has("asset"):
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
	for id in PartDB._made_by:
		if not PartDB.parts.has(id) or not PartDB.makers.has(PartDB._made_by[id]):
			print("ERROR makers.json: ", id, " is no part or its maker is unknown; run tools/assign_makers.py")
			errors += 1
	print("detailed parts %s" % str(detailed))
	var left := PartDB.parts.keys().filter(func(id): return not PartDB.has_model(id))
	print("parts %d (detailed %d, drawn %d, borrowing a detailed model %d, still placeholders %d)  calibers %d  loads %d  errors %d  warnings %d" % [PartDB.parts.size(), detailed.values().reduce(func(a, b): return a + b, 0), PartDB.models.size(), PartDB.shared_models.size(), left.size(), PartDB.calibers.size(), PartDB.loads.size(), errors, warns])
	print("triangles: detailed %d, drawn %d, placeholders and borrowed %d" % [cad_tris, drawn_tris, tris])
	if "--left" in OS.get_cmdline_user_args():
		var by := {}
		for id in left:
			by[PartDB.parts[id]["category"]] = by.get(PartDB.parts[id]["category"], 0) + 1
		print("placeholders left: ", by)
	quit(1 if errors else 0)
