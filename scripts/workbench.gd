extends Node3D
## Workbench: assemble a build from parts, swap parts per slot, inspect (orbit, x-ray, explode, animate).
## Command line (after `--`): --preset <id>  --shot <file.png>  --cam yaw,pitch,dist  --xray  --explode <0..1>
##                            --range <paper|plates|runner>  --ads  --anim <0..1>  --target x,y,z  --tab <parts|slots|builds|options|details>  --finish <id>  --select <anchor/path>  --wire

var build := Build.new()
var selected_path: Array = []          # anchors from root to the selected slot
var model_root: Node3D
var cam: Camera3D
var _env: Environment
var _bench_nodes: Array = []           # what belongs to the bench and not to the gun: hidden at the range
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
var _left_box: VBoxContainer
var _right_box: VBoxContainer
var _actions: HBoxContainer

# phone sheet
var _pages := {}                       # tab name -> page
var _tab := "Parts"
var _sheet: PanelContainer
var _sheet_body: VBoxContainer
var _tab_row: HBoxContainer
var _grabber: Control
var _sheet_size := 1                   # 0 put away, 1 half, 2 tall
var _drag_height := -1.0
var _drag_from := 0.0
var _drag_y := 0.0
var _sideways := false
var _infobar: PanelContainer
var _undo_btn: Button
var _remove_btn: Button
var _frame_btn: Button
var _range_btn: Button
var _free := Rect2(0, 0, 1600, 900)    # the part of the screen the gun has to itself

# UI
var slot_list: TouchList
var slot_strip: TouchList
var chip_row: TouchList
var setting_row: TouchList             # the positions of a part that switches
var _settings: Array = []
var _chamber := -1                      # which chamber of a mixed cylinder the ammo list is for; -1 for all
var part_grid: TouchList
var build_grid: TouchList
var info: RichTextLabel
var info_page: ScrollContainer
var _info_from := Vector2.ZERO          # where the finger came down on it
var _info_swiped := false
var note: RichTextLabel
var status: RichTextLabel
var finish_opt: OptionButton
var preset_opt: OptionButton
var _slots: Array = []                 # {path, id, label, required}, the strip's tiles
var _rows: Array = []                  # every part for the selected slot
var _shown: Array = []                 # the rows the filter lets through
var _chips: Array = []
var _filter := "all"
var _listed_path: Array = ["__none__"]
var _cand_ids: Array = []
var _preset_index := 0
var _undo_stack: Array = []
var keep_bench := false                 # write the gun on the bench down after every change, and start with it next time
var _bench_dirty := 0.0
var _delete_btn: Button
var _build_row: HBoxContainer
var _photos := {}                       # own build id -> texture

func _ready() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	_make_environment()
	model_root = Node3D.new()
	add_child(model_root)
	_anchor_gizmos = Node3D.new()
	add_child(_anchor_gizmos)
	_build_ui()
	var args := _parse_args()
	var preset_id: String = args.get("preset", "carbine")
	keep_bench = DisplayServer.get_name() != "headless" and not args.has("shot") and get_tree().current_scene == self      # not under a tool
	_apply_preset(preset_id)
	if keep_bench and not args.has("preset"):
		var left := Saves.load_bench()
		if not left.is_empty():
			build = left["build"]
			_set_preset(left["base"])
		if Saves.trouble != "":
			_say("[b]Welcome back[/b]\n[color=#fc3]%s[/color]" % Saves.trouble)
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
	if args.has("range"):
		open_range()
		range_scene.set_target(String(args["range"]).capitalize() if args["range"] != "1" else "Paper")
		if args.has("ads"):
			range_scene.ads_on = true
			range_scene.ads = 1.0
	if args.has("tab"):
		show_tab(String(args["tab"]).capitalize())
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
	# The player's own builds first, then the finished examples, then one entry per receiver, grouped by class. Picking a receiver seats its unit
	# bundle and fills the gun.
	presets = Saves.list().map(func(b): return {"id": "own:" + b["id"], "name": b["name"], "own": b["id"]})
	for p in JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/presets.json")):
		presets.append({"id": p["id"], "name": String(p["name"]), "tree": p["tree"]})
	var rows := []
	for rid in PartDB.by_category.get("receiver", []):
		var rec := PartDB.get_part(rid)
		rows.append({"id": rid, "name": rec["name"], "class": rec.get("class", "")})
	rows.sort_custom(func(a, b): return [a["class"], a["name"]] < [b["class"], b["name"]])
	presets.append_array(rows)

# --- environment -------------------------------------------------------------------

const BACKDROP := Color(0.225, 0.25, 0.29)

## The bench mat: dark, with a 5 cm grid, fading into the backdrop so that it has no edge.
const MAT_SHADER := """
shader_type spatial;
render_mode cull_back;
varying vec2 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
float lines(float step_m, float width) {
	vec2 q = at / step_m;
	vec2 w = fwidth(q);
	vec2 d = abs(fract(q - 0.5) - 0.5) - width;
	vec2 l = 1.0 - smoothstep(vec2(0.0), w * 1.5, d);
	return max(l.x, l.y) * clamp(1.0 - max(w.x, w.y) * 3.0, 0.0, 1.0);
}
void fragment() {
	float grid = lines(0.05, 0.008) * 0.35 + lines(0.25, 0.004) * 0.5;
	ALBEDO = mix(vec3(0.03, 0.035, 0.043), vec3(0.085, 0.105, 0.125), grid);
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	ALPHA = 1.0 - smoothstep(0.45, 1.7, length(at - vec2(0.05, 0.0)));
}
"""

func _make_environment() -> void:
	var env := Environment.new()
	_env = env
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
	env.background_color = BACKDROP
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 0.06
	env.ssao_intensity = 2.0
	env.glow_enabled = RenderingServer.get_current_rendering_method() != "gl_compatibility"      # there it is a haze over the whole picture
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
	floor_mi.position = Vector3(0.05, MAT_Y, 0)
	var fm := ShaderMaterial.new()
	fm.shader = Shader.new()
	fm.shader.code = MAT_SHADER
	fm.render_priority = -10                # under the see-through shells of the x-ray view
	floor_mi.material_override = fm
	floor_mi.layers = 2
	_bench_nodes = [floor_mi, fill]
	add_child(floor_mi)
	cam = Camera3D.new()
	cam.fov = 38
	cam.near = 0.01
	cam.far = 40.0
	add_child(cam)
	cam.current = true

# --- UI ----------------------------------------------------------------------------------
# The same pages are used everywhere: on a wide screen they sit in a left and a right panel; on a phone they become the
# tabs of a sheet on the lower half of the screen (right half when it is held sideways), so the gun stays in view.

const MAT_Y := -0.30
const TABS := ["Parts", "Slots", "Builds", "Options", "Details"]

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	_setup_scale()
	var theme := Theme.new()
	theme.default_font_size = 16
	theme.set_constant("v_separation", "Tree", 14)
	theme.set_constant("h_separation", "CheckBox", 10)
	theme.set_constant("separation", "VBoxContainer", 6)
	for st in [["normal", Color(0.19, 0.21, 0.24)], ["hover", Color(0.23, 0.25, 0.29)], ["pressed", Color(0.16, 0.44, 0.55)],
			["hover_pressed", Color(0.18, 0.48, 0.60)], ["disabled", Color(0.14, 0.15, 0.17)]]:
		var bs := StyleBoxFlat.new()
		bs.bg_color = st[1]
		bs.set_corner_radius_all(8)
		bs.content_margin_left = 10
		bs.content_margin_right = 10
		for cls in ["Button", "OptionButton"]:
			theme.set_stylebox(st[0], cls, bs)
		var cs: StyleBoxFlat = bs.duplicate()        # a ticked box shows its tick, so it keeps the plain colour
		cs.bg_color = Color(0.23, 0.25, 0.29) if st[0].begins_with("hover") else Color(0.19, 0.21, 0.24)
		theme.set_stylebox(st[0], "CheckBox", cs)
	_make_parts_page()
	_make_slots_page()
	_make_builds_page()
	_make_options_page()
	info = RichTextLabel.new()
	info.bbcode_enabled = true
	info.fit_content = true
	info.scroll_active = false
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.mouse_filter = Control.MOUSE_FILTER_PASS      # a finger on the text scrolls the page
	info.meta_clicked.connect(_on_info_link)
	info.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_info_from = ev.global_position
			_info_swiped = ev.global_position.distance_to(_info_from) > 10.0)
	info_page = ScrollContainer.new()
	info_page.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	info_page.custom_minimum_size = Vector2(0, 120)
	info_page.add_child(info)
	_pages["Details"] = info_page
	for t in TABS:
		_pages[t].size_flags_vertical = Control.SIZE_EXPAND_FILL

	# wide screens
	_left_panel = PanelContainer.new()
	_left_panel.theme = theme
	var side := StyleBoxFlat.new()
	side.bg_color = Color(0.105, 0.115, 0.135, 0.94)
	side.set_corner_radius_all(10)
	side.set_content_margin_all(8)
	_left_panel.add_theme_stylebox_override("panel", side)
	layer.add_child(_left_panel)
	_left_box = VBoxContainer.new()
	_left_panel.add_child(_left_box)
	var title := Label.new()
	title.text = "GUNSMITH  /  Workbench"
	title.add_theme_font_size_override("font_size", 18)
	_left_box.add_child(title)
	preset_opt = OptionButton.new()
	preset_opt.custom_minimum_size.y = 44
	preset_opt.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE     # long lists open under the pointer: do not pick on release
	preset_opt.fit_to_longest_item = false
	preset_opt.clip_text = true
	preset_opt.allow_reselect = true          # picking the build you are on starts it over
	preset_opt.item_selected.connect(open_preset)
	_left_box.add_child(preset_opt)
	_fill_presets()
	_right_panel = PanelContainer.new()
	_right_panel.theme = theme
	_right_panel.add_theme_stylebox_override("panel", side)
	layer.add_child(_right_panel)
	_right_box = VBoxContainer.new()
	_right_panel.add_child(_right_box)
	_actions = HBoxContainer.new()
	for a in [["Undo", undo], ["Remove part", _on_remove]]:
		_actions.add_child(_button(a[0], a[1]))
		_actions.get_child(-1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_box.add_child(_actions)

	# phones
	_sheet = PanelContainer.new()
	_sheet.theme = theme
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.105, 0.115, 0.135)
	sb.corner_radius_top_left = 16
	sb.corner_radius_top_right = 16
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_bottom = 6
	_sheet.add_theme_stylebox_override("panel", sb)
	layer.add_child(_sheet)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	_sheet.add_child(sv)
	_grabber = Control.new()
	_grabber.custom_minimum_size.y = 24
	_grabber.draw.connect(func(): _grabber.draw_line(Vector2(_grabber.size.x * 0.5 - 22, 12), Vector2(_grabber.size.x * 0.5 + 22, 12), Color(1, 1, 1, 0.45), 4.0, true))
	_grabber.gui_input.connect(_on_grabber)
	sv.add_child(_grabber)
	_tab_row = HBoxContainer.new()
	_tab_row.add_theme_constant_override("separation", 4)
	sv.add_child(_tab_row)
	for t in TABS:
		var b := _button(t, show_tab.bind(t))
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		for st in ["normal", "hover", "pressed", "hover_pressed"]:
			var ts: StyleBoxFlat = theme.get_stylebox(st, "Button").duplicate()
			ts.content_margin_left = 2           # five tabs have to fit a narrow phone
			ts.content_margin_right = 2
			b.add_theme_stylebox_override(st, ts)
		b.custom_minimum_size.y = 42
		b.add_theme_font_size_override("font_size", 14)
		_tab_row.add_child(b)
	_sheet_body = VBoxContainer.new()
	_sheet_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.add_child(_sheet_body)
	# what the last tap did, with its undo, just above the sheet
	_infobar = PanelContainer.new()
	_infobar.theme = theme
	var ib := StyleBoxFlat.new()
	ib.bg_color = Color(0.06, 0.07, 0.09, 0.86)
	ib.set_corner_radius_all(10)
	ib.set_content_margin_all(6)
	ib.content_margin_left = 10
	_infobar.add_theme_stylebox_override("panel", ib)
	layer.add_child(_infobar)
	var ih := HBoxContainer.new()
	_infobar.add_child(ih)
	note = RichTextLabel.new()
	note.bbcode_enabled = true
	note.scroll_active = false
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ih.add_child(note)
	_undo_btn = _button("Undo", undo)
	_remove_btn = _button("Remove", _on_remove)
	for b in [_undo_btn, _remove_btn]:
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.add_theme_font_size_override("font_size", 14)
		ih.add_child(b)
	_frame_btn = _button("Center", _frame_build)
	_range_btn = _button("Range", open_range)
	for b in [_frame_btn, _range_btn]:
		b.theme = theme
		layer.add_child(b)

	status = RichTextLabel.new()
	status.theme = theme
	status.bbcode_enabled = true
	status.scroll_active = false
	status.fit_content = true
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(status)
	get_viewport().size_changed.connect(_layout)
	_say("Drag to turn the gun. Tap a part of it to change that part.")

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b

func _make_parts_page() -> void:
	var v := VBoxContainer.new()
	_pages["Parts"] = v
	slot_strip = TouchList.new()
	slot_strip.sideways = true
	slot_strip.custom_minimum_size.y = 64
	slot_strip.painter = func(c, i):
		var s: Dictionary = _slots[i]
		if s.has("round"):
			PartCards.round_tile(c, s["round"], s["load"], s["label"], s["path"] == selected_path, s["bad"])
			return
		PartCards.slot(c, s["id"], s["label"], s["required"], s["path"] == selected_path)
	slot_strip.tapped.connect(func(i): select_slot(_slots[i]["path"]))
	v.add_child(slot_strip)
	chip_row = TouchList.new()
	chip_row.sideways = true
	chip_row.custom_minimum_size.y = 40
	chip_row.painter = func(c, i): PartCards.chip(c, _chips[i]["text"], _chips[i]["key"] == _filter, false, _chips[i].get("stripe", Color.TRANSPARENT))
	chip_row.tapped.connect(func(i): set_filter(_chips[i]["key"]))
	v.add_child(chip_row)
	setting_row = TouchList.new()
	setting_row.sideways = true
	setting_row.custom_minimum_size.y = 40
	setting_row.painter = func(c, i): PartCards.chip(c, _settings[i]["label"], _settings[i]["current"], true)
	setting_row.tapped.connect(func(i): choose_setting(_settings[i]["id"]))
	setting_row.visible = false
	v.add_child(setting_row)
	part_grid = TouchList.new()
	part_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	part_grid.painter = func(c, i):
		var r: Dictionary = _shown[i]
		if r.has("round"):
			PartCards.round(c, r["round"], r["load"], r["name"], r["number"], r["state"], r["current"])
			return
		PartCards.part(c, r["id"], r["name"], r["number"], r["state"], r["current"])
	part_grid.tapped.connect(_on_card)
	v.add_child(part_grid)

func _make_slots_page() -> void:
	slot_list = TouchList.new()
	slot_list.min_cell_width = 100000.0        # one column
	slot_list.cell_height = 44.0
	slot_list.painter = func(c, i):
		var s: Dictionary = _slots[i]
		if s.has("round"):
			PartCards.round_row(c, s["round"], s["load"], s["label"], s["path"] == selected_path, s["path"].size(), s["bad"])
			return
		PartCards.slot_row(c, s["id"], s["label"], s["required"], s["path"] == selected_path, s["path"].size())
	slot_list.tapped.connect(func(i): select_slot(_slots[i]["path"]))
	_pages["Slots"] = slot_list

func _make_builds_page() -> void:
	var v := VBoxContainer.new()
	_pages["Builds"] = v
	_delete_btn = _button("Delete", _on_delete_build)
	_rename_btn = _button("Rename", _on_rename)
	_build_row = _row([_button("Save", save_build), _button("Save new", save_build.bind(true)), _rename_btn, _delete_btn])
	build_grid = TouchList.new()
	build_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	build_grid.painter = func(c, i):
		var p: Dictionary = presets[i]
		if p.has("own"):
			if not _photos.has(p["own"]):
				_photos[p["own"]] = Saves.photo_of(p["own"])
			PartCards.build(c, _photos[p["own"]], p["name"], "Mine", i == _preset_index)
			return
		var rid: String = p["tree"]["id"] if p.has("tree") else p["id"]
		if PartPicture.render_id("preset:" + p["id"]) != "":
			rid = "preset:" + p["id"]
		PartCards.part(c, rid, p["name"], "Example" if p.has("tree") else PartCards.family_label(PartDB.get_part(p["id"])), PartCards.OK, i == _preset_index)
	build_grid.tapped.connect(open_preset)
	v.add_child(build_grid)

func _row(buttons: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	for b in buttons:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 14)
		row.add_child(b)
	return row

## The list of builds changed: show it, still on the build that is open.
func _fill_presets(open_id := "") -> void:
	var id: String = open_id if open_id != "" else _open_build().get("id", "")
	_load_presets()
	preset_opt.clear()
	for p in presets:
		preset_opt.add_item(p["name"])
	_set_preset(id)

## The entry the gun on the bench came from, or {} when it came from none (a code, a deleted build).
func _open_build() -> Dictionary:
	return presets[_preset_index] if _preset_index >= 0 and _preset_index < presets.size() else {}

func _set_preset(id: String) -> void:
	_bench_dirty = 0.6
	_preset_index = -1
	for i in presets.size():
		if presets[i]["id"] == id:
			_preset_index = i
	preset_opt.select(_preset_index)
	if _preset_index < 0:
		preset_opt.text = "Unsaved build"
	build_grid.set_items(presets.size())
	_delete_btn.text = "Delete"
	_delete_btn.disabled = not _open_build().has("own")
	_rename_btn.disabled = _delete_btn.disabled

## Save the gun on the bench: over the open build when it is the player's own and still on the same receiver, else as a new one.
func save_build(as_new := false) -> void:
	var open := _open_build()
	var over := ""
	if open.has("own") and not as_new:
		var old := Saves.load_build(open["own"])
		if old != null and old.root["id"] == build.root["id"]:
			over = open["own"]
	var name: String = open["name"] if over != "" else Saves.fresh_name(PartDB.get_part(build.root["id"])["name"])
	var id := Saves.save(build, name, over)
	if id == "":
		_say("[b]Not saved[/b]\nThis device does not let the game keep files.")
		return
	# the steps that led here belong to this build now: Undo and Save again must not make a second one
	for i in range(_undo_stack.size() - 1, -1, -1):
		if _undo_stack[i]["preset"] != open.get("id", ""):
			break
		_undo_stack[i]["preset"] = "own:" + id
	_fill_presets("own:" + id)
	build_grid.reveal(_preset_index)
	_say("[b]Saved as %s[/b]\n%s" % [name, "This browser may forget it when the page closes. Copy code, under Options, keeps it for good." if not OS.is_userfs_persistent() else "Your build is up to date." if over != "" else "Your builds come first in the list."])
	_take_photo(id)

## A picture of the whole gun for the card, taken by a camera of its own that does not see the slot markers.
func _take_photo(id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(528, 320)
	vp.world_3d = get_viewport().find_world_3d()
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var c := Camera3D.new()
	c.fov = 30
	c.near = 0.01
	c.cull_mask = 1
	vp.add_child(c)
	var whole := _build_box()
	var view := Basis.from_euler(Vector3(deg_to_rad(-12.0), deg_to_rad(-22.0), 0))
	var t := tan(deg_to_rad(15.0)) * 0.95
	c.transform = Transform3D(view, whole.get_center() + view.z * _far_enough(whole, view, t * 528.0 / 320.0, t, Vector2.ZERO))
	c.environment = _env.duplicate()
	c.environment.background_color = PartPicture.BG_MODEL        # like the other cards
	c.current = true
	for i in 2:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	img.resize(264, 160, Image.INTERPOLATE_LANCZOS)
	Saves.save_photo(id, img)
	_photos.erase(id)
	build_grid.redraw_all()

func _on_delete_build() -> void:
	var open := _open_build()
	if not open.has("own"):
		return
	if _delete_btn.text == "Delete":
		_say("[b]Delete %s?[/b]\nTap Sure to delete the saved build. The gun stays on the bench." % open["name"])
		_delete_btn.text = "Sure?"           # a second tap deletes; whatever else happens puts the button back
		return
	Saves.erase(open["own"])
	_photos.erase(open["own"])
	_fill_presets("none")
	_say("[b]%s deleted[/b]\nIt is still on the bench. Save keeps it." % open["name"])

var _rename_btn: Button

func _on_rename() -> void:
	var open := _open_build()
	if open.has("own") and not WebBox.open("A name for this build", "", "Rename", func(t: String): rename_build(open["own"], t), open["name"]):
		var box := ConfirmationDialog.new()
		box.title = "A name for this build"
		box.ok_button_text = "Rename"
		var line := LineEdit.new()
		line.text = open["name"]
		line.max_length = Saves.NAME_MAX
		line.custom_minimum_size = Vector2(260, 44)
		line.select_all_on_focus = true
		box.add_child(line)
		box.register_text_enter(line)
		box.confirmed.connect(func(): rename_build(open["own"], line.text))
		box.visibility_changed.connect(func(): if not box.visible: box.queue_free())
		add_child(box)
		box.popup_centered()
		line.grab_focus()

func rename_build(id: String, name: String) -> void:
	var said := Saves.rename(id, name)
	if said == "":
		return
	_fill_presets()
	_say("[b]Now called %s[/b]" % said)

func _on_copy_code() -> void:
	var code := Saves.to_code(build)
	if WebBox.open("This gun as a line of text. Paste it anywhere; Use code turns it back into the gun.", code, "Copy", func(_t): pass):
		return
	DisplayServer.clipboard_set(code)
	_say("[b]Code copied[/b]\nPaste it anywhere. Use code turns it back into this gun.")

func _on_use_code() -> void:
	if WebBox.open("Paste a build code. It starts with GS1.", "", "Use it", func(t: String): if t.strip_edges() != "": use_code(t)):
		return
	use_code(DisplayServer.clipboard_get())

func use_code(text: String) -> bool:
	var b := Saves.from_code(text)
	if b == null:
		_say("[b]No build code found[/b]\nA code starts with GS1. Copy the whole of it.")
		return false
	_remember()
	build = b
	_set_preset("none")
	selected_path = []
	_rebuild()
	_frame_build()
	_say("[b]%s[/b]\nBuilt from the code. %s" % [PartDB.get_part(build.root["id"])["name"], Saves.trouble])
	return true

func _make_options_page() -> void:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pages["Options"] = sc
	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(rv)
	var fl := Label.new()
	fl.text = "Paint"
	rv.add_child(fl)
	_paint_row = _row([_button("The whole gun", _paint_what.bind(false)), _button("This part only", _paint_what.bind(true))])
	for b in _paint_row.get_children():
		b.toggle_mode = true
		b.clip_text = true
	rv.add_child(_paint_row)
	finish_opt = OptionButton.new()
	finish_opt.custom_minimum_size.y = 44
	finish_opt.get_popup().add_theme_constant_override("v_separation", 18)      # rows a finger can hit
	finish_opt.allow_reselect = true           # the gun may hold parts of another color
	finish_opt.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	var fids := Mats.finishes.keys()
	for fid in fids:
		finish_opt.add_icon_item(_swatch(Mats.finishes[fid]["zones"]), Mats.finishes[fid]["name"])
		finish_opt.set_item_metadata(finish_opt.item_count - 1, fid)
	finish_opt.item_selected.connect(_on_finish)
	rv.add_child(finish_opt)
	_add_check(rv, "Animate firing cycle", false, func(v): animate = v)
	_add_check(rv, "X-ray shell (see internals)", false, func(v): xray = v; _apply_xray())
	_add_check(rv, "Lasers and lights on", true, func(v): lights_on = v)
	_add_check(rv, "Turntable", false, func(v): turntable = v)
	_add_check(rv, "Show slot markers", true, func(v): show_anchors = v; _apply_xray())
	if not OS.has_feature("web"):          # the browser's renderer has no wireframe view
		_add_check(rv, "Wireframe", false, func(v): get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if v else Viewport.DEBUG_DRAW_DISABLED)
	var el := Label.new()
	el.text = "Explode"
	rv.add_child(el)
	var es := HSlider.new()
	es.min_value = 0.0
	es.max_value = 1.0
	es.step = 0.01
	es.custom_minimum_size.y = 40
	_explode_slider = es
	var track := PartCards._box(Color(0.30, 0.34, 0.40), Color.TRANSPARENT, 0, 3)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	es.add_theme_stylebox_override("slider", track)
	es.value_changed.connect(_on_explode)
	rv.add_child(es)
	var ll := Label.new()
	ll.text = "Model detail"
	rv.add_child(ll)
	var lo := OptionButton.new()
	lo.custom_minimum_size.y = 44
	lo.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	for t in ["By distance", "Full", "Low"]:
		lo.add_item(t)
	lo.item_selected.connect(func(i): force_lod = i - 1; _apply_lod_override())
	rv.add_child(lo)
	_center_btn = _button("Center the gun", _frame_build)
	rv.add_child(_center_btn)
	var cl := Label.new()
	cl.text = "This gun as a line of text"
	rv.add_child(cl)
	rv.add_child(_row([_button("Copy code", _on_copy_code), _button("Use code", _on_use_code)]))
	for c in rv.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_PASS      # so a drag that starts on a control still scrolls the page

## Pulled apart the gun is longer and lower: it stays in the picture, and above the mat.
func _on_explode(v: float) -> void:
	var whole := dist > _fit_dist(_build_box()) * 0.95
	explode = v
	_rebuild(false)
	if whole:
		_frame_build()

func _setup_scale() -> void:
	# On a phone the canvas is in device pixels; scale the UI so text and buttons are CSS-pixel sized.
	var sc := 1.0
	if OS.has_feature("web") or DisplayServer.is_touchscreen_available():
		sc = clampf(DisplayServer.screen_get_scale(), 1.0, 4.0)
	ui_scale = sc
	get_window().content_scale_factor = sc

var force_size := Vector2.ZERO          # tests set this: a headless window reports 64x64

func _logical_size() -> Vector2:
	if force_size != Vector2.ZERO:
		return force_size
	# Window size in UI units; reading the window directly avoids a stale value right after the scale changes.
	return Vector2(get_window().size) / maxf(ui_scale, 0.01)

## Put the pages where this screen shape wants them.
func _place_pages() -> void:
	for t in TABS:
		var p: Control = _pages[t]
		if p.get_parent() != null:
			p.get_parent().remove_child(p)
	if _build_row.get_parent() != null:
		_build_row.get_parent().remove_child(_build_row)
	if compact:
		for t in TABS:
			_sheet_body.add_child(_pages[t])
		_pages["Builds"].add_child(_build_row)
		_pages["Builds"].move_child(_build_row, 0)
	else:
		_left_box.add_child(_build_row)           # the builds themselves are in the list above it
		_left_box.add_child(_pages["Slots"])
		_left_box.add_child(_pages["Parts"])
		_left_box.move_child(_actions, -1)
		_right_box.add_child(_pages["Options"])
		_right_box.add_child(_pages["Details"])
	slot_list.size_flags_stretch_ratio = 1.0 if compact else 0.55
	slot_list.cell_height = 44.0 if compact else 34.0
	slot_strip.visible = compact          # the wide screen has room for the whole slot list
	_show_pages()

func _show_pages() -> void:
	for t in TABS:
		_pages[t].visible = not compact or t == _tab
	for b in _tab_row.get_children():
		b.set_pressed_no_signal(b.text == _tab)

func show_tab(t: String) -> void:
	if _delete_btn.text != "Delete":
		_delete_btn.text = "Delete"
		_say("Not deleted.")
	_tab = t
	if _sheet_size == 0:
		_sheet_size = 1
	_show_pages()
	_layout()
	if t == "Builds":
		build_grid.reveal.call_deferred(_preset_index)

func _layout() -> void:
	if _left_panel == null:
		return
	var vs := _logical_size()
	var was := compact
	var was_sideways := _sideways
	compact = vs.x < 900.0 or vs.y < 560.0      # a phone held sideways can be over 900 wide
	_sideways = compact and vs.x > vs.y
	if was != compact or _pages["Parts"].get_parent() == null:
		_place_pages()
	if was != compact or was_sideways != _sideways:
		_frame_build.call_deferred()         # the gun's part of the screen has a new shape
	_left_panel.visible = not compact
	_right_panel.visible = not compact
	for c in [_sheet, _frame_btn, _undo_btn, _remove_btn]:
		c.visible = compact
	_center_btn.text = "Center the gun" if compact else "Center the gun (F)"
	_sync_buttons()
	for k in ["normal_font_size", "bold_font_size"]:
		status.add_theme_font_size_override(k, 11 if compact else 14)
		note.add_theme_font_size_override(k, (12 if compact else 14) + int(k == "bold_font_size") * 2)
	if not compact:
		var pw := 340.0
		_left_panel.position = Vector2(8, 8)
		_left_panel.size = Vector2(pw, vs.y - 16.0)
		_right_panel.size = Vector2(pw, vs.y - 16.0)
		_right_panel.position = Vector2(vs.x - pw - 8.0, 8)
		var mid := maxf(100.0, vs.x - pw * 2.0 - 48.0)
		status.position = Vector2(pw + 24.0, 10)
		status.size = Vector2(mid - 120.0, 0)
		var note_h := 104.0
		_infobar.position = Vector2(pw + 24.0, vs.y - note_h - 10.0)
		_infobar.size = Vector2(mid, note_h)
		_range_btn.size = Vector2(110, 44)
		_range_btn.position = Vector2(vs.x - pw - 134.0, 12)
		_free = Rect2(pw + 16.0, 60.0, mid + 16.0, vs.y - 60.0 - note_h)
		return
	var bar_h := 72.0
	_grabber.visible = not _sideways
	_sheet_body.visible = _sideways or _drag_height >= 0.0 or _sheet_size > 0      # before the size: hidden pages take no room
	if _sideways:
		var x := roundf(maxf(vs.x * 0.5, vs.x - 520.0))
		_sheet.position = Vector2(x, 0)
		_sheet.size = Vector2(vs.x - x, vs.y)
		_free = Rect2(0, 0, x, vs.y - bar_h)
	else:
		var top := vs.y - _sheet_height(vs.y)
		_sheet.position = Vector2(0, top)
		_sheet.size = Vector2(vs.x, vs.y - top)
		_free = Rect2(0, 0, vs.x, top - bar_h)
	_note_h = minf(_note_h, maxf(64.0, _free.size.y * 0.5))
	_infobar.size = Vector2(_free.size.x - 16.0, _note_h)
	_infobar.position = Vector2(8, _free.end.y + bar_h - 6.0 - _note_h)          # a long note grows upward
	_frame_btn.size = Vector2(72, 44)
	_frame_btn.position = Vector2(_free.size.x - 80.0, 8)
	_range_btn.size = Vector2(72, 44)
	_range_btn.position = Vector2(_free.size.x - 80.0, 58)
	status.position = Vector2(10, 8)
	status.size = Vector2(_free.size.x - 100.0, 0)
	if _free.size.x < 480.0 and not _sideways:       # side by side: under each other they would lie on the gun
		_range_btn.position = Vector2(_free.size.x - 156.0, 8)
		status.size.x = _free.size.x - 172.0

const SHEET_BAR := 82.0                 # grabber and tabs, all that is left when the sheet is put away

func _sync_buttons() -> void:
	var node := _node_at(selected_path)
	for b in [_undo_btn, _actions.get_child(0)]:
		b.disabled = _undo_stack.is_empty()
	for b in [_remove_btn, _actions.get_child(1)]:
		b.disabled = selected_path.is_empty() or node.is_empty()      # nothing there, or the receiver itself

func _sheet_height(h: float) -> float:
	if _drag_height >= 0.0:
		return clampf(_drag_height, SHEET_BAR, h * 0.86)
	return [SHEET_BAR, maxf(h * 0.52, minf(340.0, h * 0.7)), h * 0.8][_sheet_size]

## Drag the handle to make the sheet taller, half or put away; a tap switches between half and put away.
func _on_grabber(ev: InputEvent) -> void:
	var h := _logical_size().y
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			_drag_from = _sheet_height(h)
			_drag_height = _drag_from
			_drag_y = ev.global_position.y
		elif _drag_height >= 0.0:
			var moved := absf(_drag_height - _drag_from) > 8.0
			var end := _drag_height
			_drag_height = -1.0
			if not moved:
				_sheet_size = 0 if _sheet_size > 0 else 1
			else:
				var best := INF
				var pick := 1
				for i in 3:
					_sheet_size = i
					var d := absf(_sheet_height(h) - end)
					if d < best:
						best = d
						pick = i
				_sheet_size = pick
			_layout()
			_frame_build()
	elif ev is InputEventMouseMotion and _drag_height >= 0.0:
		_drag_height = _drag_from + (_drag_y - ev.global_position.y)
		_layout()

## The range puts the gun together and switches the x-ray off; the switches have to say so.
func _sync_view_options() -> void:
	for t in _checks:
		_checks[t].set_pressed_no_signal({"X-ray shell (see internals)": xray, "Animate firing cycle": animate}.get(t, _checks[t].button_pressed))
	_explode_slider.set_value_no_signal(explode)

var _checks := {}
var _center_btn: Button
var _explode_slider: HSlider

func _add_check(parent: Control, text: String, val: bool, cb: Callable) -> void:
	var c := CheckBox.new()
	c.custom_minimum_size.y = 40
	c.text = text
	c.button_pressed = val
	c.toggled.connect(cb)
	_checks[text] = c
	parent.add_child(c)

# --- undo ---------------------------------------------------------------------------------

func _remember(at := selected_path) -> void:
	build.trim_shelf()
	_undo_stack.append({"stash": build.stash.map(func(e): return {"tree": build.to_dict(e["node"]), "reason": e["reason"], "path": e.get("path", [])}), "tree": build.to_dict(), "finish": build.default_finish, "path": at, "preset": _open_build().get("id", "")})
	if _undo_stack.size() > 40:
		_undo_stack.pop_front()

func undo() -> void:
	if _undo_stack.is_empty():
		return
	var u: Dictionary = _undo_stack.pop_back()
	var before := build
	build = Build.new()
	build.root = build.from_dict(u["tree"])
	if before.root["id"] == build.root["id"]:          # taking back a part does not put fired rounds back
		for n in before.all_nodes():
			var same := build.node_at(before.path_of(n["uid"])) if n.has("state") else {}
			if not same.is_empty():
				same["state"] = n["state"]
	for f in build.fire_units() if before.root["id"] == build.root["id"] else []:       # the lane that feeds goes back, and its rounds with it
		var was: Dictionary = before.node_at(f["path"])
		var h := AmmoLanes.holder(build, f["node"])
		if not h.is_empty() and not was.is_empty() and Build.setting_of(AmmoLanes.holder(before, was)) != Build.setting_of(h) and f["node"].get("state", {}).has("mag"):
			AmmoLanes.cross(f["node"]["state"], _in_a_lane(f["node"]))
	build.stash = u["stash"].map(func(e): return {"node": build.from_dict(e["tree"]), "reason": e["reason"], "path": e["path"]})
	build.default_finish = u["finish"]
	selected_path = u["path"]
	_set_preset(u["preset"])
	_rebuild()
	_say("[b]Undone[/b]")

func open_preset(i: int) -> void:
	_remember()
	if not _apply_preset(presets[i]["id"]):
		_undo_stack.pop_back()
		_set_preset(presets[i]["id"])         # so that Delete can clear it away
		_say("[b]%s[/b]\nThis saved build cannot be read. Delete takes it off the list." % presets[i]["name"])
		return
	_rebuild()
	_frame_build()
	_say("[b]%s[/b]\n%s" % [presets[i]["name"], Saves.trouble if presets[i].has("own") and Saves.trouble != "" else "Drag to turn it. Tap a part to change it."])

func _say(text: String) -> void:
	_delete_btn.text = "Delete"
	note.text = text
	_note_h = 64.0
	_layout()
	if compact:
		_fit_note.call_deferred()

var _note_h := 64.0

func _fit_note() -> void:
	var want := clampf(note.get_content_height() + 14.0, 64.0, maxf(64.0, minf(124.0, _free.size.y * 0.5)))
	if compact and not is_equal_approx(want, _note_h):
		_note_h = want
		_layout()

# --- presets / data ---------------------------------------------------------------------

func _apply_preset(preset_id: String) -> bool:
	for i in presets.size():
		if presets[i]["id"] == preset_id:
			var fin := build.default_finish
			if presets[i].has("own"):
				var own := Saves.load_build(presets[i]["own"])
				if own == null:
					return false
				build = own
				fin = own.default_finish
			elif presets[i].has("tree"):
				build = Build.new()
				build.root = build.from_dict(presets[i]["tree"])
			else:
				build = Build.for_receiver(preset_id)
				Autofill.fill(build)
			build.default_finish = fin
			selected_path = []
			_set_preset(preset_id)
			return true
	return false

var _paint_row: HBoxContainer
var _paint_one := false                # the finish menu paints only the part that is selected

static func _swatch(zones: Dictionary) -> ImageTexture:
	var img := Image.create(30, 20, false, Image.FORMAT_RGBA8)
	for k in 3:
		img.fill_rect(Rect2i(k * 10, 0, 10, 20), Color(zones[["metal", "alu", "polymer"][k]]["albedo"]))
	return ImageTexture.create_from_image(img)

func _paint_what(one: bool) -> void:
	_paint_one = one
	_sync_finish()
	if one:
		var n := _node_at(selected_path)
		_say("[b]%s[/b]\n%s" % ["Paint one part" if n.is_empty() else PartDB.get_part(n["id"])["name"], "Tap a part of the gun first, then pick a finish." if n.is_empty() else "Pick a finish for this part. Tap another part to paint that one."])

func _on_finish(i: int) -> void:
	if _paint_one:
		var n := _node_at(selected_path)
		if n.is_empty():
			_say("[b]No part selected[/b]\nTap a part of the gun, then pick its finish.")
			_sync_finish()
			return
		_remember()
		n = _node_at(selected_path)
		n["finish"] = finish_opt.get_item_metadata(i)
		_rebuild()
		var what: String = PartDB.get_part(n["id"])["name"]
		_say("[b]%s[/b]\n%s" % [finish_opt.get_item_text(i), ("The finish of the %s." if _takes_paint(n["id"]) else "The %s keeps its own color.") % what])
		return
	_remember()
	_set_all_finish(finish_opt.get_item_metadata(i))
	_rebuild()
	_say("[b]%s[/b]\nThe finish of the whole gun." % finish_opt.get_item_text(i))

## Some parts are bare steel, brass or bone all over.
func _takes_paint(part_id: String) -> bool:
	var a := _template(part_id, "royal_gold").find_children("*", "MeshInstance3D", true, false)
	var b := _template(part_id, "black_oxide").find_children("*", "MeshInstance3D", true, false)
	for i in mini(a.size(), b.size()):
		if a[i].material_override != b[i].material_override:
			return true
		for s in a[i].mesh.get_surface_count() if a[i].mesh != null else 0:
			if a[i].get_active_material(s) != b[i].get_active_material(s):
				return true
	return false

func _sync_finish() -> void:
	for k in 2:
		_paint_row.get_child(k).set_pressed_no_signal(_paint_one == (k == 1))
	var n := _node_at(selected_path) if _paint_one else {}
	var fin: String = n["finish"] if n.get("finish", "") != "" else build.default_finish
	for i in finish_opt.item_count:
		if finish_opt.get_item_metadata(i) == fin:
			finish_opt.select(i)

func _set_all_finish(fid: String) -> void:
	build.default_finish = fid
	for n in build.all_nodes():
		n["finish"] = fid
	for e in build.stash:
		build.walk(func(n, _p): n["finish"] = fid, e["node"])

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
		var have := ""                         # the same part in another color saves drawing it again
		for fid in Mats.finishes:
			if _template_cache.has(part_id + "|" + fid):
				have = part_id + "|" + fid
				break
		_template_cache[key] = _repaint(_template_cache[have], finish) if have != "" else null
		if _template_cache[key] == null:
			_template_cache[key] = PartDB.make_node(part_id, finish)
	return _template_cache[key]

func _repaint(src: Node3D, finish: String) -> Node3D:
	var n := _clone(src)
	for mi in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
		if not mi.has_meta("zone"):
			n.free()
			return null
		mi.material_override = Mats.get_material(mi.get_meta("zone"), finish)
	return n

## Models and meshes looked at once are kept for the next time, up to a point: browsing all day must not fill a phone's memory.
func _trim_caches() -> void:
	if _template_cache.size() > 160:
		var used := {}
		for n in build.all_nodes():
			used[n["id"] + "|" + (n["finish"] if n["finish"] != "" else build.default_finish)] = true
		for k in _template_cache.keys():
			if not used.has(k):
				_template_cache[k].free()
				_template_cache.erase(k)
	if _tri_cache.size() > 300:
		_tri_cache.clear()
	if _xray_mats.size() > 200:
		_xray_mats.clear()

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
	n.visible = src.visible
	for m in src.get_meta_list():
		n.set_meta(m, src.get_meta(m))
	for c in src.get_children():
		n.add_child(_clone(c))
	return n

func _rebuild(full: bool = true) -> void:
	if range_scene != null:                 # a rebuild asked for just before leaving for the range: it has the model now
		return
	for c in model_root.get_children():
		c.queue_free()
	for c in _anchor_gizmos.get_children():
		c.queue_free()
	_part_nodes.clear()
	_animated.clear()
	if catalog_mode:
		_build_catalog()
		if force_lod >= 0:
			_apply_lod_override()
		_update_status()
		return
	_light_up(false)
	_place(build.root, model_root, [], Transform3D.IDENTITY)
	if force_lod >= 0:
		_apply_lod_override()
	PartDB.hitch_to_slide(_part_nodes[""], _part_nodes.keys().filter(func(k): return String(k).get_slice("|", String(k).get_slice_count("|") - 1).get_slice("#", 0) in PartDB.ON_SLIDE).map(func(k): return _part_nodes[k]))
	_apply_xray()
	_light_up(true)
	_lower_mat()
	build.hold()                             # the lists and the numbers only read the gun
	_refresh_candidates()
	_refresh_info()
	_update_status()
	build.let_go()
	_sync_finish()
	_sync_buttons()
	_trim_caches()
	_bench_dirty = 0.6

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
		var axf := PartDB.slot_transform(tpl, s, parent_tpl, inst.transform, path[-1] if not path.is_empty() else "")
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
			PartDB.cover_own_part(parent if s["id"] == "pin" else inst, s["id"])
			if s["id"] == "feed" and parent_tpl != null:
				PartDB.share_feed(_part_nodes["|".join(child_path)], parent, parent_tpl, path[-1])
		else:
			_add_gizmo(inst, slot_xf, child_path, s["offer"])
	_apply_selection_highlight(inst, path)

# Optional slots inside the gun: their markers would cover the receiver, and a tap picks markers first, so they only show
# when the inside does (x-ray or explode). They are always in the slot list.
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
	mi.layers = 2                            # the photo camera leaves these out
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
		if c is MeshInstance3D and not c.has_meta("gizmo") and not c.has_meta("readout"):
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

# --- slots --------------------------------------------------------------------------------------

func _slot_of_selection() -> Dictionary:
	# returns {parent, offer, node} for the selected path; for the root, parent is empty
	if selected_path.is_empty():
		return {"parent": {}, "offer": {}, "node": build.root}
	var parent := _node_at(selected_path.slice(0, selected_path.size() - 1))
	if parent.is_empty():
		return {}
	var key: String = selected_path[selected_path.size() - 1]
	return {"parent": parent, "offer": _slot_for(parent, key), "node": parent["children"].get(key, {})}

# --- picker -------------------------------------------------------------------------------

## The last step of the path to what a barrel is loaded with: not a slot, but picked like one.
const AMMO := "@ammo"

## The fire unit whose ammo is selected, or {}.
func _ammo_unit() -> Dictionary:
	return _node_at(selected_path.slice(0, -1)) if not selected_path.is_empty() and selected_path[-1] == AMMO else {}

## The rounds the barrel takes, then the ways the chosen one can be loaded.
func _ammo_rows(unit: Dictionary) -> void:
	var ch := Validator.unit_chain(build, unit)
	var now := Validator.active_caliber(build, unit)
	var load_now := Validator.active_load(build, unit)
	if AmmoLanes.mixed(build, unit):
		var wheel := _wheel(unit)
		load_now = wheel[mini(_chamber, wheel.size() - 1)] if _chamber >= 0 else wheel[0] if wheel.count(wheel[0]) == wheel.size() else "?"
	for c in ch["usable"] + ch["barrel"].filter(func(x): return not x in ch["usable"]):
		var rec: Dictionary = PartDB.calibers.get(c, {})
		var ok: bool = c in ch["usable"]
		_rows.append({"id": c, "round": c, "load": "", "name": rec.get("name", c), "state": PartCards.OK if ok else PartCards.BLOCKED, "current": c == now, "model": true,
			"why": "" if ok else "The barrel takes it, but the rest of the gun does not", "number": Words.FAMILIES.get(rec.get("caliber_family", ""), ""), "family": "Rounds"})
	if now == "":
		return                      # nothing to load
	var plain := {"id": "", "round": now, "load": "", "name": "Standard load", "state": PartCards.OK, "current": load_now in ["", "load_ball"], "model": true, "why": "", "number": "", "family": "Loads"}
	var loads := Validator.loads_for(build, unit).filter(func(l): return l != "load_ball").map(func(l): return {"id": l, "round": now, "load": l, "name": PartDB.loads[l]["name"], "state": PartCards.OK, "current": l == load_now, "model": true, "why": "", "number": "", "family": "Loads"})
	loads.sort_custom(func(a, b): return a["name"] < b["name"])
	_rows.append(plain)                     # ball is the standard load under another name
	_rows.append_array(loads)

func _choose_round(r: Dictionary) -> void:
	var rec: Dictionary = PartDB.calibers.get(r["id"], {}) if r["family"] == "Rounds" else PartDB.loads.get(r["id"], {})
	var said := "\n" + String(rec.get("desc", "")) if rec.get("desc", "") != "" else ""
	if r["state"] == PartCards.BLOCKED:
		_say("[b]%s[/b]  [color=#f58]won't work[/color]\n%s" % [r["name"], r["why"]])
		return
	if r["current"]:
		_say("[b]%s[/b]%s" % [r["name"], said])
		return
	_remember()
	var before: Dictionary = Stats.compute(build)["build"]
	var unit := _ammo_unit()
	if r["family"] == "Loads" and AmmoLanes.mixed(build, unit):
		var list := _wheel(unit)
		for k in list.size():
			if _chamber < 0 or _chamber == k:
				list[k] = r["id"]
		AmmoLanes.set_chambers(build, unit, list)
	else:
		if AmmoLanes.unit_of(build, AmmoLanes.holder(build, unit)).get("uid", -1) == unit["uid"]:      # the other lane keeps what it had
			AmmoLanes.holder(build, unit)["load"] = AmmoLanes.other_load(build, unit)
		unit["caliber" if r["family"] == "Rounds" else "load"] = r["id"]
	_rebuild()
	var change := _difference(before, Stats.compute(build)["build"])
	_say("[b]%s[/b]%s" % [r["name"], "\n" + change if change != "" else said])

## Put the selected part in another of its positions.
func choose_setting(id: String) -> void:
	var node := _node_at(selected_path)
	var fed := _ammo_unit()
	if not fed.is_empty() and AmmoLanes.mixed(build, fed):
		_chamber = -1 if id == "all" else int(id)
		_rebuild()
		return
	if not fed.is_empty():
		node = AmmoLanes.holder(build, fed)
	if not node.is_empty() and AmmoLanes.two_lanes(node["id"]):
		_switch_lane(node, id)
		return
	if node.is_empty() or Build.setting_of(node).get("id", "") == id:
		return
	_remember()
	var before: Dictionary = Stats.compute(build)["build"]
	node["setting"] = id
	_rebuild()
	var change := _difference(before, Stats.compute(build)["build"])
	if Stats.compute(build)["build"].has("_dormant") and not before.has("_dormant"):
		change = "[color=#fc3]The gun cannot fire like this: no round fits every part.[/color]"
	_say("[b]%s: %s[/b]%s" % [PartDB.get_part(node["id"])["name"], Build.setting_of(node).get("label", ""), "\n" + change if change != "" else ""])

## Another lane feeds: what is in it is what the stats and the ammo list are about from now on.
func _switch_lane(node: Dictionary, id: String) -> void:
	var unit := AmmoLanes.unit_of(build, node)
	if Build.setting_of(node).get("id", "") == id:
		return
	_remember()
	if unit.is_empty():                            # not on a barrel that fires
		node["setting"] = id
	else:
		AmmoLanes.swap(build, unit, _in_a_lane(unit))
	_rebuild()
	if not unit.is_empty():
		_say("[b]%s: %s[/b]\nIt feeds now. Pick its load under Ammo." % [AmmoLanes.names(build, unit)[0], FiringRange.load_name(Validator.active_load(build, unit))])

func _in_a_lane(unit: Dictionary) -> int:
	for u in Stats.compute(build)["units"]:
		if build.node_at(u["path"]).get("uid", -1) == unit["uid"]:
			return maxi(1, int(u["stats"].get("magazine_size", 1)) / 2)
	return 1

## The loads of the chambers of a gun that mixes them.
func _wheel(unit: Dictionary) -> Array:
	return AmmoLanes.chambers(build, unit, maxi(1, int(Stats.compute(build)["build"].get("magazine_size", 1))))

func _refresh_settings() -> void:
	var node := _node_at(selected_path)
	_settings = []
	var all: Array = PartDB.get_part(node["id"]).get("settings", []) if not node.is_empty() else []
	if not _ammo_unit().is_empty():                # what the pick is for: one of two lanes, or a chamber
		var unit := _ammo_unit()
		var h := AmmoLanes.holder(build, unit)
		if not h.is_empty():
			all = PartDB.get_part(h["id"])["settings"]
			node = h
		elif AmmoLanes.mixed(build, unit):
			_chamber = mini(_chamber, _wheel(unit).size() - 1)
			_settings.append({"id": "all", "label": "All", "current": _chamber < 0})
			for k in _wheel(unit).size():
				_settings.append({"id": str(k), "label": "Chamber %d" % (k + 1), "current": _chamber == k})
	if all.any(func(x): return not x.get("modifiers", []).is_empty() or x.has("family") or x.has("active_slot")) or not node.is_empty() and AmmoLanes.two_lanes(node["id"]):      # the others change nothing yet
		for s in all:
			_settings.append({"id": s["id"], "label": s["label"], "current": Build.setting_of(node).get("id", "") == s["id"]})
	setting_row.visible = _settings.size() > 1
	setting_row.widths = _settings.map(func(x): return PartCards.chip_width(x["label"]))
	setting_row.set_items(_settings.size())
	for i in _settings.size():
		if _settings[i]["current"]:
			setting_row.reveal(i)

func _difference(before: Dictionary, after: Dictionary) -> String:
	var d := {}
	for st in after:
		if st != "_dormant" and before.has(st) and absf(after[st] - before[st]) > 0.05:
			d[st] = after[st] - before[st]
	return _changes(d)

## Select a slot and show what goes in it.
func select_slot(path: Array) -> void:
	selected_path = path
	_rebuild.call_deferred()
	if compact and not (_paint_one and _tab == "Options" and not path.is_empty()):      # painting goes on from part to part
		_tab = "Parts"
		_sheet_size = maxi(_sheet_size, 1)
		_show_pages()
	var node := _node_at(path)
	if not path.is_empty() and path[-1] == AMMO:
		_say("[b]%s[/b]\nPick a round, then how it is loaded." % PartDB.calibers.get(Validator.active_caliber(build, _node_at(path.slice(0, -1))), {}).get("name", "Ammo"))
	elif node.is_empty():
		_say("[b]%s[/b]\nEmpty. Pick a part below." % _label_of(path))
	else:
		_say(_describe(node["id"], ""))

func _refresh_slots() -> void:
	_slots.clear()
	_walk_slots(build.root, [], "Receiver", false, {})
	var w := []
	var sel := 0
	for i in _slots.size():
		w.append(78.0 if _slots[i]["id"] != "" else 66.0)
		if _slots[i]["path"] == selected_path:
			sel = i
	slot_strip.widths = w
	slot_strip.set_items(_slots.size())
	slot_strip.reveal(sel)
	slot_list.set_items(_slots.size())
	slot_list.reveal(sel)

## `seen` counts the names given out: a gun with two barrels reads "Barrel" and "Barrel 2".
func _walk_slots(node: Dictionary, path: Array, label: String, required: bool, seen: Dictionary) -> void:
	seen[label] = seen.get(label, 0) + 1
	_slots.append({"path": path, "id": node.get("id", ""), "label": label if seen[label] == 1 else "%s %d" % [label, seen[label]], "required": required})
	if node.is_empty():
		return
	if PartDB.is_unit(PartDB.get_part(node["id"])) and node["children"].has("barrel"):
		var ch := Validator.unit_chain(build, node)
		var cal := Validator.active_caliber(build, node)
		if cal != "" or not ch["barrel"].is_empty():
			seen["Ammo"] = seen.get("Ammo", 0) + 1
			_slots.append({"path": path + [AMMO], "id": cal, "round": cal if cal != "" else ch["barrel"][0], "load": Validator.active_load(build, node), "label": "Ammo" if seen["Ammo"] == 1 else "Ammo %d" % seen["Ammo"], "required": false, "bad": cal == ""})
	for s in build.slots_of_node(node):
		_walk_slots(node["children"].get(s["key"], {}), path + [s["key"]], PartCards.slot_label(s["key"]), s["offer"].get("rule", "optional") == "required", seen)

func _label_of(path: Array) -> String:
	for s in _slots:
		if s["path"] == path:
			return s["label"]
	return PartCards.slot_label(path[-1]) if not path.is_empty() else "Receiver"

## Every part of the slot's type, sorted: fits, fits with a warning, does not fit.
func _refresh_candidates() -> void:
	_refresh_slots()
	_rows.clear()
	_cand_ids.clear()
	var sel := _slot_of_selection()
	if not _ammo_unit().is_empty():
		_ammo_rows(_ammo_unit())
	elif not sel.is_empty():
		var pool: Array
		if sel["offer"].is_empty():
			pool = PartDB.by_category.get("receiver", [])
		else:
			var off: Dictionary = sel["offer"]["offer"]
			pool = PartDB.candidates(off["type"], off["standard"], off.get("also_accepts", []))
		for pid in pool:
			var rec := PartDB.get_part(pid)
			var state := PartCards.OK
			var why := ""
			if not sel["offer"].is_empty():
				var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
				if not r["ok"]:
					state = PartCards.BLOCKED
					why = "\n".join(r["reasons"].map(Words.reason))
				elif not r["warnings"].is_empty():
					state = PartCards.WARN
					why = "\n".join(r["warnings"])
			_rows.append({"id": pid, "name": rec["name"], "state": state, "why": why, "number": PartCards.key_number(rec),
				"family": PartCards.family_label(rec), "maker": rec.get("maker", ""), "model": PartDB.has_model(pid),
				"current": not sel["node"].is_empty() and sel["node"]["id"] == pid})
		_rows.sort_custom(func(a, b): return a["state"] < b["state"] or (a["state"] == b["state"] and a["name"] < b["name"]))
		for r in _rows:
			_cand_ids.append(r["id"])
	var moved: bool = _listed_path != selected_path
	_listed_path = selected_path
	if moved:
		_filter = "all"
	_refresh_settings()
	_refresh_chips()
	_show_rows(moved)

func _refresh_chips() -> void:
	var fam := {}
	var fits := 0
	var models := 0
	for r in _rows:
		fits += int(r["state"] != PartCards.BLOCKED)
		models += int(r["model"])
		if r["family"] != "":
			fam[r["family"]] = fam.get(r["family"], 0) + 1
	_chips = [{"key": "all", "text": "All %d" % _rows.size()}]
	if fits < _rows.size():
		_chips.append({"key": "fits", "text": "Fits %d" % fits})
	if models > 0 and models < _rows.size():
		_chips.append({"key": "model", "text": "3D models %d" % models})
	if fam.size() > 1:
		var names := fam.keys()
		if not "Rounds" in names:
			names.sort()
		for f in names:
			_chips.append({"key": "f:" + f, "text": "%s %d" % [f, fam[f]]})
	for h in PartDB.makers:
		var made := _rows.filter(func(r): return r.get("maker", "") == h).size()
		if made > 0 and made < _rows.size():
			_chips.append({"key": "m:" + h, "text": "%s %d" % [PartDB.makers[h]["name"], made], "stripe": Color(PartDB.makers[h]["color"])})
	if not _chips.any(func(c): return c["key"] == _filter):
		_filter = "all"
	chip_row.widths = _chips.map(func(c): return PartCards.chip_width(c["text"]))
	chip_row.set_items(_chips.size())

func set_filter(key: String) -> void:
	_filter = key
	chip_row.redraw_all()
	_show_rows(true)

func _show_rows(jump: bool) -> void:
	_shown = _rows.filter(func(r):
		match _filter:
			"all": return true
			"fits": return r["state"] != PartCards.BLOCKED
			"model": return r["model"]
		return "f:" + r["family"] == _filter or "m:" + r.get("maker", "") == _filter)
	part_grid.set_items(_shown.size(), jump)
	if jump and not _shown.is_empty() and _shown[0].get("family", "") == "Rounds":
		return                      # the rounds come first; the load further down can wait
	if jump:
		for i in _shown.size():
			if _shown[i]["current"]:
				part_grid.reveal(i)

## Tapping a card puts the part on the gun, or says why it cannot go there.
func _on_card(i: int) -> void:
	var r: Dictionary = _shown[i]
	if r.has("round"):
		_choose_round(r)
		return
	var pid: String = r["id"]
	if r["current"]:
		_refresh_info(pid)
		_say(_describe(pid, ""))
		return
	if r["state"] == PartCards.BLOCKED:
		_refresh_info(pid)
		_say("[b]%s[/b]  [color=#f58]won't fit[/color]\n%s" % [r["name"], r["why"].replace("\n", " ")])
		return
	var change := _change_text(pid)
	var whole := dist > _fit_dist(_build_box()) * 0.95      # the whole gun is in view: keep it so if it grows
	_remember()
	var shelved := build.stash.size()
	if not install_part(pid):
		_undo_stack.pop_back()
		return
	if whole and (_fit_dist(_build_box()) > dist or _fit_dist(_build_box()) < dist * 0.6):      # it grew, or a rifle became a pistol
		_frame_build()
	var text := "[b]%s[/b]" % r["name"] + _came_off(shelved)        # first: the box is small and this is news
	if r["why"] != "":
		text += "\n[color=#fc3]%s[/color]" % r["why"].replace("\n", " ")
	text += made_bonus
	if change != "":
		text += "\n" + change
	elif r["why"] == "" and build.stash.size() <= shelved and made_bonus == "":
		text += "\n" + String(PartDB.get_part(pid).get("desc", ""))
	_say(text)

func _describe(pid: String, lead: String) -> String:
	return "[b]%s%s[/b]\n%s" % [lead, PartDB.get_part(pid)["name"], PartDB.get_part(pid).get("desc", "")]

## Stat changes of putting `pid` in the selected slot, the biggest first, better in green and worse in red.
func _change_text(pid: String) -> String:
	if selected_path.is_empty():
		return ""
	var d := Stats.delta(build, selected_path.slice(0, selected_path.size() - 1), selected_path[-1], pid)
	return _changes(d)

func _changes(d: Dictionary) -> String:
	for st in ["price", "weight", "complexity"]:         # on every part; the Details tab has them
		d.erase(st)
	var order := d.keys()
	order.sort_custom(func(x, y): return _share(x, d[x]) > _share(y, d[y]))
	return "  ".join(order.slice(0, 5).map(func(st): return _colored(st, d[st])))

## How big a change is, as a share of what the stat commonly runs to.
func _share(st: String, v: float) -> float:
	return absf(v) / {"damage": 60.0, "fire_rate": 900.0, "velocity": 900.0, "spread": 6.0, "magazine_size": 40.0, "reload_time": 4.0}.get(st, 100.0)

func _colored(st: String, change: float) -> String:
	return "[color=%s]%s %s[/color]" % ["#7d7" if Words.good(st, change) else "#f77", Words.stat(st), Words.signed(snappedf(change, 0.1))]

## What the last change took off the gun with it, in words.
func _came_off(before: int) -> String:
	if build.stash.size() <= before:
		return ""
	var names := build.stash.slice(before).map(func(e): return PartDB.get_part(e["node"]["id"]).get("name", ""))
	return "\n[color=#fc3]Came off: %s%s[/color]" % [", ".join(names.slice(0, 3)), " and %d more" % (names.size() - 3) if names.size() > 3 else ""]

var made_bonus := ""                   # what the last part completed, for the note under the gun

func _can_fire() -> bool:
	return Stats.compute(build)["units"].any(func(u): return not u["stats"].has("_dormant") and float(u["stats"].get("magazine_size", 0)) > 0.0)

func install_part(pid: String) -> bool:
	made_bonus = ""
	var sel := _slot_of_selection()
	if sel.is_empty() or sel["offer"].is_empty():
		# swapping the root receiver: keep the compatible children
		if selected_path.is_empty():
			var fired := _can_fire()
			var had := {}
			build.walk(func(_n, path): if not path.is_empty(): had[String(path[-1]).get_slice("[", 0)] = true)
			build.swap_receiver(pid)
			for i in range(build.stash.size() - 1, -1, -1):        # what was on the shelf may fit this one
				build.put_back(i)
			if fired and not _can_fire():
				Autofill.make_work(build, Autofill.COMMON.filter(func(k): return had.has(k)))
				made_bonus = "\n[color=#7d7]New barrel and feed, so that it fires.[/color]"
			var set_: String = PartDB.get_part(pid).get("part_family", "")
			var own: Array = PartDB.parts.values().filter(func(p): return p.get("part_family", "") == set_ and p["category"] == "barrel")
			if set_ != "" and not own.is_empty() and not build.all_nodes().any(func(n): return n["id"] in own.map(func(p): return p["id"])):
				made_bonus += "\n[color=#7d7]Made for its own barrel: %s.[/color]" % own[0]["name"]
			selected_path = []
			_rebuild()
			return true
		return false
	var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
	if not r["ok"]:
		_refresh_info(pid)
		return false
	var key: String = selected_path[selected_path.size() - 1]
	var had: Array = Stats.makers_of(build, Validator.not_counted(build))["tiers"]
	build.install(sel["parent"], key, pid)
	_rebuild()
	var has: Array = Stats.makers_of(build, Validator.not_counted(build))["tiers"]
	for row in [["#7d7", "bonus", has.filter(func(t): return not t in had)], ["#fc3", "bonus lost", had.filter(func(t): return not t in has)]]:
		for t in row[2]:
			var house: Dictionary = PartDB.makers.get(t[0], PartDB.variety)
			var mods: Array = PartDB.variety["modifiers"] if t[0] == "variety" else house["tiers"][t[1]]["modifiers"]
			made_bonus += "\n[color=%s]%s %s: %s[/color]" % [row[0], house["name"], row[1], ", ".join(mods.map(func(m): return Words.modifier(m)))]
	return true

func _on_remove() -> void:
	if not _ammo_unit().is_empty():
		return
	var sel := _slot_of_selection()
	if sel.is_empty() or sel["offer"].is_empty():
		return
	if sel["node"].is_empty():
		return
	_remember()
	build.remove(sel["parent"], selected_path[selected_path.size() - 1])
	_rebuild()
	_say(_describe(sel["node"]["id"], "Removed: ").get_slice("\n", 0))

const RARITY := ["common", "uncommon", "rare", "exotic"]      # handoff glossary, C/U/R/E tier

func _refresh_info(preview_id: String = "") -> void:
	var sel := _slot_of_selection()
	var pid := preview_id
	if pid == "" and not sel.is_empty() and not sel["node"].is_empty():
		pid = sel["node"]["id"]
	info_page.scroll_vertical = 0
	if not _ammo_unit().is_empty() and preview_id == "":
		info.text = _shelf_text(_ammo_text(_ammo_unit()) + _gun_text())
		return
	info.text = _shelf_text((_part_text(pid) + _fit_text(sel, pid if preview_id != "" else "") if pid != "" else "[i]Empty slot. Pick a part from the list.[/i]\n") + _gun_text())

func _ammo_text(unit: Dictionary) -> String:
	var t := ""
	for rec in [PartDB.calibers.get(Validator.active_caliber(build, unit), {}), PartDB.loads.get(Validator.active_load(build, unit), {})]:
		if rec.is_empty():
			continue
		t += "[b]%s[/b]\n" % rec["name"]
		if rec.has("caliber_family"):
			t += "[color=#9aa]%s round[/color]\n" % Words.FAMILIES.get(rec["caliber_family"], "")
		t += "[i]%s[/i]\n" % rec.get("desc", "")
		for m in rec.get("modifiers", []):
			t += "  %s\n" % _mod_line(m)
		if rec.get("special", "") != "":
			t += "[i]%s[/i]%s\n" % [rec["special"], Words.later_note(rec)]
		t += "\n"
	return t.trim_suffix("\n")

func _part_text(pid: String) -> String:
	var rec := PartDB.get_part(pid)
	var t := "[b]%s[/b]\n[color=#9aa]%s  ·  %s[/color]\n" % [rec["name"], Words.plain(String(rec["category"])), RARITY[clampi(int(rec.get("rarity", 0)), 0, 3)]]
	t += "Weight %s kg   Price %d   Complexity %d\n" % [Words.number(rec.get("mass_kg", 0.0)), rec.get("price", 0), rec.get("complexity", 0)]
	if rec.has("maker"):
		var house: Dictionary = PartDB.makers[rec["maker"]]
		t += "[color=#%s]%s[/color]  %s\n" % [house["color"], house["name"], house["desc"]]
	if rec.get("desc", "") != "":
		t += "[i]%s[/i]\n" % rec["desc"]
	var cals := PartDB.accepted_calibers(rec)
	if cals.size() > 0:
		var names := cals.map(func(c): return PartDB.calibers.get(c, {}).get("name", c))
		t += "Takes: %s\n" % (", ".join(names.slice(0, 6)) + (" and %d more" % (names.size() - 6) if names.size() > 6 else ""))
	var zoom := PartCards.zoom_text(rec.get("optic", {}))
	if zoom != "":
		t += "Zoom: %s\n" % zoom
	for mod in rec.get("modifiers", []):
		t += "  %s\n" % _mod_line(mod)
	if rec.get("physics", {}).has("flash_scale"):
		t += "  Muzzle flash %s%%\n" % Words.signed(snappedf((float(rec["physics"]["flash_scale"]) - 1.0) * 100.0, 0.1))
	for st in rec.get("settings", []):
		t += "Set to %s: %s\n" % [String(st["label"]).to_lower(), ", ".join(st.get("modifiers", []).map(func(m): return _mod_line(m)))] if not st.get("modifiers", []).is_empty() else ""
	if rec.get("special", "") != "":
		t += "[i]%s[/i]%s\n" % [rec["special"], Words.later_note(rec)]
	for row in [["Needs: ", rec.get("requires", []).map(Words.entry_tag)], ["Needs one of: ", rec.get("requires_any", []).map(Words.entry_tag)],
			["Won't go with: ", rec.get("forbids", []).map(Words.entry_tag)], ["Counts as: ", Words.wanted_tags(rec)]]:
		if not row[1].is_empty():
			t += "%s%s\n" % [row[0], ", ".join(row[1].map(Words.tag))]
	var room := []
	for o in rec.get("offers", []):
		var l := PartCards.slot_label(String(o["id"])).to_lower()
		if not l in room:
			room.append(l)
	if room.size() > 0:
		t += "Room for: %s\n" % ", ".join(room)
	return t

func _mod_line(m: Dictionary) -> String:
	var line := Words.modifier(m)
	if m.get("state") is Dictionary and not Moment.possible(m["state"]):
		return "[color=#889]%s (not at this range yet)[/color]" % line
	if m["op"] == "set":
		return line
	return "[color=%s]%s[/color]" % ["#7d7" if Words.good(m["stat"], float(m.get("value", 0.0))) else "#f77", line]

## Would the part go in the selected slot, and what would it change?
func _fit_text(sel: Dictionary, pid: String) -> String:
	if pid == "" or sel.is_empty() or sel["offer"].is_empty():
		return ""
	var r := Validator.can_install(build, sel["parent"], sel["offer"], pid)
	if not r["ok"]:
		return "\n[color=#e55]Won't fit:\n - %s[/color]\n" % "\n - ".join(r["reasons"].map(Words.reason))
	var t := ""
	var d := Stats.delta(build, selected_path.slice(0, selected_path.size() - 1), selected_path[-1], pid)
	if not d.is_empty():
		t += "\n[b]Change to the gun[/b]\n"
		for st in d:
			t += "  %s\n" % _colored(st, d[st])
	for w in r["warnings"]:
		t += "\n[color=#fc3]%s[/color]\n" % w
	return t

## Which houses are on the gun, what that brings, and what one more part would bring.
func _makers_text(m: Dictionary) -> String:
	var count: Dictionary = m.get("count", {})
	if count.is_empty():
		return ""
	var t := "\n[b]Makers[/b]\n"
	var houses := count.keys()
	houses.sort_custom(func(a, b): return count[a] > count[b] or count[a] == count[b] and a < b)
	for h in houses:
		var house: Dictionary = PartDB.makers[h]
		t += "[color=#%s]%s[/color]  %d part%s\n" % [house["color"], house["name"], count[h], "" if count[h] == 1 else "s"]
		for tier in house["tiers"]:
			var what := ", ".join(tier["modifiers"].map(func(x): return Words.modifier(x)))
			if count[h] >= int(tier["count"]):
				t += "  [color=#7d7]%s[/color]\n" % what
			else:
				t += "  [color=#9aa]%d more: %s[/color]\n" % [int(tier["count"]) - count[h], what]
				break
	var v := ", ".join(PartDB.variety["modifiers"].map(func(x): return Words.modifier(x)))
	t += "  [color=#7d7]All five makers: %s[/color]\n" % v if m["variety"] else "[color=#9aa]A part from each of the five: %s[/color]\n" % v
	return t

## Every number of the whole gun.
func _gun_text() -> String:
	var all := Stats.compute(build)
	var st: Dictionary = all["build"]
	var t := _makers_text(all.get("makers", {})) + "\n[b]The whole gun[/b]\n[table=2]"
	for k in Words.STATS:
		if st.has(k):
			t += "[cell]%s   [/cell][cell]%s[/cell]" % [Words.stat(k), "-" if st.has("_dormant") and not k in ["weight", "price", "complexity", "handling", "steadiness"] else Words.value(k, st[k])]
	return t + "[/table]\n"

## `more` with the parts that lost their place in the last changes around it. Tapping one puts it back; those with no place on this gun wait for another.
func _shelf_text(more: String) -> String:
	if build.stash.is_empty():
		return more
	var fits := ""
	var waits := []
	for i in range(build.stash.size() - 1, maxi(-1, build.stash.size() - 9), -1):
		var name: String = PartDB.get_part(build.stash[i]["node"]["id"]).get("name", "")
		if build.place_for(i).is_empty():
			waits.append(name)
		else:
			fits += "  [url=shelf:%d]%s[/url]\n[font_size=%d] [/font_size]\n" % [i, name, 13 if compact else 4]
	return ("[b]Came off[/b]  (tap to put back)\n" + fits if fits != "" else "") + more \
		+ ("\n[b]Kept for a gun that takes them[/b]\n[color=#9aa]%s[/color]\n" % ", ".join(waits) if not waits.is_empty() else "")

func _on_info_link(meta) -> void:
	if not String(meta).begins_with("shelf:") or _info_swiped:
		return                     # the text follows the finger, so the end of a swipe looks like a tap on the link
	var i := int(String(meta).get_slice(":", 1))
	if i >= build.stash.size():
		return
	var part: String = PartDB.get_part(build.stash[i]["node"]["id"]).get("name", "")
	var from_end := build.stash.size() - i
	_remember()                # this may drop the oldest
	var path := build.put_back(build.stash.size() - from_end)
	if path.is_empty():
		_undo_stack.pop_back()
		_say("[b]%s[/b]  [color=#f58]has no free place[/color]\nNo empty slot on this gun takes it." % part)
		return
	selected_path = path
	_rebuild.call_deferred()
	_say("[b]%s[/b]\nBack on the gun." % part)

func _update_status() -> void:
	var st: Dictionary = Stats.compute(build)["build"]
	var lines := []
	# what is wrong comes first: the corner is small, and the end of a long text is lost
	var wrong := []
	for i in Validator.audit(build):
		var text := Words.reason(i["text"])
		if i["severity"] != "info" and not text.get_slice(": ", text.get_slice_count(": ") - 1) in wrong.map(func(w): return w.get_slice(": ", w.get_slice_count(": ") - 1)):
			wrong.append(text)
	var missing := []
	for s in _slots:
		if s["required"] and s["id"] == "":
			missing.append(String(s["label"]).to_lower())
	if not missing.is_empty():
		wrong.push_front("Still needs: " + ", ".join(missing.slice(0, 4)) + (" and more" if missing.size() > 4 else ""))
	elif st.has("_dormant") and wrong.is_empty():
		wrong.append("This gun cannot fire")
	if not wrong.is_empty():
		lines.append("[color=#fc3]%s[/color]" % "  ·  ".join(wrong.slice(0, 1 if compact else 3)))
	var names := Validator.usable_calibers(build, null).map(func(c): return PartDB.calibers.get(c, {}).get("name", c))
	lines.append("%s kg  ·  %s" % [Words.number(build.total_weight()), "No ammo" if names.is_empty() else ", ".join(names.slice(0, 2)) + (" +%d" % (names.size() - 2) if names.size() > 2 else "")])
	if st.has("damage") and not st.has("_dormant"):
		if compact and _free.size.x < 380.0:
			lines.append("Damage %s  ·  Spread %s  ·  Recoil %d" % [Words.value("damage", st["damage"]), Words.number(snappedf(st["spread"], 0.1)), st["recoil_v"]])
		else:
			lines.append("Damage %s  ·  %s  ·  Spread %s  ·  Recoil %d  ·  %d round%s  ·  Handling %d" % [Words.value("damage", st["damage"]), Words.value("fire_rate", st["fire_rate"]), Words.value("spread", st["spread"]), st["recoil_v"], st["magazine_size"], "" if int(st["magazine_size"]) == 1 else "s", st["handling"]])
	status.text = "\n".join(lines)

# --- camera / input -----------------------------------------------------------------------------

func _build_box() -> AABB:
	var aabb := AABB()
	var first := true
	for key in _part_nodes:
		for mi in _meshes_of(_part_nodes[key]):
			if mi.visibility_range_begin > 0.0 or mi.mesh == null:
				continue
			var wb: AABB = mi.global_transform * mi.mesh.get_aabb()
			aabb = wb if first else aabb.merge(wb)
			first = false
	return aabb

## The top of a phone's screen that the numbers of the gun take.
func _status_h() -> float:
	return clampf(status.get_content_height() + 14.0, 56.0, 92.0)

## Where on the screen the point the camera turns around sits: the middle of what the panels leave free.
func _view_centre() -> Vector2:
	return _free.get_center() + (Vector2(0, _status_h() * 0.5 - 10.0) if compact else Vector2.ZERO)

## Camera distance that shows all of the gun.
func _fit_dist(aabb: AABB) -> float:
	# how far back until every corner of the gun's box falls inside the free part of the screen
	var vs := _logical_size()
	var t := tan(deg_to_rad(cam.fov * 0.5)) / maxf(vs.y, 1.0)          # half the view's height, per px of the screen
	var tx := t * maxf(_free.size.x - 16.0, 60.0)
	var ty := t * maxf(_free.size.y - (_status_h() if compact else 0.0), 60.0)
	var view := Basis.from_euler(Vector3(deg_to_rad(-pitch), deg_to_rad(yaw), 0))
	var shift := (_view_centre() - vs * 0.5) * 2.0 * t                # the camera steps aside by this much, so near corners move further
	return clampf(_far_enough(aabb, view, tx, ty, shift), 0.3, 8.0)

func _far_enough(aabb: AABB, view: Basis, tx: float, ty: float, shift: Vector2) -> float:
	var d := 0.0
	for i in 8:
		var c := view.inverse() * (aabb.get_endpoint(i) - aabb.get_center())
		d = maxf(d, c.z + maxf(absf(c.x + shift.x * c.z) / tx, absf(c.y - shift.y * c.z) / ty))
	return d

func _lower_mat() -> void:
	if range_scene == null and model_root.is_inside_tree():
		_bench_nodes[0].position.y = minf(MAT_Y, _build_box().position.y - 0.03)

func _frame_build() -> void:
	var aabb := _build_box()
	if aabb.size != Vector3.ZERO and _shot_path == "":           # a scripted shot sets its own camera
		cam_target = aabb.get_center()
		if catalog_mode:
			dist = clampf(maxf(aabb.size.x * 1.15, maxf(aabb.size.y * 2.0, aabb.size.z * 1.5 + 0.2)), 0.3, 6.0)
			cam_target.y -= 0.1
		else:
			dist = _fit_dist(aabb)

const ORBIT_DEG_PER_PX := 0.16         # per physical pixel, so a swipe feels the same on every screen
const TAP_SLOP := 12.0                 # logical px a finger may wander and still count as a tap
const TAP_MS := 700

func _over_ui(pos: Vector2) -> bool:
	for c in [_left_panel, _right_panel, _sheet, _infobar, _frame_btn, _range_btn]:
		if c != null and c.visible and c.get_global_rect().has_point(pos):
			return true
	return false

func _input(ev: InputEvent) -> void:
	if range_scene != null:
		return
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
	if range_scene != null:
		return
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
		elif _over_ui(ev.position):
			return                       # a list or page that is at its end
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(0.08, dist * 0.9)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(6.0, dist * 1.1)
	elif ev is InputEventKey and ev.pressed and ev.keycode == KEY_F:
		_frame_build()
	elif ev is InputEventKey and ev.pressed and ev.keycode == KEY_L:
		_checks["Lasers and lights on"].button_pressed = not lights_on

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
	select_slot(path)

func _pick(pos: Vector2):
	# Right on an empty slot's marker: that slot. The markers are tiny, so away from the gun a finger may miss by more.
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
	if best_slot != null and best_d < 12.0:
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
	return best_path if best_path != null else best_slot      # beside the gun the nearest marker is meant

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

## Write the bench down, if it changed since the last time.
func _keep() -> void:
	_bench_dirty = 0.0
	if keep_bench:
		Saves.save_bench(build, _open_build().get("id", ""))

# --- the firing range ---------------------------------------------------------------------------

var range_scene: FiringRange
var range_kept := {}                   # target, distance, lights and last results, for the next visit
var _came_from: Array = []

## Take the gun to the range. It is the same model and the same build: what is fired there is fired.
var glow: GunLights                     # the lasers and lamps of the gun, lit on the bench as well
var lights_on := true
var _glow_clock := 0.0

func _light_up(yes: bool) -> void:
	if glow != null:
		glow.put_out()
		glow.queue_free()
		glow = null
	if yes:
		glow = GunLights.new()
		add_child(glow)
		glow.gather(_part_nodes)
		_read_out()

## The counters and gauges on the gun show what is in it.
func _read_out() -> void:
	var readouts := GunReadouts.new()
	readouts.gather(_part_nodes, _animated)
	if readouts.list.is_empty():
		return
	var all := []
	for u in Stats.compute(build)["units"]:
		var full := int(u["stats"].get("magazine_size", 0))
		if u["stats"].has("_dormant") or full <= 0:
			continue
		if not AmmoLanes.holder(build, build.node_at(u["path"])).is_empty():      # a counter counts the lane that feeds
			full /= 2
		var s = build.node_at(u["path"]).get("state")
		s = s if s is Dictionary else {}
		all.append({"path": u["path"], "rounds": mini(int(s.get("mag", full - 1)), full) + int(s.get("chamber", 1)), "full": full + 1, "shots": s.get("shots", 0), "heat": 0.0,
			"load": u["load"], "ready": int(s.get("chamber", 1)) > 0 and s.get("stop", "") == ""})
	readouts.update(all, {})

## What the switch on the gun starts at: a laser that is set to infrared starts there.
func glow_mode() -> String:
	return "Infrared" if build.all_nodes().any(func(n): return Build.setting_of(n).get("id", "") == "ir") else ""

func _shine(delta: float) -> void:
	if glow == null or not glow.any():
		return
	_glow_clock += delta
	glow.held = lights_on
	glow.set_mode("Off" if not lights_on else glow_mode() if glow_mode() in glow.modes else glow.modes[0] if not glow.modes.is_empty() else "")
	glow.shine(_glow_clock, func(b: Dictionary) -> Array:
		var x: Basis = b["at"].global_basis.orthonormalized()
		var way := x.x
		if b["id"] == "lsr_rainbow_laser":
			way = (way - (b["at"].global_position - glow.middle(b)) * 0.25).normalized()        # they meet far down the hall
		return [b["at"].global_position + way * 4.0, false], true, 1.2)

func open_range() -> void:
	if range_scene != null or catalog_mode:
		return
	_keep()
	_touches.clear()
	_tap.clear()
	_orbit_vel = Vector2.ZERO
	explode = 0.0
	xray = false
	animate = false
	_came_from = selected_path
	selected_path = ["__none__"]
	_rebuild()
	for g in _anchor_gizmos_all():
		g.visible = false
	_light_up(false)
	$UI.visible = false
	_bench_light(false)
	range_scene = FiringRange.new()
	add_child(range_scene)
	range_scene.left.connect(close_range)
	range_scene.enter(self)

func close_range() -> void:
	var r := range_scene
	range_scene = null
	add_child(model_root)
	r.queue_free()
	anim_t = 0.0
	_apply_animation()
	$UI.visible = true
	_bench_light(true)
	cam.current = true
	selected_path = _came_from
	_sync_view_options()
	_rebuild()
	if not r.card.is_empty():
		var c: Dictionary = r.card
		_say("[b]Back from the range[/b]\n" + ("Last string: %s%d points at %d m." % ["group %.1f cm, " % c["group"] if c["group"] > 0.0 else "", c["score"], c["distance"]] if c["kind"] == "Paper" else "Last string: %d hits with %d shots at %d m." % [c["hits"], c["shots"], c["distance"]]))
	else:
		_say("[b]Back from the range[/b]\nThe gun keeps its rounds, heat and dirt.")

func _bench_light(on: bool) -> void:
	for l in _bench_nodes:
		l.visible = on

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:      # fingers that lift now are never heard of
		_touches.clear()
		_tap.clear()
		_ui_fingers.clear()
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and _bench_dirty > 0.0:
		_keep()

func _process(delta: float) -> void:
	if range_scene != null:
		_frames += 1
		if _shot_path != "" and _frames > 20:
			RenderingServer.frame_post_draw.connect(_save_shot, CONNECT_ONE_SHOT)
			set_process(false)
		return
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
	# keep the point the camera turns around in the middle of the free part of the screen
	var vs := _logical_size()
	var per_px := 2.0 * dist * tan(deg_to_rad(cam.fov * 0.5)) / maxf(vs.y, 1.0)
	var off := (_view_centre() - vs * 0.5) * per_px
	cam.h_offset = -off.x
	cam.v_offset = off.y
	if _bench_dirty > 0.0:
		_bench_dirty -= delta
		if _bench_dirty <= 0.0:
			_keep()
	if animate:
		anim_t = fmod(anim_t + delta * 0.6, 1.0)
	_apply_animation()
	_shine(delta)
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

## `still`: parts that stay as they are. The range moves only what a shot moves; the bench shows everything that can.
func _apply_animation(still := {}) -> void:
	for g in _animated:
		if not is_instance_valid(g) or still.has(g):
			continue
		var a: Dictionary = g.get_meta("anim")
		var v := _sample(a.get("keys", []), anim_t)
		if anim_t > 0.6 and g.name == &"cylinder":        # it goes on to the next chamber, not back to the last one
			v = 1.0
		var rest: Vector3 = g.get_meta("rest")
		var axis: Vector3 = a.get("axis", Vector3.RIGHT)
		if a.get("type", "slide") == "slide":
			g.position = rest + axis * (v * float(a.get("amount", 0.0)))
		else:
			g.position = rest
			g.basis = Basis(axis.normalized(), deg_to_rad(v * float(a.get("amount", 0.0))))

## Show one detail level of every part whatever the distance; a part without that level shows its nearest finer one.
func _apply_lod_override() -> void:
	for key in _part_nodes:
		var by_group := {}
		for mi in _all_mesh_instances(_part_nodes[key]):
			var n := String(mi.name)
			var at := n.rfind("lod")
			if mi.has_meta("gizmo") or at < 0 or not n.substr(at + 3).is_valid_int():
				continue
			if not mi.has_meta("lod_range"):
				mi.set_meta("lod_range", Vector2(mi.visibility_range_begin, mi.visibility_range_end))
			var g := [mi.get_parent(), n.substr(0, at)]
			if not by_group.has(g):
				by_group[g] = {}
			by_group[g][int(n.substr(at + 3))] = mi
		for g in by_group:
			var levels: Dictionary = by_group[g]
			var want := force_lod
			while want > 0 and not levels.has(want):
				want -= 1
			for l in levels:
				var mi: MeshInstance3D = levels[l]
				var range: Vector2 = mi.get_meta("lod_range") if force_lod < 0 else Vector2.ZERO
				mi.visibility_range_begin = range.x
				mi.visibility_range_end = range.y
				mi.visible = force_lod < 0 or l == want

func _all_mesh_instances(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		if c is MeshInstance3D:
			out.append(c)
		elif c is Node3D and not (c.has_meta("part_id")):
			out.append_array(_all_mesh_instances(c))
	return out
