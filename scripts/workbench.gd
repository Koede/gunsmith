extends Node3D
## Workbench: assemble a build from parts, swap parts per slot, inspect (orbit, x-ray, explode, animate).
## Command line (after `--`): --preset <id>  --shot <file.png>  --cam yaw,pitch,dist  --xray  --explode <0..1>
##                            --anim <0..1>  --target x,y,z  --finish <id>  --select <anchor/path>  --wire

var build := Build.new()
var selected_path: Array = []          # anchors from root to the selected slot
var model_root: Node3D
var cam: Camera3D
var cam_target := Vector3(0.05, 0.0, 0.0)
var yaw := -32.0
var pitch := 14.0
var dist := 0.95
var turntable := false
var xray := false
var explode := 0.0
var animate := false
var anim_t := 0.0
var show_anchors := true
var force_lod := -1
var catalog_mode := false
var catalog_filter := ""
var presets := []
var _template_cache := {}
var _part_nodes := {}                  # path key -> Node3D
var _animated: Array = []
var _anchor_gizmos: Node3D
var _shot_path := ""
var _frames := 0

# touch / camera feel
var _touches := {}                     # finger index -> logical position (viewport fingers only)
var _ui_fingers := {}                  # fingers that started on a panel; the GUI owns them
var _tap := {}                         # finger index -> {pos, t, moved}
var _orbit_vel := Vector2.ZERO         # deg/s fling after a one-finger orbit
var _last_drag_ms := 0
var _last_tap_ms := 0
var _last_tap_pos := Vector2.ZERO
var _mouse_down_pos := Vector2.ZERO
var _mouse_dragged := false
var _tri_cache := {}                   # mesh id -> TriangleMesh
var ui_scale := 1.0
var compact := false
var _left_panel: PanelContainer
var _right_panel: PanelContainer
var _topbar: HBoxContainer
var _left_open := false
var _pair: BoxContainer
var _l2: Label
var _title: Label
var _right_open := false

# UI
var tree: Tree
var cand_list: ItemList
var info: RichTextLabel
var status: Label
var finish_opt: OptionButton
var preset_opt: OptionButton
var _cand_ids: Array = []
var _cand_offer := {}
var _cand_parent := {}

func _ready() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	_load_presets()
	_make_environment()
	model_root = Node3D.new()
	add_child(model_root)
	_anchor_gizmos = Node3D.new()
	add_child(_anchor_gizmos)
	_build_ui()
	var args := _parse_args()
	var preset_id: String = args.get("preset", "carbine")
	_apply_preset(preset_id)
	if args.has("finish"):
		_set_all_finish(args["finish"])
	if args.has("catalog"):
		catalog_mode = true
		catalog_filter = "" if args["catalog"] == "1" else String(args["catalog"])
		force_lod = 0
	if args.has("target"):
		var t: PackedStringArray = args["target"].split(",")
		cam_target = Vector3(float(t[0]), float(t[1]), float(t[2]))
	if args.has("xray"):
		xray = true
	if args.has("explode"):
		explode = float(args["explode"])
	if args.has("anim"):
		animate = false
		anim_t = float(args["anim"])
	if args.has("select"):
		selected_path = Array(String(args["select"]).split("|"))
		if args["select"] == "none":
			selected_path = ["__none__"]
	if args.has("wire"):
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME
	if args.has("hideui"):
		$UI.visible = false
	if args.has("lod"):
		force_lod = int(args["lod"])
	_rebuild()
	if not args.has("target"):
		_frame_build()
	if args.has("cam"):
		var c: PackedStringArray = args["cam"].split(",")
		yaw = float(c[0]); pitch = float(c[1])
		if c.size() > 2 and float(c[2]) > 0.0:
			dist = float(c[2])
	if args.has("shot"):
		_shot_path = args["shot"]

func _parse_args() -> Dictionary:
	var out := {}
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		var k := String(a[i])
		if k.begins_with("--"):
			var key := k.substr(2)
			if i + 1 < a.size() and not String(a[i + 1]).begins_with("--"):
				out[key] = a[i + 1]
				i += 1
			else:
				out[key] = "1"
		i += 1
	return out

func _load_presets() -> void:
	# Finished example builds first, then one entry per receiver, grouped by class. Picking a receiver seats its unit
	# bundle and fills the gun.
	presets = []
	for p in JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/presets.json")):
		presets.append({"id": p["id"], "name": "★ " + String(p["name"]), "tree": p["tree"]})
	var rows := []
	for rid in PartDB.by_category.get("receiver", []):
		var rec := PartDB.get_part(rid)
		rows.append({"id": rid, "name": "%s · %s" % [String(rec.get("class", "")).capitalize(), rec["name"]], "class": rec.get("class", "")})
	rows.sort_custom(func(a, b): return a["name"] < b["name"])
	presets.append_array(rows)

# --- environment -------------------------------------------------------------------

func _make_environment() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.50, 0.58, 0.72)
	sm.sky_horizon_color = Color(0.92, 0.93, 0.96)
	sm.ground_horizon_color = Color(0.62, 0.62, 0.64)
	sm.ground_bottom_color = Color(0.22, 0.22, 0.24)
	sm.sky_energy_multiplier = 1.3
	sm.sun_angle_max = 18.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.085, 0.09, 0.10)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 0.06
	env.ssao_intensity = 2.0
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_hdr_threshold = 1.2
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48, -35, 0)
	key.light_energy = 3.0
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 4.0
	key.shadow_bias = 0.01
	key.shadow_normal_bias = 0.6
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 140, 0)
	rim.light_energy = 1.2
	rim.light_color = Color(0.75, 0.85, 1.0)
	add_child(rim)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0.3, 0.6, 0.8)
	fill.light_energy = 1.2
	fill.omni_range = 4.0
	add_child(fill)
	# bench surface
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(6, 6)
	floor_mi.mesh = pm
	floor_mi.position = Vector3(0.05, -0.30, 0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.10, 0.105, 0.115)
	fm.roughness = 0.85
	fm.metallic = 0.0
	floor_mi.material_override = fm
	add_child(floor_mi)
	cam = Camera3D.new()
	cam.fov = 38
	cam.near = 0.01
	cam.far = 40.0
	add_child(cam)
	cam.current = true

# --- UI ----------------------------------------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	_setup_scale()
	var theme := Theme.new()
	theme.default_font_size = 16
	theme.set_constant("v_separation", "Tree", 14)
	theme.set_constant("v_separation", "ItemList", 14)
	theme.set_constant("h_separation", "CheckBox", 10)
	theme.set_constant("separation", "VBoxContainer", 6)
	var left := PanelContainer.new()
	left.theme = theme
	_left_panel = left
	layer.add_child(left)
	var lv := VBoxContainer.new()
	left.add_child(lv)
	var title := Label.new()
	title.text = "GUNSMITH  /  Workbench"
	title.add_theme_font_size_override("font_size", 18)
	lv.add_child(title)
	preset_opt = OptionButton.new()
	preset_opt.custom_minimum_size.y = 44
	for p in presets:
		preset_opt.add_item(p["name"])
	preset_opt.item_selected.connect(func(i): _apply_preset(presets[i]["id"]); _rebuild())
	lv.add_child(preset_opt)
	var l1 := Label.new()
	l1.text = "Build (tap a slot or a part)"
	lv.add_child(l1)
	_pair = BoxContainer.new()
	_pair.vertical = true
	_pair.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(_pair)
	tree = Tree.new()
	tree.custom_minimum_size = Vector2(0, 90)
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tree.hide_root = true
	tree.item_selected.connect(_on_tree_selected)
	_pair.add_child(tree)
	var cv := VBoxContainer.new()
	cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pair.add_child(cv)
	var l2 := Label.new()
	l2.text = "Parts that fit this slot (tap to preview, double-tap to install)"
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.custom_minimum_size.x = 200   # an autowrap label with no width asks for a huge height
	_l2 = l2
	cv.add_child(l2)
	cand_list = ItemList.new()
	cand_list.custom_minimum_size = Vector2(0, 90)
	cand_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cand_list.item_selected.connect(_on_cand_clicked)
	cand_list.item_activated.connect(_on_cand_install)
	cv.add_child(cand_list)
	var row := HBoxContainer.new()
	lv.add_child(row)
	var rem := Button.new()
	rem.text = "Remove part"
	rem.custom_minimum_size.y = 44
	rem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rem.pressed.connect(_on_remove)
	row.add_child(rem)
	var inst_btn := Button.new()
	inst_btn.text = "Install selected"
	inst_btn.custom_minimum_size.y = 44
	inst_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inst_btn.pressed.connect(func():
		var sel_i := cand_list.get_selected_items()
		if sel_i.size() > 0:
			_on_cand_install(sel_i[0]))
	row.add_child(inst_btn)
	_title = title

	var right := PanelContainer.new()
	right.theme = theme
	_right_panel = right
	layer.add_child(right)
	var rv := VBoxContainer.new()
	right.add_child(rv)
	var fl := Label.new()
	fl.text = "Finish (applies to whole gun)"
	rv.add_child(fl)
	finish_opt = OptionButton.new()
	finish_opt.custom_minimum_size.y = 44
	var fids := Mats.finishes.keys()
	for fid in fids:
		finish_opt.add_item(Mats.finishes[fid]["name"])
		finish_opt.set_item_metadata(finish_opt.item_count - 1, fid)
	finish_opt.item_selected.connect(func(i): _set_all_finish(finish_opt.get_item_metadata(i)); _rebuild())
	rv.add_child(finish_opt)
	_add_check(rv, "Animate firing cycle", false, func(v): animate = v)
	_add_check(rv, "X-ray shell (see internals)", false, func(v): xray = v; _apply_xray())
	_add_check(rv, "Turntable", false, func(v): turntable = v)
	_add_check(rv, "Show slot markers", true, func(v): show_anchors = v; _anchor_gizmos.visible = v)
	_add_check(rv, "Wireframe", false, func(v): get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if v else Viewport.DEBUG_DRAW_DISABLED)
	var el := Label.new()
	el.text = "Explode"
	rv.add_child(el)
	var es := HSlider.new()
	es.min_value = 0.0
	es.max_value = 1.0
	es.step = 0.01
	es.custom_minimum_size.y = 40
	es.value_changed.connect(func(v): explode = v; _rebuild(false))
	rv.add_child(es)
	var ll := Label.new()
	ll.text = "LOD"
	rv.add_child(ll)
	var lo := OptionButton.new()
	lo.custom_minimum_size.y = 44
	for t in ["Auto (by distance)", "Force LOD 0 (full)", "Force LOD 1", "Force LOD 2"]:
		lo.add_item(t)
	lo.item_selected.connect(func(i): force_lod = i - 1)
	rv.add_child(lo)
	var fr := Button.new()
	fr.text = "Frame build (F)"
	fr.custom_minimum_size.y = 44
	fr.pressed.connect(_frame_build)
	rv.add_child(fr)
	info = RichTextLabel.new()
	info.bbcode_enabled = true
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(0, 120)
	rv.add_child(info)

	_topbar = HBoxContainer.new()
	_topbar.theme = theme
	_topbar.add_theme_constant_override("separation", 8)
	layer.add_child(_topbar)
	var bb := Button.new()
	bb.text = "Parts"
	bb.custom_minimum_size = Vector2(96, 48)
	bb.pressed.connect(func(): _toggle_drawer(true))
	_topbar.add_child(bb)
	var ob := Button.new()
	ob.text = "Options"
	ob.custom_minimum_size = Vector2(96, 48)
	ob.pressed.connect(func(): _toggle_drawer(false))
	_topbar.add_child(ob)
	var fb := Button.new()
	fb.text = "Frame"
	fb.custom_minimum_size = Vector2(80, 48)
	fb.pressed.connect(_frame_build)
	_topbar.add_child(fb)

	status = Label.new()
	status.theme = theme
	status.add_theme_font_size_override("font_size", 14)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size.x = 200
	layer.add_child(status)
	get_viewport().size_changed.connect(_layout)
	_layout()

func _setup_scale() -> void:
	# On a phone the canvas is in device pixels; scale the UI so text and buttons are CSS-pixel sized.
	var sc := 1.0
	if OS.has_feature("web") or DisplayServer.is_touchscreen_available():
		sc = clampf(DisplayServer.screen_get_scale(), 1.0, 4.0)
	ui_scale = sc
	get_window().content_scale_factor = sc

func _toggle_drawer(left: bool) -> void:
	if left:
		_left_open = not _left_open
		if _left_open and compact:
			_right_open = false
	else:
		_right_open = not _right_open
		if _right_open and compact:
			_left_open = false
	_layout()

var force_size := Vector2.ZERO          # tests set this: a headless window reports 64x64

func _logical_size() -> Vector2:
	if force_size != Vector2.ZERO:
		return force_size
	# Window size in UI units; reading the window directly avoids a stale value right after the scale changes.
	return Vector2(get_window().size) / maxf(ui_scale, 0.01)

func _layout() -> void:
	if _left_panel == null:
		return
	var vs := _logical_size()
	compact = vs.x < 900.0
	var pw := 340.0
	if compact:
		pw = minf(360.0, vs.x - 64.0)
	_topbar.visible = compact
	_topbar.position = Vector2(8, 8)
	_left_panel.visible = (not compact) or _left_open
	_right_panel.visible = (not compact) or _right_open
	var short := vs.y < 520.0           # landscape phone: put the slot tree and the part list side by side
	if compact and short:
		pw = minf(vs.x - 80.0, 620.0)
	_pair.vertical = not (compact and short)
	_title.visible = not (compact and short)
	_l2.visible = not (compact and short)
	var top := 8.0 if not compact else 64.0
	_left_panel.position = Vector2(8, top)
	_left_panel.size = Vector2(pw, vs.y - top - 8.0)
	_right_panel.size = Vector2(pw, vs.y - top - 8.0)
	_right_panel.position = Vector2(vs.x - pw - 8.0, top)
	if compact:
		status.position = Vector2(8, vs.y - 44.0)
		status.size = Vector2(vs.x - 16.0, 40.0)
		status.visible = not (_left_open or _right_open)
	else:
		status.position = Vector2(360, vs.y - 52.0)
		status.size = Vector2(maxf(100.0, vs.x - 720.0), 44.0)
		status.visible = true

func _add_check(parent: Control, text: String, val: bool, cb: Callable) -> void:
	var c := CheckBox.new()
	c.custom_minimum_size.y = 40
	c.text = text
	c.button_pressed = val
	c.toggled.connect(cb)
	parent.add_child(c)

# --- presets / data ---------------------------------------------------------------------

func _apply_preset(preset_id: String) -> void:
	for i in presets.size():
		if presets[i]["id"] == preset_id:
			var fin := build.default_finish
			if presets[i].has("tree"):
				build = Build.new()
				build.root = build.from_dict(presets[i]["tree"])
			else:
				build = Build.for_receiver(preset_id)
				Autofill.fill(build)
			build.default_finish = fin
			selected_path = []
			if preset_opt:
				preset_opt.select(i)
			return

func _set_all_finish(fid: String) -> void:
	build.default_finish = fid
	for n in build.all_nodes():
		n["finish"] = fid

func _node_at(path: Array) -> Dictionary:
	return build.node_at(path)

func _slot_for(parent: Dictionary, key: String) -> Dictionary:
	return build.slot_for(parent, key)

func _is_shell(rec: Dictionary) -> bool:
	return rec.get("shell", false) or rec.get("category", "") in ["receiver", "handguard"]

# --- assembly ---------------------------------------------------------------------------

func _template(part_id: String, finish: String) -> Node3D:
	var key := part_id + "|" + finish
	if not _template_cache.has(key):
		_template_cache[key] = PartDB.make_node(part_id, finish)
	return _template_cache[key]

func _clone(src: Node3D) -> Node3D:
	var n: Node3D
	if src is MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.mesh = src.mesh
		mi.material_override = src.material_override
		mi.visibility_range_begin = src.visibility_range_begin
		mi.visibility_range_end = src.visibility_range_end
		mi.visibility_range_begin_margin = src.visibility_range_begin_margin
		mi.visibility_range_end_margin = src.visibility_range_end_margin
		mi.visibility_range_fade_mode = src.visibility_range_fade_mode
		n = mi
	else:
		n = Node3D.new()
	n.name = src.name
	n.transform = src.transform
	for m in src.get_meta_list():
		n.set_meta(m, src.get_meta(m))
	for c in src.get_children():
		n.add_child(_clone(c))
	return n

func _rebuild(full: bool = true) -> void:
	for c in model_root.get_children():
		c.queue_free()
	for c in _anchor_gizmos.get_children():
		c.queue_free()
	_part_nodes.clear()
	_animated.clear()
	if catalog_mode:
		_build_catalog()
		_refresh_tree()
		_update_status()
		return
	_place(build.root, model_root, [], Transform3D.IDENTITY)
	_apply_xray()
	_refresh_tree()
	_refresh_candidates()
	_refresh_info()
	_update_status()

func _place(node: Dictionary, parent: Node3D, path: Array, local_xf: Transform3D, parent_tpl: Node3D = null) -> void:
	var rec := PartDB.get_part(node["id"])
	var fin: String = node["finish"] if node["finish"] != "" else build.default_finish
	var tpl := _template(node["id"], fin)
	var inst := _clone(tpl)
	inst.set_meta("path", path)
	inst.set_meta("shell", _is_shell(rec))
	var mount := PartDB.anchor_transform(tpl, "mount")
	inst.transform = local_xf * mount.affine_inverse()
	parent.add_child(inst)
	_part_nodes["|".join(path)] = inst
	for c in inst.get_children():
		if c.has_meta("anim") and not (c.get_meta("anim") as Dictionary).is_empty():
			_animated.append(c)
	for s in build.slots_of_node(node):
		var axf := PartDB.slot_transform(tpl, s, parent_tpl, inst.transform)
		var child_path := path + [s["key"]]
		var ex := Vector3.ZERO
		if explode > 0.0 and s["offer"]["type"] != "fire_unit":      # a unit bundle has no body: its parts spread, it stays
			var d := axf.origin.normalized() if axf.origin.length() > 0.01 else Vector3.UP
			var hint: Array = s["offer"].get("explode", [])
			if hint.size() == 3:
				d = Vector3(hint[0], hint[1], hint[2])
			ex = d.normalized() * explode * 0.075
		var slot_xf := Transform3D(axf.basis, axf.origin + ex)
		if node["children"].has(s["key"]):
			_place(node["children"][s["key"]], inst, child_path, slot_xf, tpl)
		else:
			_add_gizmo(inst, slot_xf, child_path, s["offer"])
	_apply_selection_highlight(inst, path)

# Optional slots inside the gun: their markers would cover the receiver, and a tap picks markers first, so they only show
# when the inside does (x-ray or explode). They are always in the Build tree.
const INSIDE_TYPES := ["chamber", "firing_pin", "recoil_spring", "buffer"]

func _marker_reachable(g: Node3D) -> bool:
	return xray or explode > 0.0 or not g.get_meta("inside", false)

func _add_gizmo(parent: Node3D, xf: Transform3D, path: Array, offer: Dictionary) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.0045
	sm.height = 0.009
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sel: bool = (path == selected_path)
	m.albedo_color = Color(0.2, 0.9, 1.0, 0.95) if sel else (Color(1.0, 0.75, 0.2, 0.85) if offer.get("rule", "optional") == "required" else Color(0.6, 0.65, 0.7, 0.6))
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	mi.material_override = m
	mi.transform = xf
	mi.set_meta("inside", offer.get("rule", "optional") != "required" and offer["type"] in INSIDE_TYPES)
	mi.visible = show_anchors and _marker_reachable(mi)
	mi.set_meta("gizmo", true)
	mi.set_meta("path", path)
	if sel:
		mi.scale = Vector3.ONE * 1.5
	parent.add_child(mi)

func _apply_selection_highlight(inst: Node3D, path: Array) -> void:
	if path != selected_path:
		return
	var ov := StandardMaterial3D.new()
	ov.albedo_color = Color(0.2, 0.8, 1.0, 0.10)
	ov.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ov.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ov.grow = true
	ov.grow_amount = 0.0005
	for mi in _meshes_of(inst):
		mi.material_overlay = ov

func _meshes_of(inst: Node3D) -> Array:
	var out := []
	for c in inst.get_children():
		if c is MeshInstance3D and not c.has_meta("gizmo"):
			out.append(c)
		elif c is Node3D and c.has_meta("anim"):
			for cc in c.get_children():
				if cc is MeshInstance3D:
					out.append(cc)
	return out

var _xray_mats := {}

func _apply_xray() -> void:
	for g in _anchor_gizmos_all():
		g.visible = show_anchors and _marker_reachable(g)
	for key in _part_nodes:
		var inst: Node3D = _part_nodes[key]
		var shell: bool = inst.get_meta("shell", false)
		for mi in _meshes_of(inst):
			var zone: String = mi.get_meta("zone", "")
			var base: Material = mi.get_meta("base_mat") if mi.has_meta("base_mat") else mi.material_override
			if not mi.has_meta("base_mat"):
				mi.set_meta("base_mat", base)
			if xray and (shell or zone in ["glass"]):
				mi.material_override = _xray_of(base)
			else:
				mi.material_override = base

func _xray_of(base: Material) -> Material:
	if _xray_mats.has(base):
		return _xray_mats[base]
	var m: StandardMaterial3D = (base as StandardMaterial3D).duplicate()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color.a = 0.14
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_xray_mats[base] = m
	return m

const CATALOG_ORDER := ["receiver", "barrel", "muzzle_device", "handguard", "stock", "grip", "foregrip", "magazine", "optic", "optic_mount", "laser", "light", "bipod", "sling", "accessory", "extender", "chamber", "firing_pin", "bolt", "trigger_group", "selector", "charging_handle"]

func _build_catalog() -> void:
	var z := 0.0
	for cat in CATALOG_ORDER:
		if catalog_filter != "" and cat != catalog_filter:
			continue
		var x := 0.0
		var row_depth := 0.12
		for pid in PartDB.parts:
			var rec := PartDB.get_part(pid)
			if rec["category"] != cat:
				continue
			var fin := build.default_finish
			var tpl := _template(pid, fin)
			var inst := _clone(tpl)
			var aabb := AABB()
			var first := true
			for mi in _meshes_of(tpl):
				if mi.visibility_range_begin > 0.0 or mi.mesh == null:
					continue
				var bb: AABB = mi.mesh.get_aabb()
				aabb = bb if first else aabb.merge(bb)
				first = false
			var sx := aabb.size.x if not first else 0.1
			var cx := aabb.position.x if not first else 0.0
			var mount := PartDB.anchor_transform(tpl, "mount")
			if rec["category"] == "receiver":
				mount = Transform3D.IDENTITY
			inst.position = Vector3(x - cx, 0.0, z)
			inst.set_meta("shell", _is_shell(rec))
			inst.set_meta("path", [pid])
			model_root.add_child(inst)
			_part_nodes[pid] = inst
			for c in inst.get_children():
				if c.has_meta("anim") and not (c.get_meta("anim") as Dictionary).is_empty():
					_animated.append(c)
			var lbl := Label3D.new()
			lbl.text = rec["name"]
			lbl.font_size = 26
			lbl.pixel_size = 0.0006
			lbl.position = Vector3(x + sx * 0.5, -0.298, z + 0.06)
			lbl.rotation_degrees = Vector3(-90, 0, 0)
			lbl.modulate = Color(0.85, 0.9, 1.0)
			lbl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
			lbl.no_depth_test = false
			model_root.add_child(lbl)
			x += sx + 0.05
		z -= 0.30
	_apply_xray()

# --- tree & lists ---------------------------------------------------------------------------

var _refreshing := false

func _refresh_tree() -> void:
	_refreshing = true
	tree.clear()
	var root_item := tree.create_item()
	var item := tree.create_item(root_item)
	_fill_tree(item, build.root, [], "")
	item.set_collapsed(false)
	_refreshing = false

func _fill_tree(item: TreeItem, node: Dictionary, path: Array, slot_label: String) -> void:
	var rec := PartDB.get_part(node["id"])
	item.set_text(0, ("%s: " % slot_label if slot_label != "" else "") + rec["name"])
	item.set_metadata(0, path)
	if path == selected_path:
		item.select(0)
	for s in build.slots_of_node(node):
		var child_path := path + [s["key"]]
		var child := tree.create_item(item)
		var label := String(s["key"]).replace("_", " ").replace("#", " ")
		if node["children"].has(s["key"]):
			_fill_tree(child, node["children"][s["key"]], child_path, label)
		else:
			child.set_text(0, "%s: (empty)" % label)
			child.set_metadata(0, child_path)
			child.set_custom_color(0, Color(1.0, 0.8, 0.3) if s["offer"].get("rule", "optional") == "required" else Color(0.6, 0.65, 0.7))
			if child_path == selected_path:
				child.select(0)

func _on_tree_selected() -> void:
	if _refreshing:
		return
	var it := tree.get_selected()
	if it == null:
		return
	selected_path = it.get_metadata(0)
	# Tree refuses clear() while it is still handling the click, so rebuild afterwards.
	_rebuild_selection_only.call_deferred()

func _rebuild_selection_only() -> void:
	# The tree is locked while it emits item_selected, so rebuild it after the signal returns.
	_rebuild.call_deferred()

func _slot_of_selection() -> Dictionary:
	# returns {parent, offer, node} for the selected path; for the root, parent is empty
	if selected_path.is_empty():
		return {"parent": {}, "offer": {}, "node": build.root}
	var parent := _node_at(selected_path.slice(0, selected_path.size() - 1))
	if parent.is_empty():
		return {}
	var key: String = selected_path[selected_path.size() - 1]
	return {"parent": parent, "offer": _slot_for(parent, key), "node": parent["children"].get(key, {})}

func _refresh_candidates() -> void:
	cand_list.clear()
	_cand_ids.clear()
	var sel := _slot_of_selection()
	if sel.is_empty():
		return
	_cand_offer = sel["offer"]
	_cand_parent = sel["parent"]
	var pool: Array
	if sel["offer"].is_empty():
		pool = PartDB.by_category.get("receiver", [])
	else:
		var off: Dictionary = sel["offer"]["offer"]
		pool = PartDB.candidates(off["type"], off["standard"], off.get("also_accepts", []))
	var rows := []   # [group, name, id, ok, tip, warn]
	for pid in pool:
		var rec := PartDB.get_part(pid)
		var ok := true
		var tip := ""
		var warn := ""
		if not sel["offer"].is_empty():
			var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
			ok = r["ok"]
			tip = "\n".join(r["reasons"])
			warn = "\n".join(r["warnings"])
		rows.append([0 if (ok and warn == "") else (1 if ok else 2), rec["name"], pid, ok, tip, warn])
	rows.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var shown_blocked := 0
	for row in rows:
		var pid: String = row[2]
		var cur: bool = (not sel["node"].is_empty() and sel["node"]["id"] == pid)
		if row[0] == 2:
			shown_blocked += 1
			if shown_blocked > 60 and not cur:
				continue   # long blocked tails are collapsed; the reason for each is in its tooltip
		var label: String = ("● " if cur else "") + String(row[1])
		if row[5] != "":
			label += "  (!)"
		var i := cand_list.add_item(label)
		_cand_ids.append(pid)
		cand_list.set_item_tooltip(i, row[4] if row[4] != "" else row[5])
		if not row[3]:
			cand_list.set_item_custom_fg_color(i, Color(0.9, 0.35, 0.35))
			cand_list.set_item_tooltip(i, "Cannot install: " + String(row[4]))
		elif row[5] != "":
			cand_list.set_item_custom_fg_color(i, Color(1.0, 0.8, 0.3))
		if cur:
			cand_list.select(i)

func _on_cand_clicked(i: int) -> void:
	_refresh_info(_cand_ids[i])

func _on_cand_install(i: int) -> void:
	install_part(_cand_ids[i])

func install_part(pid: String) -> bool:
	var sel := _slot_of_selection()
	if sel.is_empty() or sel["offer"].is_empty():
		# swapping the root receiver: keep the compatible children
		if selected_path.is_empty():
			build.swap_receiver(pid)
			selected_path = []
			_rebuild()
			return true
		return false
	var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
	if not r["ok"]:
		_refresh_info(pid)
		return false
	var key: String = selected_path[selected_path.size() - 1]
	build.install(sel["parent"], key, pid)
	_rebuild()
	return true

func _on_remove() -> void:
	var sel := _slot_of_selection()
	if sel.is_empty() or sel["offer"].is_empty():
		return
	build.remove(sel["parent"], selected_path[selected_path.size() - 1])
	_rebuild()

const RARITY := ["common", "uncommon", "rare", "exotic"]      # handoff glossary, C/U/R/E tier

## A change with its sign and no trailing zeros: +3, -7.5 (GDScript has no %g).
func _signed(v: float) -> String:
	return ("+" if v >= 0.0 else "") + _plain(v)

func _plain(v: float) -> String:
	return String.num(v, 2).trim_suffix(".0")

func _refresh_info(preview_id: String = "") -> void:
	var sel := _slot_of_selection()
	var pid := preview_id
	if pid == "" and not sel.is_empty() and not sel["node"].is_empty():
		pid = sel["node"]["id"]
	if pid == "":
		info.text = "[i]Empty slot. Pick a part from the list.[/i]"
		return
	var rec := PartDB.get_part(pid)
	var t := "[b]%s[/b]\n[color=#9aa]%s  ·  %s[/color]\n" % [rec["name"], String(rec["category"]).replace("_", " "), RARITY[clampi(int(rec.get("rarity", 0)), 0, 3)]]
	t += "Weight %.2f kg   Price %d   Complexity %d\n" % [rec.get("mass_kg", 0.0), rec.get("price", 0), rec.get("complexity", 0)]
	if rec.get("desc", "") != "":
		t += "[i]%s[/i]\n" % rec["desc"]
	var cals := PartDB.accepted_calibers(rec)
	if rec.get("ammo", {}).get("accepts_families", []).size() > 0:
		t += "Ammo families: %s\n" % ", ".join(rec["ammo"]["accepts_families"])
	elif cals.size() > 0:
		t += "Calibers: %s\n" % ", ".join(cals.map(func(c): return PartDB.calibers.get(c, {}).get("name", c)))
	if rec.get("tags", []).size() > 0:
		t += "Gives: %s\n" % ", ".join(rec["tags"])
	if rec.get("requires", []).size() > 0:
		t += "Needs: %s\n" % ", ".join(rec["requires"].map(func(e): return e["tag"] if e is Dictionary else e))
	if rec.get("forbids", []).size() > 0:
		t += "Blocks: %s\n" % ", ".join(rec["forbids"].map(func(e): return e["tag"] if e is Dictionary else e))
	for mod in rec.get("modifiers", []):
		var v: float = mod["value"]
		var sym := ""
		match mod["op"]:
			"add": sym = _signed(v)
			"mul_pct": sym = _signed(v) + "%"
			"set": sym = "= " + _plain(v)
			_: sym = str(v)
		var cond := "  (when %s)" % JSON.stringify(mod["state"]) if mod.has("state") else ""
		t += "  %s %s%s\n" % [mod["stat"], sym, cond]
	if rec.get("physics", {}).has("flash_scale"):
		t += "  muzzle flash %s%%\n" % _signed((float(rec["physics"]["flash_scale"]) - 1.0) * 100.0)
	if rec.get("special", "") != "":
		t += "\n[i]%s[/i]\n" % rec["special"]
	if not sel.is_empty() and not sel["offer"].is_empty() and preview_id != "":
		var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
		if not r["ok"]:
			t += "\n[color=#e55]Cannot install:\n - %s[/color]\n" % "\n - ".join(r["reasons"])
		else:
			var d := Stats.delta(build, selected_path.slice(0, selected_path.size() - 1), selected_path[selected_path.size() - 1], pid)
			if not d.is_empty():
				t += "\n[b]Build change[/b]\n"
				for st in d:
					var good: bool = (d[st] > 0) == (PartDB.stats_def[st]["good"] == "up")
					t += "  [color=%s]%s %+.1f[/color]\n" % ["#6c6" if good else "#e66", PartDB.stats_def[st]["abbr"], d[st]]
		for w in r["warnings"]:
			t += "\n[color=#fc3]Warning: %s[/color]\n" % w
	var anchors := []
	for o in rec.get("offers", []):
		anchors.append(String(o["id"]))
	if anchors.size() > 0:
		t += "\nOffers slots: %s\n" % ", ".join(anchors)
	info.text = t

func _update_status() -> void:
	var tris := 0
	for key in _part_nodes:
		tris += int(_part_nodes[key].get_meta("tris", 0))
	var issues := Validator.audit(build)
	var cal := Validator.usable_calibers(build, null)
	var st: Dictionary = Stats.compute(build)["build"]
	var names := cal.map(func(c): return PartDB.calibers.get(c, {}).get("name", c))
	var ammo_txt := "NONE"
	if names.size() > 0:
		ammo_txt = ", ".join(names.slice(0, 3)) + (" +%d" % (names.size() - 3) if names.size() > 3 else "")
	var txt := "Parts %d  ·  %.2f kg  ·  Ammo: %s" % [build.all_nodes().size(), build.total_weight(), ammo_txt]
	if not st.is_empty() and st.has("damage"):
		txt += "\nDMG %d  ROF %d  SPR %.1f  RCV %.0f  RNG %d  REL %d  CAP %d  HND %.0f" % [st["damage"], st["fire_rate"], st["spread"], st["recoil_v"], st["range"], st["reliability"], st["magazine_size"], st["handling"]]
	var shown := issues.filter(func(i): return i["severity"] != "info")
	if shown.size() > 0:
		txt += "\n⚠ " + "  ·  ".join(shown.slice(0, 3).map(func(i): return i["text"]))
	status.text = txt

# --- camera / input -----------------------------------------------------------------------------

func _frame_build() -> void:
	var aabb := AABB()
	var first := true
	for key in _part_nodes:
		for mi in _meshes_of(_part_nodes[key]):
			if mi.visibility_range_begin > 0.0 or mi.mesh == null:
				continue
			var wb: AABB = mi.global_transform * mi.mesh.get_aabb()
			aabb = wb if first else aabb.merge(wb)
			first = false
	if not first:
		cam_target = aabb.get_center()
		if catalog_mode:
			dist = clampf(maxf(aabb.size.x * 1.15, maxf(aabb.size.y * 2.0, aabb.size.z * 1.5 + 0.2)), 0.3, 6.0)
			cam_target.y -= 0.1
		else:
			dist = clampf(aabb.size.length() * 1.15, 0.3, 4.0)
			var vs := _logical_size()
			var aspect := vs.x / maxf(vs.y, 1.0)
			if aspect < 1.4:     # portrait phone: the gun is wide, fit its length to the narrow side
				dist = clampf(maxf(dist, aabb.size.x * 0.58 / (tan(deg_to_rad(cam.fov * 0.5)) * aspect) + 0.05), 0.3, 4.0)

const ORBIT_DEG_PER_PX := 0.16         # per physical pixel, so a swipe feels the same on every screen
const TAP_SLOP := 12.0                 # logical px a finger may wander and still count as a tap
const TAP_MS := 700

func _over_ui(pos: Vector2) -> bool:
	for c in [_left_panel, _right_panel, _topbar]:
		if c != null and c.visible and c.get_global_rect().has_point(pos):
			return true
	return false

func _input(ev: InputEvent) -> void:
	# Real touches are handled here (the GUI also gets them as emulated mouse). A finger that lands on a panel
	# belongs to the GUI, a finger that lands on the model belongs to the camera.
	if ev is InputEventScreenTouch:
		var idx: int = ev.index
		if ev.pressed:
			if _over_ui(ev.position):
				_ui_fingers[idx] = true
				return
			_touches[idx] = ev.position
			_tap[idx] = {"pos": ev.position, "t": Time.get_ticks_msec(), "moved": false}
			_orbit_vel = Vector2.ZERO
			if _touches.size() > 1:
				for k in _tap:
					_tap[k]["moved"] = true
		else:
			if _ui_fingers.has(idx):
				_ui_fingers.erase(idx)
				return
			if _tap.has(idx):
				var t: Dictionary = _tap[idx]
				var held := Time.get_ticks_msec() - int(t["t"])
				if not t["moved"] and held < TAP_MS and _touches.size() == 1:
					_on_tap(ev.position)
			if Time.get_ticks_msec() - _last_drag_ms > 90:
				_orbit_vel = Vector2.ZERO      # finger rested before lifting: no fling
			_touches.erase(idx)
			_tap.erase(idx)
			if _touches.size() == 1:
				for k in _tap:
					_tap[k]["moved"] = true
	elif ev is InputEventScreenDrag:
		var idx2: int = ev.index
		if _ui_fingers.has(idx2) or not _touches.has(idx2):
			return
		var prev: Dictionary = {}
		for k in _touches:
			prev[k] = _touches[k]
		_touches[idx2] = ev.position
		if _tap.has(idx2) and (ev.position - Vector2(_tap[idx2]["pos"])).length() > TAP_SLOP:
			_tap[idx2]["moved"] = true
		var now := Time.get_ticks_msec()
		if _touches.size() == 1:
			if not _tap[idx2]["moved"]:
				return
			var rel: Vector2 = ev.relative * ui_scale * ORBIT_DEG_PER_PX
			yaw -= rel.x
			pitch = clampf(pitch + rel.y, -85.0, 85.0)
			var dt := maxf(0.008, float(now - _last_drag_ms) / 1000.0)
			_orbit_vel = _orbit_vel.lerp(Vector2(-rel.x, rel.y) / dt, 0.5)
			_orbit_vel = _orbit_vel.limit_length(400.0)
		elif _touches.size() >= 2:
			var ks := _touches.keys()
			var a0: Vector2 = prev[ks[0]]
			var a1: Vector2 = prev[ks[1]]
			var b0: Vector2 = _touches[ks[0]]
			var b1: Vector2 = _touches[ks[1]]
			var d0 := a0.distance_to(a1)
			var d1 := b0.distance_to(b1)
			if d0 > 8.0 and d1 > 8.0:
				dist = clampf(dist * d0 / d1, 0.08, 6.0)
			var mid_rel := ((b0 + b1) - (a0 + a1)) * 0.5
			var vh := _logical_size().y
			var per_px := 2.0 * dist * tan(deg_to_rad(cam.fov * 0.5)) / maxf(vh, 1.0)
			var right := cam.global_transform.basis.x
			var up := cam.global_transform.basis.y
			cam_target += (-right * mid_rel.x + up * mid_rel.y) * per_px
			_orbit_vel = Vector2.ZERO
		_last_drag_ms = now

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion or ev is InputEventMouseButton:
		if ev.device == InputEvent.DEVICE_ID_EMULATION:
			return          # touches are handled in _input
	if ev is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if (ev.position - _mouse_down_pos).length() > TAP_SLOP:
				_mouse_dragged = true
			yaw -= ev.relative.x * 0.35
			pitch = clampf(pitch + ev.relative.y * 0.35, -85.0, 85.0)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
			var right := cam.global_transform.basis.x
			var up := cam.global_transform.basis.y
			cam_target += (-right * ev.relative.x + up * ev.relative.y) * dist * 0.0014
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_mouse_down_pos = ev.position
				_mouse_dragged = false
			elif not _mouse_dragged:
				_on_tap(ev.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(0.08, dist * 0.9)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(6.0, dist * 1.1)
	elif ev is InputEventKey and ev.pressed and ev.keycode == KEY_F:
		_frame_build()

# --- tap to select ----------------------------------------------------------------------------

func _on_tap(pos: Vector2) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap_ms < 320 and pos.distance_to(_last_tap_pos) < 40.0:
		_last_tap_ms = 0
		_frame_build()       # double-tap frames the build
		return
	_last_tap_ms = now
	_last_tap_pos = pos
	var path = _pick(pos)
	if path == null:
		return
	selected_path = path
	_rebuild.call_deferred()
	if compact:
		_left_open = true
		_right_open = false
		_layout()

func _pick(pos: Vector2):
	# Empty slot markers first: they are tiny, so accept a generous finger radius around each one.
	var best_slot = null
	var best_d := 34.0
	for g in _anchor_gizmos_all():
		if not g.visible:
			continue
		var wp: Vector3 = g.global_transform.origin
		if cam.is_position_behind(wp):
			continue
		var d := cam.unproject_position(wp).distance_to(pos)
		if d < best_d:
			best_d = d
			best_slot = g.get_meta("path")
	if best_slot != null:
		return best_slot
	# Otherwise the nearest surface under the finger: AABB cull, then exact triangles.
	var from := cam.project_ray_origin(pos)
	var dir := cam.project_ray_normal(pos)
	var best_t := INF
	var best_path = null
	for key in _part_nodes:
		var inst: Node3D = _part_nodes[key]
		for mi in _meshes_of(inst):
			if mi.mesh == null or not mi.is_visible_in_tree() or mi.visibility_range_begin > 0.0:
				continue
			var inv: Transform3D = mi.global_transform.affine_inverse()
			var lf := inv * from
			var ld := (inv.basis * dir).normalized()
			if mi.mesh.get_aabb().intersects_ray(lf, ld) == null:
				continue
			var tris: Array = _tri_cache.get(mi.mesh, [])
			if tris.is_empty() and not _tri_cache.has(mi.mesh):
				var arr: Array = mi.mesh.surface_get_arrays(0)
				var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				tris = [vs, ix]
				_tri_cache[mi.mesh] = tris
			if tris.is_empty():
				continue
			var th := _ray_tris(lf, ld, tris[0], tris[1])
			if th < 0.0:
				continue
			var hit := {"position": lf + ld * th}
			var wh: Vector3 = mi.global_transform * Vector3(hit["position"])
			var t := from.distance_to(wh)
			if t < best_t:
				best_t = t
				best_path = inst.get_meta("path")
	return best_path

func _ray_tris(o: Vector3, d: Vector3, vs: PackedVector3Array, ix: PackedInt32Array) -> float:
	# Moller-Trumbore over every triangle; returns the nearest hit distance along d, or -1.
	var best := -1.0
	var n := ix.size() if ix.size() > 0 else vs.size()
	var i := 0
	while i + 2 < n:
		var a: Vector3 = vs[ix[i]] if ix.size() > 0 else vs[i]
		var b: Vector3 = vs[ix[i + 1]] if ix.size() > 0 else vs[i + 1]
		var c: Vector3 = vs[ix[i + 2]] if ix.size() > 0 else vs[i + 2]
		i += 3
		var e1 := b - a
		var e2 := c - a
		var p := d.cross(e2)
		var det := e1.dot(p)
		if absf(det) < 1e-12:
			continue
		var inv := 1.0 / det
		var tv := o - a
		var u := tv.dot(p) * inv
		if u < 0.0 or u > 1.0:
			continue
		var q := tv.cross(e1)
		var v := d.dot(q) * inv
		if v < 0.0 or u + v > 1.0:
			continue
		var t := e2.dot(q) * inv
		if t > 0.0 and (best < 0.0 or t < best):
			best = t
	return best

func _anchor_gizmos_all() -> Array:
	var out := []
	for inst in _part_nodes.values():
		for c in inst.get_children():
			if c is MeshInstance3D and c.has_meta("gizmo"):
				out.append(c)
	return out

func _process(delta: float) -> void:
	if turntable:
		yaw += delta * 14.0
	if _touches.is_empty() and _orbit_vel.length() > 2.0:
		yaw += _orbit_vel.x * delta
		pitch = clampf(pitch + _orbit_vel.y * delta, -85.0, 85.0)
		_orbit_vel *= exp(-delta * 4.5)
	var yr := deg_to_rad(yaw)
	var pr := deg_to_rad(pitch)
	cam.position = cam_target + Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr)) * dist
	cam.look_at(cam_target, Vector3.UP)
	if animate:
		anim_t = fmod(anim_t + delta * 0.6, 1.0)
	_apply_animation()
	_apply_lod_override()
	_frames += 1
	if _shot_path != "" and _frames > 12:
		RenderingServer.frame_post_draw.connect(_save_shot, CONNECT_ONE_SHOT)
		_shot_path = _shot_path
		set_process(false)

func _save_shot() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(_shot_path)
	get_tree().quit()

func _sample(keys: Array, t: float) -> float:
	if keys.is_empty():
		return t
	for i in range(keys.size() - 1):
		if t >= keys[i][0] and t <= keys[i + 1][0]:
			var span: float = keys[i + 1][0] - keys[i][0]
			var f: float = 0.0 if span <= 0.0 else (t - keys[i][0]) / span
			f = f * f * (3.0 - 2.0 * f)
			return lerpf(keys[i][1], keys[i + 1][1], f)
	return keys[keys.size() - 1][1]

func _apply_animation() -> void:
	for g in _animated:
		if not is_instance_valid(g):
			continue
		var a: Dictionary = g.get_meta("anim")
		var v := _sample(a.get("keys", []), anim_t)
		var rest: Vector3 = g.get_meta("rest")
		var axis: Vector3 = a.get("axis", Vector3.RIGHT)
		if a.get("type", "slide") == "slide":
			g.position = rest + axis * (v * float(a.get("amount", 0.0)))
		else:
			g.position = rest
			g.basis = Basis(axis.normalized(), deg_to_rad(v * float(a.get("amount", 0.0))))

func _apply_lod_override() -> void:
	for key in _part_nodes:
		for mi in _all_mesh_instances(_part_nodes[key]):
			if mi.has_meta("gizmo"):
				continue
			var lod := -1
			if String(mi.name).ends_with("lod0"): lod = 0
			elif String(mi.name).ends_with("lod1"): lod = 1
			elif String(mi.name).ends_with("lod2"): lod = 2
			if lod >= 0:
				mi.visible = (force_lod < 0 or lod == force_lod)

func _all_mesh_instances(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is MeshInstance3D:
			out.append(c)
		elif c is Node3D and not (c.has_meta("part_id")):
			out.append_array(_all_mesh_instances(c))
	return out
