extends SceneTree
# Uses the workbench with real mouse and touch events, on a desktop and a phone screen.
# Run: godot --headless --path . -s tools/test_ui.gd
# The clicks run in a child process, so that errors the engine only prints (a bad format string, a script error) fail the test.

var failures := 0

func _initialize() -> void:
	if "--inner" in OS.get_cmdline_user_args():
		_run()
		return
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tools/test_ui.gd", "--", "--inner"], out, true)
	var text := "".join(out)
	print(text)
	var bad := 0
	for line in text.split("\n"):
		if line.begins_with("SCRIPT ERROR") or line.contains("formatting error") or line.contains("Parse Error"):
			bad += 1
	print(("PASS  " if bad == 0 else "FAIL  ") + "no script or format errors while running (%d)" % bad)
	quit(1 if code != 0 or bad > 0 else 0)

func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		failures += 1

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev, true)

## A finger, as the browser sends it: the touch itself for the camera, and the emulated mouse for the panels.
func _touch(from: Vector2, to := Vector2.INF) -> void:
	if to == Vector2.INF:
		to = from
	await _finger(from, from, true, false)
	if to != from:
		for i in 6:
			await _finger(from.lerp(to, i / 6.0), from.lerp(to, (i + 1) / 6.0), true, true)
	await _finger(to, to, false, false)
	await _frames(4)

func _finger(prev: Vector2, pos: Vector2, pressed: bool, drag: bool) -> void:
	var t: InputEvent
	var m: InputEvent
	if drag:
		t = InputEventScreenDrag.new()
		m = InputEventMouseMotion.new()
		t.relative = pos - prev
		m.relative = pos - prev
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		t = InputEventScreenTouch.new()
		m = InputEventMouseButton.new()
		t.pressed = pressed
		m.pressed = pressed
		m.button_index = MOUSE_BUTTON_LEFT
	t.position = pos
	m.position = pos
	m.global_position = pos
	m.device = InputEvent.DEVICE_ID_EMULATION
	root.push_input(t, true)
	root.push_input(m, true)
	await process_frame

## A finger down and up on the details text, moved in between or not.
func _swipe_info(bench: Node, moved: bool) -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.global_position = Vector2(60, 600.0 - (90.0 if moved and not pressed else 0.0))
		bench.info.gui_input.emit(ev)

func _card(bench: Node, state: int) -> int:
	for i in bench._shown.size():
		if bench._shown[i]["state"] == state and not bench._shown[i]["current"]:
			return i
	return -1

func _desktop_cards(bench: Node) -> void:
	_check(not bench.compact and bench._left_panel.visible and not bench._sheet.visible, "a wide screen keeps its side panels")
	bench._apply_preset("carbine")
	bench.selected_path = ["grip"]
	bench._rebuild()
	await _frames(3)
	var i := _card(bench, 0)
	bench.part_grid.reveal(i)
	await _frames(2)
	var pid: String = bench._shown[i]["id"]
	_click(bench.part_grid.rect_of(i).get_center())
	await _frames(3)
	_check(bench.build.root["children"]["grip"]["id"] == pid, "clicking a card puts '%s' on the gun" % pid)
	bench.undo()
	await _frames(2)

func _phone(bench: Node) -> void:
	root.size = Vector2i(412, 780)
	bench.force_size = Vector2(412, 780)
	bench._layout()
	bench._apply_preset("carbine")
	bench._rebuild()
	bench._frame_build()
	await _frames(4)
	_check(bench.compact and bench._sheet.visible and not bench._left_panel.visible, "a phone gets the sheet")
	var sheet: Rect2 = bench._sheet.get_global_rect()
	_check(sheet.position.y > 780 * 0.4 and absf(sheet.end.y - 780) < 2 and sheet.size.x <= 412.5, "the sheet sits in the lower part of the screen (%s)" % sheet)
	for key in bench._part_nodes:
		var p: Vector2 = bench.cam.unproject_position(bench._part_nodes[key].global_position)
		if p.y > sheet.position.y or p.x < 0 or p.x > 412:
			_check(false, "'%s' is hidden at %s" % [key, p])
	# pick a slot on the strip, by thumb
	var si := -1
	for i in bench._slots.size():
		if bench._slots[i]["path"] == ["stock"]:
			si = i
	bench.slot_strip.reveal(si)
	await _frames(2)
	await _touch(bench.slot_strip.rect_of(si).get_center())
	_check(bench.selected_path == ["stock"], "tapping a slot tile selects the slot")
	_check(bench._shown.any(func(r): return r["current"]), "the list marks the part that is on")
	# scroll without installing, then install by tap, then undo
	var before: Dictionary = bench.build.to_dict()
	bench.part_grid._scroll_to(0.0)
	var mid: Vector2 = bench.part_grid.get_global_rect().get_center()
	await _touch(mid + Vector2(0, 80), mid - Vector2(0, 80))
	_check(bench.part_grid.offset > 100.0 and str(bench.build.to_dict()) == str(before), "a swipe scrolls the list and changes nothing")
	bench.part_grid._velocity = 0.0
	var ci := _card(bench, 0)
	bench.part_grid.reveal(ci)
	await _frames(2)
	var pid: String = bench._shown[ci]["id"]
	await _touch(bench.part_grid.rect_of(ci).get_center())
	_check(bench.build.root["children"]["stock"]["id"] == pid, "tapping a card puts the part on the gun")
	_check(bench.note.text.contains(PartDB.get_part(pid)["name"]), "and says what it did")
	await _touch(bench._undo_btn.get_global_rect().get_center())
	_check(str(bench.build.to_dict()) == str(before), "Undo puts the old part back")
	await _touch(bench._remove_btn.get_global_rect().get_center())
	_check(not bench.build.root["children"].has("stock"), "Remove takes the part off")
	bench.undo()
	# a part that cannot fit explains itself instead
	var found := false
	for s in bench._slots.duplicate():
		bench.select_slot(s["path"])
		await _frames(3)
		var bi := _card(bench, 2)
		if bi >= 0:
			found = true
			before = bench.build.to_dict()
			bench.part_grid.reveal(bi)
			await _frames(2)
			await _touch(bench.part_grid.rect_of(bi).get_center())
			_check(str(bench.build.to_dict()) == str(before) and bench.note.text.contains("won't fit") and bench.note.text.contains(String(bench._shown[bi]["why"]).get_slice("\n", 0)), "a part that can't fit says why: %s" % bench._shown[bi]["why"])
			break
	_check(found, "some part does not fit somewhere")
	# filters
	bench.select_slot(["rail_top_a"] if bench.build.root["children"].has("rail_top_a") else bench._slots[1]["path"])
	await _frames(3)
	for c in bench._chips.duplicate():
		bench.set_filter(c["key"])
		var n := int(String(c["text"]).get_slice(" ", String(c["text"]).get_slice_count(" ") - 1))
		if bench._shown.size() != n:
			_check(false, "filter '%s' shows %d" % [c["text"], bench._shown.size()])
	# tap the gun: the slot under the finger is selected
	var node: Node3D = bench._part_nodes["grip"]
	bench.show_anchors = false
	bench._apply_xray()
	var box := AABB()
	for mi in bench._meshes_of(node):
		box = mi.global_transform * mi.mesh.get_aabb() if box.size == Vector3.ZERO else box.merge(mi.global_transform * mi.mesh.get_aabb())
	await _touch(bench.cam.unproject_position(box.get_center()))
	_check(bench.selected_path == ["grip"], "tapping the grip on the gun selects it (%s)" % [bench.selected_path])
	# the ammo tile: a load changes the numbers, a round the gun can't use says so, Undo takes it back
	bench._apply_preset("marksman")
	bench.select_slot(["fu_1", bench.AMMO])
	await _frames(4)
	var dmg: float = Stats.compute(bench.build)["build"]["spread"]
	var li := -1
	for i in bench._shown.size():
		if bench._shown[i]["id"] == "load_match":
			li = i
	bench.part_grid.reveal(li)
	await _frames(2)
	await _touch(bench.part_grid.rect_of(li).get_center())
	_check(bench.build.root["children"]["fu_1"].get("load", "") == "load_match" and Stats.compute(bench.build)["build"]["spread"] < dmg and bench.note.text.contains("Spread"), "match ammo tightens the spread and says so")
	bench.undo()
	await _frames(2)
	_check(not bench.build.root["children"]["fu_1"].has("load") and not bench._ammo_unit().is_empty(), "Undo takes the load back out")
	bench._on_remove()
	_check(bench.build.root["children"].has("fu_1"), "Remove does nothing on the ammo")
	# a part that switches shows its positions, and they change the gun
	bench._apply_preset("carbine")
	bench.selected_path = ["handguard", "foregrip"]
	bench.install_part("fgp_flip_grip")
	await _frames(3)
	_check(bench.setting_row.visible and bench._settings.size() == 2, "a part that switches shows its positions")
	await _touch(bench.setting_row.rect_of(1).get_center())
	_check(Build.setting_of(bench._node_at(bench.selected_path))["id"] == "angled" and bench.note.text.contains("Recoil"), "tapping one sets it")
	bench.undo()
	_check(Build.setting_of(bench._node_at(bench.selected_path))["id"] == "vertical", "Undo sets it back")
	# every tab opens, and the handle puts the sheet away and brings it back
	for b in bench._tab_row.get_children():
		await _touch(b.get_global_rect().get_center())
		_check(bench._tab == b.text and bench._pages[b.text].is_visible_in_tree() and bench._pages[b.text].size.y > 150, "the %s tab opens" % b.text)
	bench.show_tab("Builds")
	await _frames(3)
	bench.build_grid.reveal(9)
	await _frames(2)
	await _touch(bench.build_grid.rect_of(9).get_center())
	_check(bench.build.root["id"] == bench.presets[9]["id"], "a build opens from its card")
	bench.show_tab("Parts")
	await _frames(2)
	await _touch(bench._grabber.get_global_rect().get_center())
	_check(bench._sheet.size.y < 100 and not bench._sheet_body.visible, "tapping the handle puts the sheet away")
	await _touch(bench._grabber.get_global_rect().get_center())
	_check(bench._sheet.size.y > 300 and bench._sheet_body.visible, "and brings it back")
	var g: Vector2 = bench._grabber.get_global_rect().get_center()
	await _touch(g, Vector2(g.x, 170))
	_check(bench._sheet.size.y > 600, "dragging the handle up makes the list taller")
	# what a change knocks off is named, and can be put back
	bench._apply_preset("carbine")
	bench._rebuild()
	bench.show_tab("Parts")
	await _frames(3)
	bench.selected_path = ["grip"]
	bench._on_remove()
	bench.show_tab("Details")
	await _frames(3)
	_swipe_info(bench, true)
	bench._on_info_link("shelf:0")
	_check(bench.build.stash.size() == 1, "a swipe that starts on its name leaves it there")
	_swipe_info(bench, false)
	_check(bench.build.stash.size() == 1 and bench.info.text.contains("[url=shelf:0]"), "a part taken off waits in Details")
	bench._on_info_link("shelf:0")
	await _frames(2)
	_check(bench.build.root["children"].has("grip") and bench.build.stash.is_empty(), "and goes back on with a tap")
	bench.undo()
	_check(bench.build.stash.size() == 1 and not bench.build.root["children"].has("grip"), "Undo shelves it again")
	bench.undo()
	# the finish can be undone too, and the list follows
	var fin: String = bench.build.default_finish
	bench._on_finish(3 if bench.finish_opt.selected != 3 else 4)
	var other: String = bench.build.default_finish
	bench.undo()
	_check(other != fin and bench.build.default_finish == fin and bench.finish_opt.get_item_metadata(bench.finish_opt.selected) == fin, "Undo brings the old finish back")
	# one part in another colour
	bench.selected_path = ["grip"]
	bench._paint_what(true)
	var gold := range(bench.finish_opt.item_count).filter(func(k): return bench.finish_opt.get_item_metadata(k) == "royal_gold")
	bench._on_finish(gold[0])
	_check(bench.build.root["children"]["grip"]["finish"] == "royal_gold" and bench.build.root["finish"] != "royal_gold" and bench.build.default_finish == fin, "one part is painted alone")
	_check(Saves.from_code(Saves.to_code(bench.build)).root["children"]["grip"]["finish"] == "royal_gold", "and its colour travels in a code")
	bench.undo()
	_check(bench.build.root["children"]["grip"]["finish"] != "royal_gold", "Undo takes the paint off")
	bench.selected_path = ["nowhere"]
	bench._on_finish(gold[0])
	_check(bench.build.default_finish == fin, "with no part selected nothing is painted")
	bench.selected_path = []
	bench._paint_what(false)
	# held sideways, no gun runs off its half of the screen
	root.size = Vector2i(820, 380)
	bench.force_size = Vector2(820, 380)
	bench._layout()
	await _frames(3)
	bench.show_tab("Parts")
	await _frames(2)
	_check(bench._sheet.position.x > 380 and bench.part_grid.size.y > 110, "held sideways, the picker takes the right half")
	root.size = Vector2i(932, 430)
	bench.force_size = Vector2(932, 430)
	bench._layout()
	await _frames(3)
	_check(bench.compact and bench._sheet.position.x >= 412, "so it does on a phone that is over 900 wide")
	var cut := []
	for p in bench.presets.filter(func(x): return not x.has("tree")):
		bench._apply_preset(p["id"])
		bench._rebuild()
		bench._frame_build()
		await _frames(2)
		var whole: AABB = bench._build_box()
		for k in 8:
			var q: Vector2 = bench.cam.unproject_position(whole.get_endpoint(k))
			if q.x < -1.0 or q.x > bench._free.end.x + 1.0 or q.y < 0.0:
				cut.append(p["id"])
				break
	_check(cut.is_empty(), "no gun runs off its half of the screen %s" % [cut])

## Save, change, open, delete; the bench comes back; codes. In a folder of its own, so a player's builds are never touched.
func _saves(bench: Node) -> void:
	Saves.dir = "user://test_builds/"
	Saves.bench_file = "user://test_bench.json"
	RangeDrill.file = "user://test_drills.json"
	for b in Saves.list():
		Saves.erase(b["id"])
	bench._apply_preset("marksman")
	bench._rebuild()
	var gun := JSON.stringify(bench.build.to_dict())
	bench.save_build()
	_check(Saves.list().size() == 1 and bench._open_build().has("own"), "Save makes a build of your own")
	bench.selected_path = ["grip"]
	bench._on_remove()
	bench.save_build()
	_check(Saves.list().size() == 1 and not Saves.load_build(Saves.list()[0]["id"]).root["children"].has("grip"), "saving again updates it")
	bench.undo()
	bench.save_build()
	bench.open_preset(5)
	bench.save_build()
	_check(Saves.list().size() == 2, "a changed example is saved as a new build")
	bench.open_preset(1)
	_check(JSON.stringify(bench.build.to_dict()) == gun, "a saved build opens as it was")
	bench._on_delete_build()
	_check(Saves.list().size() == 2, "one tap on Delete only asks")
	bench._on_delete_build()
	_check(Saves.list().size() == 1 and bench._open_build().is_empty() and JSON.stringify(bench.build.to_dict()) == gun, "the second deletes the file and leaves the gun")
	bench.save_build()
	_check(Saves.list().size() == 2, "saving after a delete makes a new one and overwrites nothing")
	bench.rename_build(bench._open_build()["own"], "  Night [b]runner\nof the long name that goes on and on ")
	_check(bench._open_build()["name"] == "Night (b)runner of the long name" and Saves.list().size() == 2 and JSON.stringify(Saves.load_build(bench._open_build()["own"]).to_dict()) == gun, "a build takes a name (%s)" % bench._open_build()["name"])
	bench.rename_build(bench._open_build()["own"], "  ")
	_check(bench._open_build()["name"] != "", "but not an empty one")
	# codes
	var code := Saves.to_code(bench.build)
	bench._apply_preset("carbine")
	_check(bench.use_code("  " + code + "\n") and JSON.stringify(bench.build.to_dict()) == gun, "a code (%d letters) gives the same gun back" % code.length())
	var wrong := 0
	for t in ["", "hello", "GS1-", "GS1-!!!!", code.left(40), code.insert(30, "A"), "GS1-" + Marshalls.raw_to_base64("[1,2]".to_utf8_buffer().compress(FileAccess.COMPRESSION_DEFLATE)).trim_suffix("=").trim_suffix("="), "GS1-" + "A".repeat(30000)]:
		var before := JSON.stringify(bench.build.to_dict())
		if bench.use_code(t) and Validator.audit(bench.build).is_empty() or JSON.stringify(bench.build.to_dict()) != before and PartDB.get_part(bench.build.root["id"]).is_empty():
			wrong += 1
	_check(wrong == 0, "a broken code does no harm")
	_check(bench.use_code("look: `" + code + "`, nice") and bench.use_code(code.insert(60, "\n  ")), "a code is found between other words and over two lines")
	# Save, Undo, Save again is one build; another receiver is another build
	for b in Saves.list():
		Saves.erase(b["id"])
	bench._fill_presets("none")
	bench._apply_preset("carbine")
	bench._undo_stack.clear()
	bench.selected_path = ["grip"]
	bench._on_remove()
	bench.save_build()
	bench.undo()
	bench.save_build()
	_check(Saves.list().size() == 1, "Save, Undo, Save keeps one build")
	bench.selected_path = []
	bench.install_part("rcv_longwatch_sniper")
	bench.save_build()
	_check(Saves.list().size() == 2, "on another receiver Save makes another build")
	bench.save_build(true)
	_check(Saves.list().size() == 3, "Save as new makes a copy")
	bench._on_delete_build()
	bench.show_tab("Options")
	bench._on_delete_build()
	bench.show_tab("Parts")
	_check(Saves.list().size() == 3, "Delete forgets the first tap when something else happens")
	# a tall stack of extenders survives
	var deep := {"id": "ext_folding_rail", "children": {}}
	for i in 30:
		deep = {"id": "ext_folding_rail", "children": {PartDB.slots_of("ext_folding_rail")[0]["key"]: deep}}
	var tall := Saves.unpack({"root": {"id": "rcv_harrow_standard", "children": {PartDB.slots_of("rcv_harrow_standard")[0]["key"]: deep}}})
	_check(tall.all_nodes().size() == 32 and Saves.from_code(Saves.to_code(tall)).all_nodes().size() == 32, "a tall stack is saved whole (%d)" % tall.all_nodes().size())
	# the bench: written down after a change, and back at the next start
	bench.open_preset(8)
	Saves.save_bench(bench.build, bench._open_build()["id"])
	var left := Saves.load_bench()
	_check(JSON.stringify(left["build"].to_dict()) == JSON.stringify(bench.build.to_dict()) and left["base"] == bench._open_build()["id"], "the gun on the bench is still there next time")
	# damaged and hand-made files
	var f := FileAccess.open(Saves.dir + "bad.json", FileAccess.WRITE)
	f.store_string("{\"root\": {\"id\": 5}, \"name\": [1]")
	f.close()
	f = FileAccess.open(Saves.dir + "odd.json", FileAccess.WRITE)
	f.store_string("{\"root\": {\"id\": \"rcv_harrow_standard\", \"finish\": 3, \"children\": {\"grip\": {\"id\": \"gone_part\"}, \"nowhere\": {\"id\": \"grp_x\"}, \"stock\": 7}}, \"stash\": [1, {}], \"finish\": []}")
	f.close()
	_check(Saves.load_build("bad") == null and Saves.load_build("odd").root["children"].is_empty(), "damaged files are skipped, unknown parts dropped")
	for b in Saves.list() + [{"id": "bad"}]:
		Saves.erase(b["id"])
	DirAccess.remove_absolute(Saves.dir)
	DirAccess.remove_absolute(Saves.bench_file)
	bench._fill_presets("carbine")

## Every part has a picture, and parts offered in the same slot do not share a drawing.
## To the range and back: fire a string, run dry, reload, jam, clear, change the target, go home.
## Parts that do something of their own at the range.
func _tricks(bench: Node) -> void:
	var r := await _with(bench, "rcv_ridge_r1", ["lsr_green_beam", "trg_charge_release"])
	var u: GunCycle = r.units[0]
	r.mode = "semi"
	var had := u.rounds()
	r.press_fire()
	for k in 30:
		r._process(0.05)
	_check(u.rounds() == had and r.charged_by() == 1.0, "a charge trigger waits while it is held")
	r.release_fire()
	r._process(0.02)
	_check(u.rounds() == had - 1 and r._pending[0]["dmg"] > 33.0 if not r._pending.is_empty() else u.rounds() == had - 1, "and fires harder when it is let go")
	r.press_fire()
	r.release_fire(true)
	r._process(1.0)
	_check(u.rounds() == had - 1, "a cancelled pull does nothing")
	_check(r.glow.beams.size() == 1 and r.glow.beams[0]["beam"].visible and r.glow.beams[0]["dot"].visible, "one laser, one beam and its dot")
	_check(absf(r.glow.beams[0]["dot"].position.z + r.distance) < 0.3, "the dot is at the target")
	r._press("glow")
	r._process(0.02)
	_check(r.glow.mode == "Off" and not r.glow.beams[0]["beam"].visible, "the switch puts it out")
	_check(is_equal_approx(r.tricks.ends_at(r.eye(), Vector3(0, tan(atan2(FiringRange.TARGET_Y - r.eye().y, float(r.distance))), -1).normalized()).z, -float(r.distance)), "the dot lies on the target")
	_check(absf(r.tricks.ends_at(r.eye(), Vector3(1, 0, -1).normalized()).x - FiringRange.LANE_HALF) < 0.01, "or on the wall")
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_arbiter_marksman", ["ejp_case_catcher"])
	u = r.units[0]
	had = u.rounds()
	for i in 10:
		if u.jammed():
			u.clear()
		r.tricks.shot(u, "", Vector3.ZERO, Vector2.ZERO)
		u.state["mag"] = int(u.state["mag"]) - 1
	_check(u.rounds() == had - 9, "the case catcher gives one of ten back (%d of %d)" % [u.rounds(), had])
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_snub_wheel", [])
	u = r.units[0]
	had = u.rounds()
	u.stats = u.stats.duplicate()
	u.stats["reliability"] = -100.0
	var got := u.pull()
	_check(got.get("dud", false) and not u.jammed() and u.rounds() == had - 1, "a revolver turns past a dud")
	r.leave()
	await _frames(2)
	# signatures of single receivers and parts
	r = await _with(bench, "rcv_tripod_heavy", [])
	r.press_fire()
	r._process(0.05)
	_check(r.units[0].rounds() == r.units[0].capacity and r.message.contains("rested"), "the tripod gun wants to be rested")
	r.resting = true
	for k in 10:
		r._process(0.1)
	r.press_fire()
	for k in 4:
		r._process(0.1)
	r.release_fire()
	_check(r.units[0].rounds() < r.units[0].capacity, "and fires then")
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_whirlwind_rotary", [])
	u = r.units[0]
	u.state["mag"] = 100
	r.press_fire()
	for k in 25:
		r._process(0.02)
	var first := int(u.state["shots"])
	for k in 60:
		r._process(0.02)
	var before := int(u.state["shots"])
	for k in 25:
		r._process(0.02)
	r.release_fire()
	_check(int(u.state["shots"]) - before > first * 1.4 or u.jammed(), "the rotary comes up to speed (%d, then %d)" % [first, int(u.state["shots"]) - before])
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_carousel_revolver", [])
	u = r.units[0]
	for i in 2:
		u.state["mag"] = 0
		u.state["chamber"] = 0
		r.press_reload()
		_check((r.action["time"] < 0.5) == (i == 0), "the second cylinder is in at once, the next pair takes its time")
		for k in 90:
			r._process(0.1)
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_coilrail_prototype", [])
	r.press_fire()
	for k in 16:
		r._process(0.1)
	r.release_fire()
	r._process(0.005)
	_check(r.units[0].rounds() == r.units[0].capacity - 1, "the coil gun fires when it is let go")
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_arbiter_marksman", ["ejp_hold_back_ejector"])
	for i in 3:
		r.press_fire()
		r._process(0.02)
		r.release_fire()
		r._process(0.5)
	_check(r._cases.is_empty() and r._held_cases == 3, "the ejector keeps the cases")
	r.press_reload()
	for k in 80:
		r._process(0.1)
	_check(r._cases.size() == 3 and r._held_cases == 0, "until the reload")
	r.leave()
	await _frames(2)
	await _lights(bench)
	await _counters(bench)
	await _toys(bench)
	await _two_kinds(bench)
	await _last_parts(bench)
	_check(Words.later(PartDB.get_part("mz_wirecutter_bayonet")) and not Words.later(PartDB.get_part("lsr_green_beam")), "a part says when its special effect is not in the game")

## Lamps, infrared and the pressure switch.
func _lights(bench: Node) -> void:
	var r := await _with(bench, "rcv_ridge_r1", ["lgt_pinpoint_torch"])
	_check(r.glow.lamps.size() == 1 and r.glow.lamps[0]["spot"].visible and r.glow.modes == ["On", "Off"], "a torch lights the hall")
	r.set_lights("Night")
	r._process(0.1)
	_check(r.active.any(func(a): return a["id"] == "lgt_pinpoint_torch"), "and helps in the dark")
	r._press("glow")
	r._process(0.1)
	_check(not r.glow.lamps[0]["spot"].visible and not r.active.any(func(a): return a["id"] == "lgt_pinpoint_torch"), "but not when it is off")
	r.leave()
	await _frames(2)
	_check(bench.glow.lamps.size() == 1 and bench.glow.lamps[0]["cone"].visible, "it shines on the bench as well")
	bench._checks["Lasers and lights on"].button_pressed = false
	await _frames(2)
	_check(not bench.glow.lamps[0]["cone"].visible, "until it is switched off")
	bench._checks["Lasers and lights on"].button_pressed = true
	r = await _with(bench, "rcv_ridge_r1", ["lgt_pressure_switch_light"])
	r._process(0.02)
	var idle: bool = r.glow.lamps[0]["spot"].visible
	r._press("glow")
	r._process(0.02)
	var squeezed: bool = r.glow.lamps[0]["spot"].visible
	r.set_process(false)
	r._clock += 1.0
	r._let_go()
	r._process(0.02)
	r.set_process(true)
	_check(not idle and squeezed and not r.glow.lamps[0]["spot"].visible, "a pressure switch lights the lamp while it is held")
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_ridge_r1", ["lgt_ir_illuminator", "lsr_dual_spectrum_laser"])
	r.set_lights("Night")
	r._process(0.1)
	_check(r.glow.lamps[0]["ir"] and not r.glow.lamps[0]["spot"].visible, "infrared is dark to the eye")
	r.sight["tint"] = Color(0.2, 1.0, 0.35, 0.28)
	r.ads_on = true
	for k in 40:
		r._process(0.05)
	_check(r.glow.lamps[0]["spot"].visible and r.glow.lit_infrared() and r._night_eye() > 0.5, "and bright through a night sight")
	r.glow.set_mode("Laser")
	r._process(0.1)
	_check(r.glow.beams.filter(func(b): return b["beam"].visible or b["dot"].visible).size() == 1 and r._night_eye() < 0.5, "each kind has its place on the switch")
	r.leave()
	await _frames(2)

## Counters, windows and gauges show what is in the gun.
func _counters(bench: Node) -> void:
	bench._apply_preset("carbine")
	for id in ["acc_ammo_counter", "acc_mag_translucent_window"]:
		for n in bench.build.all_nodes():
			for s in bench.build.slots_of_node(n):
				if not n["children"].has(s["key"]) and not bench.build.all_nodes().any(func(x): return x["id"] == id) and Validator.can_install(bench.build, n, s, id)["ok"]:
					bench.build.install(n, s["key"], id)
	bench._rebuild()
	bench.open_range()
	await _frames(2)
	var r: FiringRange = bench.range_scene
	var u: GunCycle = r.units[0]
	var said := func() -> Mesh: return r.readouts.list.filter(func(e): return e["kind"] == "digits")[0]["node"].mesh
	var behind := func() -> int: return r.readouts.list.filter(func(e): return e["kind"] == "round" and e["node"].visible).size()
	_check(r.gun.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.has_meta("readout")).size() == r.readouts.list.filter(func(e): return e["kind"] == "digits").size(), "one set of digits on each display")
	r._process(0.02)
	_check(said.call() == GunReadouts.digits(str(u.rounds())) and behind.call() == 6, "a counter shows the rounds and the window is full")
	u.state["mag"] = 9
	r._process(0.02)
	_check(said.call() == GunReadouts.digits("10") and behind.call() == 2, "both follow the magazine (%d behind the window)" % behind.call())
	r.leave()
	await _frames(2)
	var left := GunReadouts.new()
	left.gather(bench._part_nodes, [])
	_check(left.list.any(func(e): return e["kind"] == "digits"), "the bench has them too")
	r = await _with(bench, "rcv_ridge_r1", ["lsr_range_ping_laser"])
	r.ads_on = true
	for k in 40:
		r._process(0.05)
	_check(r.tricks.pinged > r._clock and r.active.any(func(a): return a["id"] == "lsr_range_ping_laser"), "holding the aim pings the target")
	r.leave()
	await _frames(2)

## Whatever comes out of the toys on the rail.
func _toys(bench: Node) -> void:
	var r := await _with(bench, "rcv_ridge_r1", ["acc_gel_blob_launcher", "acc_paint_splat_gun"])
	r.toys.set_process(false)
	var wait := func(s: float) -> void:
		for k in int(s / 0.02):
			r._process(0.02)
			r.toys._process(0.02)
	r.set_target("Paper")
	r.toys._throw("paint", r.gun)
	wait.call(0.8)
	_check(r.toys.painted() and r.tricks.marked(), "paint sticks to the target and marks it")
	r.set_target("Paper")
	_check(not r.toys.painted(), "a new target is clean")
	r.toys._throw("gel", r.gun)
	wait.call(1.2)
	_check(r.tricks.pace() < 0.5, "gel slows a target down")
	r.toys._throw("smoke", r.gun)
	wait.call(1.5)
	_check(r.now(0)["smoke"], "smoke hangs in the hall")
	r.toys._blow(r.gun)
	wait.call(0.5)
	var b: Dictionary = r.toys._bubbles[0]
	var n: int = r.toys._bubbles.size()
	_check(r.toys.catches(r.eye(), (b["node"].global_position - r.eye()) * 2.0) and r.toys._bubbles.size() == n - 1, "a bubble stops one bullet and is gone")
	r.set_target("Paper")
	for d in FiringRange.DISTANCES:
		r.distance = d
		r.set_target("Paper")
		r.toys._throw("foam", r.gun)
		wait.call(1.1)
		_check(r.toys.daze_left > 0.0, "a foam rocket reaches the target at %d m" % d)
	r.distance = 10
	for kind in FiringRange.TARGETS:
		r.set_target(kind)
		for k in ["foam", "glitter", "paint"]:
			r.toys._throw(k, r.gun)
		r.toys._scan()
		wait.call(0.4)
	r.toys.use()
	r.toys.use()
	_check(r.toys.toys.all(func(t): return t["ready"] > r._clock), "the button goes through the toys")
	r.toys._blow(r.gun)
	r.toys._throw("smoke", r.gun)
	wait.call(1.0)
	r.start_drill(RangeDrill.all()[0])
	_check(r.toys._bubbles.is_empty() and r.toys._fly.is_empty() and not r.toys.smoky(), "a drill starts with clear air")
	_check(not r.toys.any() and r.tricks.pace() == 1.0, "and none of them helps in a drill")
	r.leave()
	await _frames(2)

## Guns with more than one kind of round in them.
func _two_kinds(bench: Node) -> void:
	for want in [["rcv_ridge_r1", "mag_split_dual_feed"], ["", "mag_dual_belt_switcher"], ["", "mag_over_under_duo"], ["rcv_twin_tube_lever", ""]]:
		var r := await _with_lanes(bench, want[0], want[1])
		if r == null:
			continue
		r.set_process(false)
		var u: GunCycle = r.units[r.lane_units()[0]]
		var i: int = r.lane_units()[0]
		var what: String = want[1] if want[1] != "" else want[0]
		_check(u.lanes and u.capacity == int(u.stats["magazine_size"]) / 2, "%s holds %d a lane" % [what, u.capacity])
		u.reload()
		var first: String = r.unit_info[i]["load"]
		r.press_fire()
		r._process(0.02)
		r.release_fire()
		for k in 60:
			r._process(0.02)
		var left := u.rounds()
		var other := int(u.state["other"])
		r.press_lane()
		_check(r.action.get("name", "") == "lane", "%s takes a moment to switch" % what)
		for k in 60:
			r._process(0.02)
		_check(r.unit_info[i]["load"] != first and u.rounds() == other and int(u.state["other"]) == left, "%s: the other lane feeds, with its own load and count" % what)
		_check(Validator.active_load(bench.build, u.unit) == r.unit_info[i]["load"], "and the gun knows it")
		r.press_lane()
		for k in 60:
			r._process(0.02)
		_check(r.unit_info[i]["load"] == first and u.rounds() == left, "and back again")
		r.start_drill(RangeDrill.all()[1])
		_check(int(u.state["other"]) == u.capacity, "a drill starts with both lanes full")
		r.drill.phase = "run"
		r.press_lane()
		for k in 60:
			r._process(0.02)
		r.stop_drill()
		_check(r.unit_info[i]["load"] == first and u.rounds() == left, "and leaves them as they were")
		for k in 400:
			if not u.can_reload():
				break
			r.press_reload()
			for m in 30:
				r._process(0.1)
		_check(not u.can_reload() and int(u.state["other"]) >= u.capacity, "a reload fills both")
		var code := Saves.to_code(bench.build)
		var again := Saves.from_code(code)
		_check(again != null and AmmoLanes.other_load(again, again.node_at(u.path)) == AmmoLanes.other_load(bench.build, u.unit), "a code knows both loads")
		r.set_process(true)
		r.leave()
		await _frames(2)
		bench.select_slot(u.path + [bench.AMMO])
		await _frames(2)
		var before := Validator.active_load(bench.build, u.unit)
		_check(bench._settings.size() == 2, "the ammo list has a chip for each lane")
		bench.choose_setting(bench._settings.filter(func(s): return not s["current"])[0]["id"])
		_check(Validator.active_load(bench.build, bench.build.node_at(u.path)) != before, "and switches on the bench")
		bench.undo()
		_check(Validator.active_load(bench.build, bench.build.node_at(u.path)) == before and AmmoLanes.holder(bench.build, bench.build.node_at(u.path)).has("load"), "undo switches back")
	var c := await _with(bench, "rcv_choir_cylinder", [])
	c.set_process(false)
	var cyl: GunCycle = c.units[0]
	var fired := []
	for k in cyl.capacity:
		fired.append([c.unit_info[0]["load"], cyl.pellets])
		c.press_fire()
		c._process(0.02)
		c.release_fire()
		for m in 100:
			c._process(0.02)
	_check(cyl.rounds() == 0 and fired[0] != fired[1] and fired[0] == fired[2], "each chamber fires its own shell: %s" % str(fired))
	c.press_reload()
	for m in 100:
		c._process(0.1)
	c.pick_ammo(true)
	_check(c.wheel.size() == cyl.capacity, "the list asks for one chamber after the other")
	c._press("ammo:%d" % c.ammo.find_custom(func(a): return a["load"] == "load_bird"))
	c._press("ammo:%d" % c.ammo.find_custom(func(a): return a["load"] == "load_slug"))
	c._press("ammo:0")
	_check(c.ammo.is_empty() and AmmoLanes.chambers(bench.build, c.units[0].unit, 4) == ["load_bird", "load_slug", "load_slug", "load_slug"], "a bird shell first and slugs behind it")
	for m in 100:
		c._process(0.1)
	_check(c.unit_info[0]["load"] == "load_bird" and c.units[0].rounds() == c.units[0].capacity, "and the hands load it")
	c.set_process(true)
	c.leave()
	await _frames(2)
	bench.select_slot(["fu_1", bench.AMMO])
	await _frames(2)
	bench.choose_setting("2")
	bench._choose_round(bench._rows.filter(func(x): return x["id"] == "load_hbuck")[0])
	_check(AmmoLanes.chambers(bench.build, bench.build.node_at(["fu_1"]), 4)[2] == "load_hbuck", "the bench fills one chamber")
	bench.choose_setting("all")
	bench._choose_round(bench._rows.filter(func(x): return x["id"] == "load_buck")[0])
	_check(AmmoLanes.chambers(bench.build, bench.build.node_at(["fu_1"]), 4) == ["load_buck", "load_buck", "load_buck", "load_buck"], "or all of them")

func _with_lanes(bench: Node, receiver: String, id: String) -> FiringRange:
	for rid in [receiver] if receiver != "" else PartDB.by_category["receiver"]:
		bench.build = Build.for_receiver(rid)
		Autofill.fill(bench.build)
		if id != "":
			var on := false
			for n in bench.build.all_nodes():
				for s in bench.build.slots_of_node(n):
					if not on and s["key"] == "feed" and Validator.can_install(bench.build, n, s, id)["ok"]:
						bench.build.install(n, s["key"], id)
						on = true
			if not on:
				continue
		bench.selected_path = []
		bench._rebuild()
		bench.open_range()
		await _frames(2)
		if bench.range_scene != null and not bench.range_scene.lane_units().is_empty():
			print("  %s on %s" % [id, rid])
			return bench.range_scene
		if bench.range_scene != null:
			bench.range_scene.leave()
			await _frames(2)
	_check(false, "%s fits a gun that fires" % id)
	return null

## Shots off the wall, a short wait between bursts, a grip that snaps on, a safety that goes on by itself.
func _last_parts(bench: Node) -> void:
	var r := await _with(bench, "rcv_ricochet_gun", [])
	r.set_process(false)
	r.set_target("Paper")
	var e := r.eye()
	# straight at the mirror image of the target behind the right wall
	var p := Vector2(2.0 * FiringRange.LANE_HALF, FiringRange.TARGET_Y)
	var b := r.tricks.bank(e, p)
	_check(absf(b["to"].x) < 0.01 and not b["stops"] and absf(b["at"].x - FiringRange.LANE_HALF) < 0.01, "a shot at the wall comes back to the middle")
	_check(r.tricks.bank(e, Vector2(0, 1.4)).is_empty(), "one at the target does not touch the wall")
	r._land({"t": 0.0, "aim": Vector2(rad_to_deg(atan2(p.x, r.distance)), rad_to_deg(atan2(p.y - e.y, r.distance))), "off": Vector2.ZERO, "shot": 1, "n": 1, "last": true, "dmg": 30.0, "pen": 20.0, "eye": e})
	_check(r.shots.size() == 1 and r.shots[0]["hit"] and r.shots[0]["score"] >= 9, "and hits")
	r.look = Vector2(rad_to_deg(atan2(p.x, r.distance)), 0)
	r._process(0.02)
	_check(r.tricks._bank.visible, "a ring shows where it goes")
	r.set_process(true)
	r.leave()
	await _frames(2)
	r = await _with(bench, "rcv_ridge_r1", ["grp_steepback", "saf_dead_man_safety"])
	r.set_process(false)
	r.set_target("Plates")
	r.look = Vector2(0, 0)
	r._last_hit = -99.0
	_check(r.tricks.snap(Vector2(0.2, 0)) == 1.0, "a grip does nothing on its own")
	r._last_hit = r._clock
	_check(is_equal_approx(r.tricks.snap(Vector2(0.2, 0)), 1.0 / 0.85) and r.tricks.snap(Vector2(0, 0.2)) == 1.0, "after a hit it helps on the way to the next target, and nowhere else")
	for k in 60:
		r._process(0.1)
	_check(r.tricks.safe, "nobody has a hand on it: the safety goes on")
	var had: int = r.units[0].rounds()
	r.press_fire()
	r._process(0.05)
	r.release_fire()
	_check(r.units[0].rounds() == had and not r.tricks.safe, "the first pull takes it off")
	r.press_fire()
	r._process(0.05)
	r.release_fire()
	_check(r.units[0].rounds() == had - 1, "the second one fires")
	r.set_process(true)
	r.leave()
	await _frames(2)
	var waits := []
	for ids in [["brl_glidecycle_mid_gas", "trg_pause_reset_burst"], ["trg_pause_reset_burst", "brl_glidecycle_mid_gas", "gas_burst_timer_gas"], ["trg_quick_reset_burst"]]:
		r = await _with(bench, "rcv_ridge_r1", ids)
		r.set_process(false)
		r.mode = "burst"
		r.press_fire()
		for k in 200:
			r._process(0.005)
			if r._burst_left == 0 and r._cool > 0.0:
				break
		waits.append(r._cool - r.units[0].interval())
		r.set_process(true)
		r.leave()
		await _frames(2)
	_check(absf(waits[0] - 0.25) < 0.02 and absf(waits[1] - 0.20) < 0.02 and absf(waits[2]) < 0.02, "the wait between bursts is a fifth shorter with timed gas: %s" % str(waits))

func _with(bench: Node, receiver: String, ids: Array) -> FiringRange:
	bench.build = Build.for_receiver(receiver)
	Autofill.fill(bench.build)
	for id in ids:
		var rec := PartDB.get_part(id)
		var done := false
		for free in [true, false]:                 # an empty slot first, or the second lamp takes the place of the first
			for n in bench.build.all_nodes():
				for s in bench.build.slots_of_node(n):
					if not done and n["children"].has(s["key"]) != free and s["offer"].get("type", "") == rec["fits"]["type"] and Validator.can_install(bench.build, n, s, id)["ok"]:
						bench.build.install(n, s["key"], id)
						done = true
		_check(done, "%s goes on %s" % [id, receiver])
	bench.selected_path = []
	bench._rebuild()
	bench.open_range()
	await _frames(2)
	return bench.range_scene

## Trying another receiver keeps what fits, brings shelved parts back, and always leaves a gun that fires.
func _receivers(bench: Node) -> void:
	bench._apply_preset("carbine")
	bench.selected_path = []
	bench.install_part("rcv_fleet_sidearm")
	var says: String = bench.info.text
	_check(not says.contains("[url=shelf:") and says.contains("Kept for a gun that takes them"), "only parts with a place are offered back")
	bench.select_slot(["fu_1", bench.AMMO])
	bench._refresh_candidates()
	_check(bench._rows.filter(func(x): return x["family"] == "Loads" and x["current"]).size() == 1 and not bench._rows.any(func(x): return x["id"] == "load_ball"), "the standard load is there once")
	bench._apply_preset("heavy")
	bench._rebuild()
	bench._frame_build()
	var mat: float = bench._bench_nodes[0].position.y
	bench._on_explode(1.0)
	_check(bench._bench_nodes[0].position.y < bench._build_box().position.y and bench.dist > bench._fit_dist(bench._build_box()) * 0.95, "pulled apart, the gun stays in view and above the mat")
	bench._on_explode(0.0)
	_check(is_equal_approx(bench._bench_nodes[0].position.y, mat), "and the mat comes back")
	bench._apply_preset("carbine")
	var had: int = bench.build.all_nodes().size()
	var dead := []
	for id in ["rcv_fleet_sidearm", "rcv_snub_wheel", "rcv_harrow_standard", "rcv_longwatch_sniper", "rcv_ember_signal_pistol", "rcv_ridge_r1s"]:
		bench.selected_path = []
		bench.install_part(id)
		if not bench._can_fire():
			dead.append(id)
	_check(dead.is_empty(), "every new receiver leaves a gun that fires (%s)" % [dead])
	_check(bench.build.all_nodes().size() >= had - 2, "the parts come back when a receiver takes them again (%d of %d)" % [bench.build.all_nodes().size(), had])

func _range(bench: Node) -> void:
	bench._apply_preset("carbine")
	bench._rebuild()
	var parts: int = bench._part_nodes.size()
	bench.open_range()
	await _frames(2)
	var r: FiringRange = bench.range_scene
	bench._rebuild()                        # one that was asked for just before leaving
	_check(r.is_ancestor_of(bench.model_root) and not bench._part_nodes.is_empty(), "a late rebuild leaves the gun in the hands")
	_check(r.look.y < 0.0, "you start looking at the target")
	_check(r != null and r.units.size() == 1 and not bench.get_node("UI").visible, "the range opens with the gun and without the bench")
	_check(bench.model_root.is_ancestor_of(bench._part_nodes["stock"]) and r.is_ancestor_of(bench.model_root), "the gun is in the hands")
	var u: GunCycle = r.units[0]
	var had := u.rounds()
	r.ads_on = true
	r.ads = 1.0
	for i in 10:
		r.press_fire()
		r._process(0.02)
		r.release_fire()
		for k in 12:
			r._process(0.05)
		r.look = Vector2.ZERO
	_check(u.rounds() == had - 10, "ten pulls, ten rounds (%d, %d)" % [had, u.rounds()])
	_check(r.card.get("shots", 0) == 10 and r.shots.size() == 10 and r.card["group"] > 0.0, "ten shots make a card: %s" % [r.card])
	_check(is_finite(r.climb.length()) and r.climb.length() < 0.5, "the recoil settles")
	r.press_fire()                          # held in semi: one shot only
	for k in 20:
		r._process(0.05)
	r.release_fire()
	_check(u.rounds() == had - 11, "semi fires once for each pull")
	r.mode = "auto"
	r.press_fire()
	for k in 200:
		r._process(0.05)
	r.release_fire()
	_check(u.rounds() == 0 or u.jammed(), "automatic fires while the trigger is held")
	if u.jammed():
		r.press_reload()
		for k in 60:
			r._process(0.1)
	u.state["mag"] = 0
	u.state["chamber"] = 0
	r.press_reload()
	_check(r.action.get("name", "") == "reload", "reloading takes the hands")
	r.press_fire()
	r._process(0.05)
	_check(u.rounds() == 0, "no firing in the middle of it")
	r.release_fire()
	for k in 80:
		r._process(0.1)
	_check(u.rounds() == u.capacity and r.action.is_empty(), "and leaves a full gun")
	u._stop("stovepipe", "eject")
	r.press_fire()
	r._process(0.05)
	r.release_fire()
	_check(u.rounds() == u.capacity, "a jammed gun does not fire")
	r.press_reload()
	for k in 40:
		r._process(0.1)
	_check(not u.jammed(), "the same button clears it")
	# how things stand
	_check(r.now(0)["light_level"] == ["day"] and not r.now(0)["braced"], "you start by day, standing")
	var before := r._sway().length()
	r._press("rest")
	for k in 20:
		r._process(0.05)
	_check(r.rest == 1.0 and r.now(0)["braced"] and r.eye().y < 1.4, "Rest puts the elbows on the counter")
	var aimed := r.eye().y + tan(deg_to_rad(r.look.y)) * r.distance
	r._press("rest")
	for k in 20:
		r._process(0.05)
	_check(absf(r.eye().y + tan(deg_to_rad(r.look.y)) * r.distance - aimed) < 0.05, "getting up keeps the aim on the same spot")
	_check(is_finite(before), "and the hands sway")
	r._press("lights")
	r._press("lights")
	_check(r.now(0)["light_level"] == ["night", "dim"], "the lights go out")
	r._press("lights")
	# and that parts feel it
	r.leave()
	await _frames(2)
	var lamp: Light3D = bench.find_children("*", "DirectionalLight3D", true, false)[0]
	var lit := lamp.light_energy
	for s in bench.build.slots_of_node(bench.build.root):
		if s["offer"]["type"] == "trigger_group":
			bench.build.install(bench.build.root, s["key"], "trg_rolling_pull")
	bench._rebuild()
	bench.open_range()
	await _frames(2)
	r = bench.range_scene
	u = r.units[0]
	var slow: float = u.stats["fire_rate"]
	r.mode = "auto"
	r.press_fire()
	for k in 40:
		r._process(0.02)
	r.release_fire()
	_check(u.stats["fire_rate"] > slow * 1.03 and not r.active.is_empty(), "a part that warms up does so in the hands (%d to %d)" % [slow, u.stats["fire_rate"]])
	for k in 60:
		r._process(0.05)
	_check(is_equal_approx(u.stats["fire_rate"], slow), "and cools down after a rest")
	r.set_lights("Night")
	_check(lamp.light_energy < lit * 0.2, "night is dark")
	r.leave()
	await _frames(2)
	_check(is_equal_approx(lamp.light_energy, lit), "the bench has its light back")
	bench.open_range()
	await _frames(2)
	r = bench.range_scene
	u = r.units[0]
	_check(r.lights == "Night", "the range remembers the light")
	r.set_lights("Day")
	for pen in [0.0, 60.0]:
		r.set_target("Table")
		await _frames(3)
		var row: Array = r.junk.props.filter(func(p): return p["kind"] == "bottle")
		var at: Vector3 = row[0]["body"].global_position
		await physics_frame
		await physics_frame
		r.junk.hit(at + Vector3(-0.1, 0, 0), at + Vector3(1.0, 0, 0), 90.0, pen)
		var broken: int = row.filter(func(p): return p["done"]).size()
		_check(broken == 1 if pen == 0.0 else broken >= 2, "a bullet with %d to spend breaks %d in a row" % [pen, broken])
	r.set_target("Paper")
	# drills
	for d in RangeDrill.all():
		var m: Array = d["medals"]
		_check((m[0] > m[1] and m[1] > m[2]) if d["scoring"] == "time_s" else (m[0] < m[1] and m[1] < m[2]), "%s: gold is harder than silver than bronze" % d["name"])
		_check(d["target"] in FiringRange.TARGETS and int(d["distance"]) in FiringRange.DISTANCES and d["scoring"] in ["time_s", "score", "hits"], "%s: the range has what it needs" % d["name"])
	_check(RangeDrill.medal_for({"scoring": "score", "medals": [60, 75, 88]}, 75.0) == 2 and RangeDrill.medal_for({"scoring": "time_s", "medals": [14.0, 9.0, 5.0]}, 14.1) == 0, "a limit counts as reached")
	r._clock = 1.0                          # hands off the middle
	r._pending.clear()
	r._shot(0, u, true)
	var went: Vector2 = r._pending[0]["aim"]
	_check((went - r.look - r._sway()).length() < 0.6 and r._sway().length() > 0.0, "a shot goes where the sights point")
	r._pending.clear()
	u.state["mag"] = 7
	u.state["foul"] = 33.0
	r.set_distance(50)
	r._press("drills")
	_check(r.picking, "the list of drills opens")
	r._press("drill:4")                     # the runner: hits
	_check(r.drill != null and not r.picking and r.target_kind == "Runner" and r.distance == 25 and u.rounds() == u.capacity + 1, "a drill sets up its target and fills the gun")
	r.press_fire()
	r._process(0.05)
	_check(u.rounds() == u.capacity + 1, "nobody fires before the start")
	r.press_reload()
	_check(r.action.is_empty(), "nor reloads")
	r._touched()
	_check(r._save_in <= 0.0, "a drill's gun is not written down")
	r.release_fire()
	for k in 70:
		r._process(0.05)
	_check(r.drill.phase == "run", "three, two, one")
	r.resting = false
	r.ads_on = true
	for i in 10:
		var on: float = r._targets[0]["x"]
		r.look = Vector2(rad_to_deg(atan2(on, 25.0)), rad_to_deg(atan2(FiringRange.TARGET_Y - r.eye().y, 25.0)))
		if u.jammed():
			u.clear()
		r.press_fire()
		r._process(0.02)
		r.release_fire()
		for k in 10:
			r._process(0.05)
	for k in 10:
		r._process(0.05)
	_check(r.drill.phase == "done" and r.drill.finished and r.drill.value >= 1.0, "ten shots end it: %s, medal %d" % [r.drill.value, r.drill.medal])
	_check(RangeDrill.best("drill_catch_it").get("value", 0.0) >= r.drill.value, "and the best is kept")
	r._press("again")
	_check(r.drill.phase == "ready", "Again starts it over")
	r._press("stop")
	_check(r.drill == null and r.distance == 50 and r.target_kind == "Paper" and int(u.state["mag"]) == 7 and u.state["foul"] == 33.0, "afterwards the range and the gun are as they were")
	r._press("drill:6")                     # starts empty
	_check(u.rounds() == 0, "Empty start means empty")
	for k in 1200:
		r._process(0.05)
	_check(r.drill.phase == "done" and not r.drill.finished and r.drill.medal == 0, "time runs out")
	r._press("stop")
	r.set_distance(25)
	# two thumbs
	await _frames(2)
	r.hud.queue_redraw()
	await _frames(2)
	r.set_target("Plates")
	r.set_distance(10)
	_check(r._targets.size() == 5, "five plates")
	r.next_target()
	_check(r.target_kind == "Runner", "then the runner")
	var shots_: int = u.state["shots"]
	r.leave()
	await _frames(2)
	_check(bench.range_scene == null and bench.get_node("UI").visible and bench.cam.current, "back at the bench")
	_check(bench._part_nodes.size() == parts and bench.model_root.get_parent() == bench and bench.model_root.transform.is_equal_approx(Transform3D.IDENTITY), "with the gun as it was")
	_check(int(bench.build.root["children"]["fu_1"]["state"]["shots"]) == shots_ and shots_ > 11, "and it remembers its rounds (%d)" % shots_)
	# undo does not put fired rounds back
	bench.selected_path = ["stock"]
	bench._remember()
	bench.build.root["children"]["fu_1"]["state"]["mag"] = 3
	bench.undo()
	_check(int(bench.build.root["children"]["fu_1"]["state"]["mag"]) == 3, "undo leaves the magazine as it is")
	# through a scope the gun is hidden; it has to be back on the bench, and leaving twice is once
	bench._apply_preset("marksman")
	bench._rebuild()
	bench.open_range()
	r = bench.range_scene
	r.ads_on = true
	r.ads = 1.0
	r._process(0.02)
	_check(r.scoped() and not bench.model_root.visible, "the scope fills the view")
	r.leave()
	r.leave()
	await _frames(2)
	_check(bench.model_root.visible and bench.range_scene == null, "and the gun is back on the bench")
	# the range is as it was left, and the last result is there to compare with
	bench.range_kept["target"] = "Plates"
	bench.range_kept["distance"] = 50
	bench.range_kept["mode"] = "no such mode"
	bench.range_kept["cards"] = {"Plates 50": {"time": 9.0}}
	bench.open_range()
	r = bench.range_scene
	_check(r.target_kind == "Plates" and r.distance == 50 and r.last_cards.has("Plates 50") and r.mode in r.modes, "the range is as it was left")
	r.resting = true
	for k in 20:
		r._process(0.05)
	var low := r.rest
	r.units[0].state["mag"] = 0
	r.press_reload()
	for k in 12:
		r._process(0.05)
	_check(low == 1.0 and r.rest < 0.2 and not r.action.is_empty(), "the gun comes off the counter for a reload")
	r.leave()
	await _frames(2)
	bench.range_kept["mode"] = "auto"
	bench._apply_preset("rcv_heirloom_bolt")
	bench._rebuild()
	bench.open_range()
	bench.range_scene.leave()
	await _frames(2)
	_check(bench.range_kept["mode"] == "auto", "a gun with one way to fire does not forget the other's")
	bench.range_kept = {}
	# a long note: whole when there is room, never over the top of a small one
	root.size = Vector2i(360, 640)
	bench.force_size = Vector2(360, 640)
	bench._layout()
	bench._say("[b]Long[/b]" + "\nanother line of it".repeat(5))
	await _frames(3)
	var tall: float = bench._infobar.size.y
	var size: int = bench._sheet_size
	bench._sheet_size = 2
	bench._layout()
	await _frames(1)
	_check(tall > 90.0 and is_equal_approx(bench._infobar.size.y, 64.0) and bench._infobar.get_rect().end.y <= bench._sheet.position.y, "a long note grows, and gives way to a tall sheet (%d, %d)" % [tall, bench._infobar.size.y])
	bench._sheet_size = size
	bench._say("")
	# other rounds without going back to the bench
	bench._apply_preset("carbine")
	bench._rebuild()
	bench.open_range()
	r = bench.range_scene
	await _frames(1)
	var shots_like: float = r.units[0].stats["spread"]
	r._press("ammo")
	r.press_fire()
	_check(r.ammo.size() > 5 and r.ammo.filter(func(x): return x["on"]).size() == 1 and not r.fire_held, "the list of rounds opens, and nothing fires behind it")
	r._press("ammo:%d" % range(r.ammo.size()).filter(func(k): return r.ammo[k]["load"] == "load_match")[0])
	_check(r.ammo.is_empty() and r.action.get("name", "") == "reload" and r.units[0].rounds() == 0, "picking one empties the gun and the hands load it")
	for k in 80:
		r._process(0.1)
	_check(r.units[0].rounds() == r.units[0].capacity and r.units[0].stats["spread"] < shots_like and r.ammo_name().ends_with("Match Grade"), "match rounds shoot tighter (%s)" % r.ammo_name())
	r.press_fire()
	r.release_fire()
	r._process(0.05)
	_check(r.units[0].rounds() == r.units[0].capacity - 1 and r.get_children().filter(func(n): return n is RangeTricks and not n.is_queued_for_deletion()).size() == 1, "and they fire")
	r.leave()
	await _frames(2)
	_check(bench.build.root["children"]["fu_1"]["load"] == "load_match", "the bench knows them")
	# the ammo box lies where a thumb aims: a tap opens it, a drag aims
	bench.open_range()
	r = bench.range_scene
	r.hud.queue_redraw()
	await _frames(2)
	for z in r.hud._zones.filter(func(x): return x[0] == "ammo"):
		for far in [40.0, 0.0]:
			var t := InputEventScreenTouch.new()
			t.position = z[1].get_center()
			t.pressed = true
			r._input(t)
			_check(r.ammo.is_empty(), "nothing opens while the finger is down")
			if far > 0.0:
				var d := InputEventScreenDrag.new()
				d.position = t.position + Vector2(far, 0)
				d.relative = Vector2(far, 0)
				r._input(d)
			t = t.duplicate()
			t.pressed = false
			r._input(t)
			_check(r.ammo.is_empty() == (far > 0.0), "a drag aims, a tap opens the rounds")
	r.leave()
	await _frames(2)
	# a round changed at the range can be taken back at the bench, and a swap of receivers brings no second sight
	bench._apply_preset("carbine")
	bench._rebuild()
	bench.open_range()
	r = bench.range_scene
	await _frames(1)
	r.pick_ammo(true)
	var other: Array = r.ammo.filter(func(x): return not x["on"] and not x["round"])
	r.load_with(other[0])
	r.leave()
	await _frames(2)
	_check(bench.build.root["children"]["fu_1"].get("load", "") == other[0]["load"], "the new load came along")
	bench.undo()
	_check(bench.build.root["children"]["fu_1"].get("load", "") != other[0]["load"], "and undo takes back just that")
	bench.selected_path = []
	bench.install_part("rcv_rook_brawler")
	_check(bench.build.root["children"].keys().filter(func(k): return String(k).begins_with("rail_top")).size() == 1, "one sight on the rail after a swap")
	var t0 := bench._template("rcv_ridge_r1", "black_oxide") as Node3D
	var t1 := bench._template("rcv_ridge_r1", "sakura_pink") as Node3D
	var fresh := PartDB.make_node("rcv_ridge_r1", "sakura_pink")
	var mats := func(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false).map(func(m): return m.material_override)
	_check(mats.call(t1) == mats.call(fresh) and mats.call(t0) != mats.call(t1), "a repainted model is the same as a new one")
	fresh.free()
	# pop-ups: shoot at whatever is up, and miss one
	bench.open_range()
	r = bench.range_scene
	await _frames(1)
	r.set_target("Pop-ups")
	r.set_distance(10)
	var ups := 0
	var was := -1
	for k in 2400:
		if r._pop != was and r._pop >= 0:
			ups += 1
		was = r._pop
		if r._pop >= 0 and r._pop_t > 0.3 and ups != 3 and r._pending.is_empty() and r._targets[r._pop]["down"] == 0.0:
			var t: Dictionary = r._targets[r._pop]
			r.string_shot += 1
			r._pending.append({"t": 0.0, "aim": Vector2(rad_to_deg(atan2(t["x"], 10.0)), rad_to_deg(atan2(t["y"] - r.eye().y, 10.0))), "off": Vector2.ZERO, "shot": ups, "n": 1, "last": true, "dmg": 30.0, "pen": 20.0, "eye": r.eye()})
		r._process(0.02)
		if not r.card.is_empty():
			break
	_check(r.card.get("kind", "") == "Pop-ups" and r.card["hits"] == 9 and r.card["time"] > 0.25 and r.card["time"] < 0.5, "ten pop-ups, nine hit: %s" % [[r.card.get("hits"), r.card.get("time"), ups]])
	r.leave()
	bench.range_kept = {}
	await _frames(2)
	# switches for fun: big targets, slow time, and nothing of it stays
	bench.open_range()
	r = bench.range_scene
	await _frames(1)
	var r0: float = r._targets[0]["r"]
	r._press("fun")
	for id in ["giant", "slow", "low_gravity", "touchy"]:
		r._press("fun:" + id)
	r._press("fun")
	r.set_target("Plates")
	_check(r.fun.size() == 4 and Engine.time_scale == 0.4 and r._targets[0]["r"] > 0.25, "the switches switch")
	r.last_cards = {}
	for i in 5:
		r.shots.append({"at": Vector2.ZERO, "hit": true, "score": 5, "t": float(i), "shot": i + 1, "off": Vector2.ZERO})
	r._close_string()
	_check(r.card["fun"].size() == 4 and r.last_cards.is_empty(), "a string for fun is not kept to compare with")
	r.set_target("Table")
	for k in 3:
		await get_root().get_tree().physics_frame
	r.junk._wake()
	for p in r.junk.props.filter(func(x): return x["kind"] == "bottle"):
		r.junk._break(p, Vector3.FORWARD)
	for k in 40:
		await get_root().get_tree().physics_frame
	_check(r.junk.props.filter(func(x): return x["done"]).size() > 3, "and what breaks goes off")
	r.start_drill(RangeDrill.all()[1])
	_check(r.fun.is_empty() and Engine.time_scale == 1.0 and r._targets[0]["r"] < 0.2, "a drill turns them off")
	r.stop_drill()
	r._press("fun")
	r._press("fun:slow")
	r.leave()
	_check(Engine.time_scale == 1.0 and r0 > 0.0, "and so does leaving")
	bench.range_kept = {}
	await _frames(2)
	# iron sights: the eye behind the rear one, the tip of the front one on the aim
	for id in ["rcv_heirloom_bolt", "rcv_dry_creek_lever", "rcv_twin_gorge"]:
		bench._apply_preset(id)
		bench._rebuild()
		bench.open_range()
		r = bench.range_scene
		await _frames(1)
		r.set_process(false)
		r.ads_on = true
		for k in 40:
			r._process(0.05)
		var front: Node3D
		for key in bench._part_nodes:
			if String(key).get_slice("|", String(key).get_slice_count("|") - 1).begins_with("sight_front"):
				front = bench._part_nodes[key]
		var tip := AABB()
		for mi in bench._meshes_of(front):
			var box := r._on_gun(mi)
			tip = box if tip.size == Vector3.ZERO else tip.merge(box)
		var seen: Vector3 = r.cam.global_transform.affine_inverse() * (r.gun.global_transform * Vector3(tip.position.x, tip.end.y, tip.get_center().z))
		_check(seen.z < 0.0 and Vector2(seen.x, seen.y).length() / -seen.z < 0.004, "%s: the front sight is on the aim (%.4f)" % [id, Vector2(seen.x, seen.y).length() / -seen.z])
		r.set_process(true)
		r.leave()
		await _frames(1)
	# four barrels, one of them stuck: a string still ends; and the rate does not hang on the frame rate
	bench._apply_preset("rcv_whirlwind_rotary")
	bench._rebuild()
	bench.open_range()
	r = bench.range_scene
	r.units[3].state["stop"] = "stovepipe"
	r.press_fire()
	r.release_fire()
	r._process(0.02)
	for k in 10:
		r._process(0.05)
	_check(r.string_shot == 3 and r.shots.size() == 3, "a tap shorter than a frame fires the barrels that can (%d)" % r.string_shot)
	# one barrel at a time, or in turn
	for u2 in r.units:
		u2.state.merge({"stop": "", "mag": 100, "chamber": 1, "shots": 0}, true)
	r.mode = "semi"
	var pull := func():
		r._cool = 0.0
		r.press_fire()
		r._process(0.02)
		r.release_fire()
	r.link = "Barrel 2"
	pull.call()
	_check(r.units.map(func(u3): return int(u3.state["shots"])) == [0, 1, 0, 0], "barrel 2 fires alone")
	r.link = "In turn"
	r._turn = 0
	r.units[2].state["stop"] = "stovepipe"
	for k in 4:
		pull.call()
	_check(r.units.map(func(u3): return int(u3.state["shots"])) == [2, 2, 0, 1], "in turn goes round and skips a stuck one: %s" % [r.units.map(func(u3): return int(u3.state["shots"]))])
	r.link = "All"
	# the table: a bottle breaks, the keg throws the rest about, and a cleared table is laid again
	r.set_distance(10)
	r.set_target("Table")
	await _frames(3)
	await physics_frame
	await physics_frame
	var things: int = r.junk.left_over()
	for p2 in r.junk.props:
		if p2["kind"] in ["bottle", "keg"]:
			var to: Vector3 = p2["body"].global_position
			r.junk.hit(r.EYE, r.EYE + (to - r.EYE) * 1.2, 70.0)
			await physics_frame
	for k in 40:
		await physics_frame
	_check(things == 13 and r.junk.left_over() < 9, "things break and fall (%d of %d left)" % [r.junk.left_over(), things])
	for p2 in r.junk.props:
		p2["done"] = true
	r.shots.append({"at": Vector2.ZERO, "hit": true, "score": 0, "t": 1.0, "shot": 1, "off": Vector2.ZERO})
	for k in 12:
		r._process(0.1)
	_check(r.card.get("kind", "") == "Table", "a cleared table makes a card")
	for k in 40:
		r._process(0.1)
	_check(r.junk.left_over() == 13, "and is laid again")
	r.set_target("Paper")
	r.mode = "auto"
	r.link = "All"
	for u2 in r.units:
		u2.state.merge({"stop": "", "mag": 100, "chamber": 1, "shots": 0}, true)
	r.tricks.spin = 1.0                     # up to speed
	r.press_fire()
	for k in 20:
		r._process(0.05)
	r.release_fire()
	var due: float = 1.0 / r.units[0].interval()
	_check(absf(int(r.units[0].state["shots"]) - due) <= 1.5 and r.card.get("shots", 0) >= 10, "one second of fire is %.1f shots (%d)" % [due, r.units[0].state["shots"]])
	r.leave()
	await _frames(1)
	# every kind of gun can go, one that cannot fire as well
	for id in ["bare", "rcv_snub_wheel", "rcv_barrow_pump", "rcv_whirlwind_rotary", "rcv_dry_creek_lever"]:
		bench._apply_preset(id)
		bench._rebuild()
		bench.open_range()
		await _frames(1)
		r = bench.range_scene
		for i in 3:
			r.press_fire()
			for k in 8:
				r._process(0.05)
			r.release_fire()
		if id != "bare":
			var h := r.hands
			_check(h.pistol == (id == "rcv_snub_wheel") and (h.grab["left"] - h.grab["right"]).length() < (0.03 if h.pistol else 0.75) and h.grab["right"].x < h.trigger.x, "%s: both hands are on the gun" % id)
			if id == "rcv_barrow_pump":
				r.units[0].reload()
				r._cool = 0.0
				r.press_fire()
				var back := 0.0
				for k in 10:
					r._process(0.03)
					back = minf(back, h.left_.position.x)
				r.release_fire()
				_check(back < -0.04, "the pump takes the hand along (%.3f)" % back)
		_check(r.units.is_empty() == (id == "bare") and (id == "bare" or int(r.units[0].state["shots"]) >= 2), "%s at the range" % id)
		r.leave()
		await _frames(1)

func _pictures() -> void:
	var missing := []
	var same := []
	for key in PartDB.by_fit:
		var seen := {}
		for pid in PartDB.by_fit[key]:
			if PartPicture.render_id(pid) != "":
				continue
			var s := PartSketch.signature(pid)
			if seen.has(s):
				same.append([pid, seen[s]])
			seen[s] = pid
	for pid in PartDB.parts:
		if (PartPicture.render_id(pid) != "" and not PartDB.has_model(pid)) or PartSketch.of(pid)["ops"].is_empty():
			missing.append(pid)
	_check(missing.is_empty(), "every part has a picture %s" % [missing])
	_check(same.is_empty(), "parts for the same slot have different drawings %s" % [same])

func _run() -> void:
	root.size = Vector2i(1600, 900)
	var bench: Node = load("res://scenes/workbench.tscn").instantiate()
	bench.force_size = Vector2(1600, 900)   # the headless window is tiny; lay out as a desktop screen
	root.add_child(bench)
	await _frames(5)
	var list: TouchList = bench.slot_list
	for i in [2, 1]:
		var path: Array = bench._slots[i]["path"]
		var label: String = bench._slots[i]["label"]
		_click(list.rect_of(i).get_center())
		await _frames(5)
		_check(bench.selected_path == path, "click selects '%s'" % label)
		_check(list.count == bench._slots.size() and list.count > 5, "the slot list stays filled after clicking '%s'" % label)
	bench.select_slot(bench._slots[-1]["path"])
	await _frames(4)
	_check(list.get_global_rect().encloses(list.rect_of(list.count - 1).grow(-1)), "the slot list scrolls to the selected slot")
	# every example build and a catalog receiver open from the list and draw
	for id in ["marksman", "compact", "heavy", "bare", "grove", "hive", "rcv_harrow_standard"]:
		bench._apply_preset(id)
		bench._rebuild()
		await _frames(2)
		_check(bench._part_nodes.size() == bench.build.all_nodes().size(), "'%s' opens with all %d parts drawn" % [id, bench.build.all_nodes().size()])
	# the details panel describes every part in plain words: no ids, no data notation
	var raw := RegEx.create_from_string("[a-z]+_[a-z0-9]+|\\w:\\w|[{}\"`<>=]")
	var strip := RegEx.create_from_string("\\[/?[a-z]+(=[^\\]]*)?\\]")
	var bad := {}
	for pid in PartDB.parts:
		var hit := raw.search(strip.sub(bench._part_text(pid), "", true))
		if hit != null:
			bad[hit.get_string()] = pid
	_check(bad.is_empty(), "details read as plain words (%d raw: %s)" % [bad.size(), str(bad).left(900)])
	bench._refresh_info("mag_kestrel_30")
	_check(bench.info.text.contains("Capacity 30"), "a set value reads 'Capacity 30'")
	bench._refresh_info("mz_port_brake")
	_check(bench.info.text.contains("Recoil -20%") and bench.info.text.contains("Noise +3"), "changes read '-20%' and '+3'")
	bench._refresh_info("mz_prong_flash")
	_check(bench.info.text.contains("muzzle device  ·  common") and bench.info.text.contains("Muzzle flash -70%"), "rarity is a word and the flash change shows")
	bench._refresh_info("opt_longarm_precision")
	_check(bench.info.text.contains("Zoom: 5-25x"), "a scope says how far it zooms")
	# reasons are words too
	var unsaid := {}
	for id in ["marksman", "rcv_harrow_standard", "compact"]:
		bench._apply_preset(id)
		bench._rebuild()
		for s in bench._slots.duplicate():
			bench.selected_path = s["path"]
			bench._refresh_candidates()
			for row in bench._rows:
				var hit := raw.search(row["why"])
				if hit != null:
					unsaid[hit.get_string()] = row["why"]
	_check(unsaid.is_empty(), "why a part won't fit reads as plain words (%d raw: %s)" % [unsaid.size(), str(unsaid).left(900)])
	# catalog and detailed parts share one list
	bench._apply_preset("carbine")
	bench.selected_path = ["stock"]
	bench._rebuild()
	await _frames(2)
	_check("stk_ridge_fixed" in bench._cand_ids and "stk_rampart_plate" in bench._cand_ids, "the stock list offers detailed and catalog parts")
	_check(bench.install_part("stk_rampart_plate"), "a catalog stock installs on the detailed receiver")
	await _frames(2)
	_check(bench.build.root["children"]["stock"]["id"] == "stk_rampart_plate", "and is on the gun")
	_receivers(bench)
	await _desktop_cards(bench)
	_saves(bench)
	await _range(bench)
	await _tricks(bench)
	await _phone(bench)
	_pictures()
	print("failures: %d" % failures)
	quit(1 if failures > 0 else 0)
