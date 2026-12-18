extends Node3D
## Hilt Forge: build an energy-blade hilt from swappable parts, choose blade type and crystal, ignite and swing it.
## Phone first: one-finger orbit with fling, pinch zoom, two-finger pan, tap a part to pick its slot, bottom sheet UI.
## Command line (after `--`): --shot file.png  --cam yaw,pitch,dist  --blade id --crystal id --emitter id --grip id
##   --guard id --switch id --pommel id --body finish --trim finish --tab slot  --off  --swing t

const SAVE_PATH := "user://hilt_forge.cfg"
const ORBIT_DEG_PER_PX := 0.16
const TAP_SLOP := 12.0
const TAP_MS := 700

var sel := {"blade": "single", "crystal": "glacier", "emitter": "halo", "grip": "ribbed", "guard": "none",
	"switch": "stud", "pommel": "cap"}
var body_finish := "steel"
var trim_finish := "brass"
var hue := 0.55
var glow_v := 1.0
var len_v := 1.0
var vol := 0.7

var cam: Camera3D
var cam_target := Vector3.ZERO
var yaw := 12.0
var pitch := 8.0
var dist := 2.4
var pivot: Node3D
var holder: Node3D
var hilt: Node3D
var rig: BladeRig
var info: Dictionary = {}
var mats: Dictionary = {}
var floor_mi: MeshInstance3D
var _bodies := {}                      # slot -> StaticBody3D for the hilt parts
var _blade_bodies: Array = []
var _bbox_y := Vector2.ZERO            # in pivot space
var _span := 1.4

var ignited := true
var ext_t := 1.0
var swing := false
var spin := true
var sound_on := true
var _swing_t := 0.0
var _swing_speed := 0.0
var _prev_rot := Vector3.ZERO
var _clash_t := 0.0
var _flash := {}
var _time := 0.0

var hum_p: AudioStreamPlayer
var fx_p: AudioStreamPlayer
var snd := {}

# touch
var _touches := {}
var _ui_fingers := {}
var _tap := {}
var _orbit_vel := Vector2.ZERO
var _last_drag_ms := 0
var _last_tap_ms := 0
var _last_tap_pos := Vector2.ZERO
var _mouse_down_pos := Vector2.ZERO
var _mouse_dragged := false
var ui_scale := 1.0
var force_size := Vector2.ZERO

# ui
var _root: Control
var _topbar: HFlowContainer
var _sheet: PanelContainer
var _tabs_box: HBoxContainer
var _tab_buttons := {}
var _content: VBoxContainer
var _desc: Label
var _tab := "blade"
var _ignite_btn: Button
var _free_rect := Rect2()
var _shot_path := ""
var _frames := 0
var _args := {}
var _sw_hue_slider: HSlider

func _ready() -> void:
	_args = _parse_args()
	_load()
	for k in sel.keys():
		if _args.has(k):
			sel[k] = _args[k]
	if _args.has("body"):
		body_finish = _args["body"]
	if _args.has("trim"):
		trim_finish = _args["trim"]
	if _args.has("tab"):
		_tab = _args["tab"]
	_make_world()
	_make_audio()
	_build_ui()
	_rebuild_hilt()
	if _args.has("off"):
		ignited = false
		ext_t = 0.0
		rig.set_extension(0.0)
	if _args.has("cam"):
		var c: PackedStringArray = String(_args["cam"]).split(",")
		yaw = float(c[0])
		pitch = float(c[1])
		if c.size() > 2:
			dist = float(c[2])
	if _args.has("swing"):
		swing = true
		_swing_t = float(_args["swing"])
	if _args.has("shot"):
		_shot_path = _args["shot"]
		spin = false
	if _args.has("glow"):
		glow_v = float(_args["glow"])
		rig.set_glow(glow_v)
	_layout()
	if not _args.has("cam"):
		_frame()
	if _args.has("focus"):
		_focus_slot(_args["focus"])
		cam_target = _goal_target
		dist = _goal_dist
		_cam_goal_set = false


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

# --- persistence -------------------------------------------------------------------------------

func _load() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	for k in sel.keys():
		var v: String = cf.get_value("build", k, sel[k])
		for d in SaberParts.CATALOG[k]:
			if d["id"] == v:
				sel[k] = v
	body_finish = cf.get_value("build", "body", body_finish)
	trim_finish = cf.get_value("build", "trim", trim_finish)
	hue = cf.get_value("build", "hue", hue)
	glow_v = cf.get_value("build", "glow", glow_v)
	len_v = cf.get_value("build", "len", len_v)
	vol = cf.get_value("build", "vol", vol)

func _save() -> void:
	var cf := ConfigFile.new()
	for k in sel.keys():
		cf.set_value("build", k, sel[k])
	cf.set_value("build", "body", body_finish)
	cf.set_value("build", "trim", trim_finish)
	cf.set_value("build", "hue", hue)
	cf.set_value("build", "glow", glow_v)
	cf.set_value("build", "len", len_v)
	cf.set_value("build", "vol", vol)
	cf.save(SAVE_PATH)

# --- world -------------------------------------------------------------------------------------

func _make_world() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.18, 0.24, 0.42)
	sm.sky_horizon_color = Color(0.75, 0.8, 0.92)
	sm.ground_horizon_color = Color(0.35, 0.37, 0.45)
	sm.ground_bottom_color = Color(0.03, 0.03, 0.05)
	sm.sky_energy_multiplier = 1.5
	sky.sky_material = sm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.04, 0.06)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.035, 0.04, 0.06)
	env.fog_density = 0.35
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, -30, 0)
	key.light_energy = 2.4
	key.light_color = Color(1.0, 0.96, 0.9)
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-15, 150, 0)
	rim.light_energy = 1.0
	rim.light_color = Color(0.6, 0.75, 1.0)
	add_child(rim)
	pivot = Node3D.new()
	add_child(pivot)
	holder = Node3D.new()
	pivot.add_child(holder)
	floor_mi = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(10, 10)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.07, 0.075, 0.09)
	fm.metallic = 0.5
	fm.roughness = 0.38
	floor_mi.material_override = fm
	add_child(floor_mi)
	cam = Camera3D.new()
	cam.fov = 36
	cam.near = 0.02
	cam.far = 30.0
	add_child(cam)
	cam.current = true

func _make_audio() -> void:
	snd = {"hum": Sfx.hum(), "ignite": Sfx.ignite(), "retract": Sfx.retract(), "clash": Sfx.clash()}
	hum_p = AudioStreamPlayer.new()
	hum_p.stream = snd["hum"]
	hum_p.volume_db = -80.0
	add_child(hum_p)
	fx_p = AudioStreamPlayer.new()
	add_child(fx_p)
	hum_p.play()

func _play_fx(name: String, db: float = -4.0) -> void:
	if not sound_on:
		return
	fx_p.stream = snd[name]
	fx_p.volume_db = db + linear_to_db(maxf(vol, 0.01))
	fx_p.play()

# --- building the saber --------------------------------------------------------------------------

func _rebuild_hilt() -> void:
	if hilt != null:
		hilt.queue_free()
	if rig != null:
		rig.queue_free()
	mats = SaberParts.make_mats(body_finish, trim_finish)
	info = SaberParts.assemble(sel, mats)
	hilt = info["node"]
	holder.add_child(hilt)
	rig = BladeRig.new()
	holder.add_child(rig)
	var defs := BladeRig.defs_for(sel["blade"], info)
	rig.configure(defs)
	rig.set_length_scale(len_v)
	rig.set_glow(glow_v)
	rig.set_extension(_smooth(ext_t))
	holder.position.y = -float(info["grip_center"])
	# stubs for side blades that have no guard hardware
	for c in hilt.get_children():
		if c.has_meta("stub"):
			(c as Node3D).visible = sel["blade"] == "cross" and (info["quill"] as Array).size() > 0 and (info["quill"][0] as Dictionary).has("stub")
	_bodies.clear()
	for c in hilt.get_children():
		if c is StaticBody3D:
			_bodies[c.get_meta("slot")] = c
	_blade_bodies.clear()
	for i in range(defs.size()):
		var b := StaticBody3D.new()
		b.set_meta("slot", "blade")
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.045
		cyl.height = 0.1
		cs.shape = cyl
		b.add_child(cs)
		holder.add_child(b)
		_blade_bodies.append(b)
	_update_blade_bodies()
	var low := -0.04
	if info["double"]:
		low = float(info["bo_bottom"]) - 0.9 * len_v
	var high := float(info["bo_top"]) + float((defs[0] as Dictionary)["L"]) * len_v
	_bbox_y = Vector2(low - float(info["grip_center"]), high - float(info["grip_center"]))
	_span = _bbox_y.y - _bbox_y.x
	floor_mi.position.y = _bbox_y.x - 0.22
	_color_update(true)
	_save()
	_frame()

func _update_blade_bodies() -> void:
	for i in range(_blade_bodies.size()):
		var d: Dictionary = rig.defs[i]
		var b: StaticBody3D = _blade_bodies[i]
		var l: float = maxf(float(d["L"]) * len_v * _smooth(ext_t), 0.02)
		var dir: Vector3 = d["d"]
		var basis := Basis(Quaternion(Vector3.UP, dir)) if not dir.is_equal_approx(Vector3.DOWN) else Basis(Vector3.RIGHT, PI)
		b.transform = Transform3D(basis, (d["o"] as Vector3) + dir * l * 0.5)
		((b.get_child(0) as CollisionShape3D).shape as CylinderShape3D).height = l

func _smooth(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)

func _color_update(force: bool = false) -> void:
	var id: String = sel["crystal"]
	var pair: Array = SaberParts.CRYSTALS[id]
	var c: Color = pair[0]
	var core: Color = pair[1]
	var dark := id == "umbra"
	if id == "prism":
		c = Color.from_hsv(fmod(_time * 0.07, 1.0), 0.85, 1.0)
	elif id == "custom":
		c = Color.from_hsv(hue, 0.85, 1.0)
		core = Color(1, 1, 1).lerp(c, 0.18)
	if force or c != rig.color or id == "prism":
		rig.set_look(c, core, dark, id == "rift")
		var gm: StandardMaterial3D = mats["glow"]
		gm.albedo_color = c
		gm.emission = c
		gm.emission_energy_multiplier = 2.5 if not dark else 1.6

# --- ui ------------------------------------------------------------------------------------------

func _sbox(col: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, radius: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.border_color = border
	s.set_border_width_all(bw)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 17
	t.set_stylebox("normal", "Button", _sbox(Color(0.13, 0.15, 0.2, 0.96), Color(0.28, 0.32, 0.42), 1))
	t.set_stylebox("hover", "Button", _sbox(Color(0.17, 0.2, 0.27, 0.96), Color(0.4, 0.5, 0.65), 1))
	t.set_stylebox("pressed", "Button", _sbox(Color(0.10, 0.28, 0.4, 0.98), Color(0.35, 0.85, 1.0), 2))
	t.set_stylebox("hover_pressed", "Button", _sbox(Color(0.12, 0.31, 0.44, 0.98), Color(0.45, 0.9, 1.0), 2))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("disabled", "Button", _sbox(Color(0.1, 0.1, 0.12, 0.8)))
	t.set_color("font_color", "Button", Color(0.86, 0.9, 0.97))
	t.set_color("font_pressed_color", "Button", Color(1, 1, 1))
	t.set_color("font_hover_pressed_color", "Button", Color(1, 1, 1))
	t.set_stylebox("panel", "PanelContainer", _sbox(Color(0.05, 0.06, 0.09, 0.93), Color(0.2, 0.25, 0.35), 1, 14))
	t.set_constant("separation", "VBoxContainer", 6)
	t.set_constant("h_separation", "HBoxContainer", 6)
	t.set_constant("h_separation", "HFlowContainer", 6)
	t.set_constant("v_separation", "HFlowContainer", 6)
	t.set_constant("h_separation", "GridContainer", 6)
	t.set_constant("v_separation", "GridContainer", 6)
	return t

func _setup_scale() -> void:
	var sc := 1.0
	if OS.has_feature("web") or DisplayServer.is_touchscreen_available():
		sc = clampf(DisplayServer.screen_get_scale(), 1.0, 4.0)
	ui_scale = sc
	get_window().content_scale_factor = sc

func _logical_size() -> Vector2:
	if force_size != Vector2.ZERO:
		return force_size
	return Vector2(get_window().size) / maxf(ui_scale, 0.01)

func _mk_btn(text: String, toggle: bool = false, min_w: float = 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = toggle
	b.custom_minimum_size = Vector2(min_w, 46)
	b.focus_mode = Control.FOCUS_NONE
	return b

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_setup_scale()
	_root = Control.new()
	_root.theme = _make_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_root)
	get_viewport().size_changed.connect(_layout)
	_topbar = HFlowContainer.new()
	_topbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_topbar)
	var title := Label.new()
	title.text = "HILT FORGE"
	title.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
	title.add_theme_font_size_override("font_size", 20)
	title.custom_minimum_size = Vector2(110, 46)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_topbar.add_child(title)
	_ignite_btn = _mk_btn("Retract", false, 84)
	_ignite_btn.pressed.connect(_toggle_ignite)
	_topbar.add_child(_ignite_btn)
	var swing_b := _mk_btn("Swing", true, 70)
	swing_b.button_pressed = swing
	swing_b.toggled.connect(func(on: bool) -> void: swing = on)
	_topbar.add_child(swing_b)
	var spin_b := _mk_btn("Spin", true, 62)
	spin_b.button_pressed = spin
	spin_b.toggled.connect(func(on: bool) -> void: spin = on)
	_topbar.add_child(spin_b)
	var snd_b := _mk_btn("Sound", true, 76)
	snd_b.button_pressed = sound_on
	snd_b.toggled.connect(func(on: bool) -> void: sound_on = on)
	_topbar.add_child(snd_b)
	var rnd := _mk_btn("Random", false, 84)
	rnd.pressed.connect(_randomize)
	_topbar.add_child(rnd)
	_sheet = PanelContainer.new()
	_root.add_child(_sheet)
	var v := VBoxContainer.new()
	_sheet.add_child(v)
	var tab_scroll := ScrollContainer.new()
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tab_scroll.custom_minimum_size.y = 56
	v.add_child(tab_scroll)
	_tabs_box = HBoxContainer.new()
	tab_scroll.add_child(_tabs_box)
	var group := ButtonGroup.new()
	var names: Array = SaberParts.SLOTS.duplicate()
	names.append("finish")
	names.append("tune")
	for n in names:
		var label: String = SaberParts.SLOT_LABEL.get(n, String(n).capitalize())
		var b := _mk_btn(label, true, 84)
		b.button_group = group
		b.pressed.connect(_tab_pressed.bind(n))
		_tabs_box.add_child(b)
		_tab_buttons[n] = b
	_desc = Label.new()
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.add_theme_color_override("font_color", Color(0.65, 0.72, 0.85))
	_desc.add_theme_font_size_override("font_size", 15)
	_desc.custom_minimum_size.y = 40
	v.add_child(_desc)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_content)
	_show_tab(_tab)

func _tab_pressed(tab: String) -> void:
	_show_tab(tab)
	if SaberParts.SLOTS.has(tab) and tab != "blade":
		_focus_slot(tab)
	elif tab == "blade" or tab == "crystal":
		_frame_glide()

func _frame_glide() -> void:
	var vs := _logical_size()
	var tan_h := tan(deg_to_rad(cam.fov * 0.5))
	var d := clampf((_span * 0.5 * 1.18) / tan_h * (vs.y / maxf(_free_rect.size.y, 120.0)), 0.6, 7.0)
	_aim(Vector3(0, (_bbox_y.x + _bbox_y.y) * 0.5, 0), d)

func _layout() -> void:
	if _sheet == null:
		return
	var vs := _logical_size()
	var landscape := vs.x > vs.y * 1.15
	var tb_h := 52.0
	if landscape:
		var sw := clampf(vs.x * 0.3, 340.0, 440.0)
		_sheet.position = Vector2(vs.x - sw - 8.0, 8.0)
		_sheet.size = Vector2(sw, vs.y - 16.0)
		_topbar.position = Vector2(10, 8)
		_topbar.size = Vector2(vs.x - sw - 28.0, tb_h)
		_free_rect = Rect2(0, tb_h + 8.0, vs.x - sw - 16.0, vs.y - tb_h - 8.0)
	else:
		var sh := clampf(vs.y * 0.42, 250.0, 520.0)
		_sheet.position = Vector2(6.0, vs.y - sh - 6.0)
		_sheet.size = Vector2(vs.x - 12.0, sh)
		_topbar.position = Vector2(8, 6)
		_topbar.size = Vector2(vs.x - 16.0, tb_h * 2.0)
		var top := tb_h * (2.0 if vs.x < 520.0 else 1.0) + 6.0
		_free_rect = Rect2(0, top, vs.x, vs.y - sh - 6.0 - top)
	_frame()

func _opts_columns() -> int:
	var w := _sheet.size.x - 40.0
	return maxi(2, int(w / 150.0))

func _show_tab(tab: String) -> void:
	_tab = tab
	for k in _tab_buttons:
		(_tab_buttons[k] as Button).set_pressed_no_signal(k == tab)
	for c in _content.get_children():
		c.queue_free()
		_content.remove_child(c)
	_desc.text = ""
	if SaberParts.SLOTS.has(tab):
		_fill_slot_tab(tab)
	elif tab == "finish":
		_fill_finish_tab()
	else:
		_fill_tune_tab()

func _fill_slot_tab(slot: String) -> void:
	if slot == "pommel" and sel["blade"] == "double":
		_desc.text = "A double-ended blade turns the pommel into a second emitter, so there is nothing to pick here."
		return
	var d0 := SaberParts.find(slot, sel[slot])
	_desc.text = "%s: %s" % [d0["name"], d0["desc"]]
	if slot == "guard" and sel["blade"] == "cross" and (sel["guard"] == "none" or sel["guard"] == "ring" or sel["guard"] == "disc"):
		_desc.text += "\nTip: the Crossguard blade uses guard mounts. Pick Crossbar, Wings or Prongs."
	var grid := GridContainer.new()
	grid.columns = _opts_columns()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(grid)
	var group := ButtonGroup.new()
	for d in SaberParts.CATALOG[slot]:
		var b := _mk_btn(d["name"], true)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.button_group = group
		b.set_pressed_no_signal(d["id"] == sel[slot])
		if slot == "crystal":
			b.icon = _swatch(SaberParts.CRYSTALS[d["id"]][0] if d["id"] != "prism" else Color.from_hsv(0.8, 0.8, 1.0))
		b.pressed.connect(_pick_option.bind(slot, d["id"]))
		grid.add_child(b)

func _pick_option(slot: String, id: String) -> void:
	sel[slot] = id
	var d := SaberParts.find(slot, id)
	_desc.text = "%s: %s" % [d["name"], d["desc"]]
	if slot == "guard" and sel["blade"] == "cross" and (id == "none" or id == "ring" or id == "disc"):
		_desc.text += "\nTip: the Crossguard blade uses guard mounts. Pick Crossbar, Wings or Prongs."
	_rebuild_hilt()
	if slot == "blade" and (id == "double" or _tab == "pommel"):
		_show_tab(_tab)

func _swatch(c: Color) -> ImageTexture:
	var img := Image.create(22, 22, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return ImageTexture.create_from_image(img)

func _fill_finish_tab() -> void:
	_desc.text = "Body finish colours the main metalwork. Trim finish colours collars, bands and accents."
	for which in ["body", "trim"]:
		var lab := Label.new()
		lab.text = "Body finish" if which == "body" else "Trim finish"
		lab.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
		_content.add_child(lab)
		var grid := GridContainer.new()
		grid.columns = _opts_columns()
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content.add_child(grid)
		var group := ButtonGroup.new()
		for f in SaberParts.FINISHES:
			var b := _mk_btn(f["name"], true)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.button_group = group
			b.icon = _swatch(f["c"])
			b.set_pressed_no_signal(f["id"] == (body_finish if which == "body" else trim_finish))
			b.pressed.connect(_pick_finish.bind(which, f["id"]))
			grid.add_child(b)

func _pick_finish(which: String, id: String) -> void:
	if which == "body":
		body_finish = id
	else:
		trim_finish = id
	_rebuild_hilt()

func _fill_tune_tab() -> void:
	_desc.text = "Custom colour only shows when the Custom crystal is selected."
	_add_slider("Custom colour", hue, 0.0, 1.0, func(v: float) -> void:
		hue = v
		if sel["crystal"] != "custom":
			sel["crystal"] = "custom"
			_save()
		_color_update(true))
	_add_slider("Glow", glow_v, 0.4, 1.8, func(v: float) -> void:
		glow_v = v
		rig.set_glow(v)
		_save())
	_add_slider("Blade length", len_v, 0.5, 1.5, func(v: float) -> void:
		len_v = v
		rig.set_length_scale(v)
		_update_blade_bodies()
		_save())
	_add_slider("Volume", vol, 0.0, 1.0, func(v: float) -> void:
		vol = v
		_save())

func _add_slider(label: String, val: float, lo: float, hi: float, cb: Callable) -> void:
	var l := Label.new()
	l.text = label
	_content.add_child(l)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.01
	s.value = val
	s.custom_minimum_size = Vector2(0, 38)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(cb)
	_content.add_child(s)

func _toggle_ignite() -> void:
	ignited = not ignited
	ext_t = ext_t  # animates toward the target in _process
	_ignite_btn.text = "Retract" if ignited else "Ignite"
	_play_fx("ignite" if ignited else "retract")

func _randomize() -> void:
	for slot in SaberParts.SLOTS:
		var arr: Array = SaberParts.CATALOG[slot]
		var d: Dictionary = arr[randi() % arr.size()]
		while slot == "crystal" and d["id"] == "custom":
			d = arr[randi() % arr.size()]
		sel[slot] = d["id"]
	if sel["blade"] == "cross" and sel["guard"] == "none":
		sel["guard"] = "crossbar"
	body_finish = SaberParts.FINISHES[randi() % SaberParts.FINISHES.size()]["id"]
	trim_finish = SaberParts.FINISHES[randi() % SaberParts.FINISHES.size()]["id"]
	if not ignited:
		_toggle_ignite()
	_rebuild_hilt()
	_show_tab(_tab)
	_play_fx("ignite")

# --- camera and input -----------------------------------------------------------------------------

var _goal_target := Vector3.ZERO
var _goal_dist := 2.4
var _cam_goal_set := false

func _frame() -> void:
	if cam == null or _free_rect.size == Vector2.ZERO:
		return
	var vs := _logical_size()
	var tan_h := tan(deg_to_rad(cam.fov * 0.5))
	var avail_h := maxf(_free_rect.size.y, 120.0)
	var d := clampf((_span * 0.5 * 1.18) / tan_h * (vs.y / avail_h), 0.6, 7.0)
	_aim(Vector3(0, (_bbox_y.x + _bbox_y.y) * 0.5, 0), d, true)

## Move the camera so `center` (pivot space) sits in the middle of the area not covered by the UI.
func _aim(center: Vector3, d: float, instant: bool = false) -> void:
	var vs := _logical_size()
	var per_px := 2.0 * d * tan(deg_to_rad(cam.fov * 0.5)) / maxf(vs.y, 1.0)
	var c := _free_rect.get_center()
	var yr := deg_to_rad(yaw)
	var right := Vector3(cos(yr), 0, -sin(yr))
	_goal_target = center - right * (c.x - vs.x * 0.5) * per_px - Vector3.UP * (vs.y * 0.5 - c.y) * per_px
	_goal_dist = d
	_cam_goal_set = true
	if instant:
		cam_target = _goal_target
		dist = d
		_cam_goal_set = false

func _focus_slot(slot: String) -> void:
	if not _bodies.has(slot):
		return
	var b: Node3D = _bodies[slot]
	var local := pivot.to_local(b.global_position)
	var vs := _logical_size()
	var d := clampf(0.5 * (vs.y / maxf(_free_rect.size.y, 120.0)), 0.35, 1.5)
	if slot == "guard":
		d *= 1.3
	_aim(local, d)

func _over_ui(pos: Vector2) -> bool:
	if _sheet != null and _sheet.get_global_rect().has_point(pos):
		return true
	if _topbar != null:
		for c in _topbar.get_children():
			if (c as Control).get_global_rect().has_point(pos):
				return true
	return false

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var idx: int = ev.index
		if ev.pressed:
			if _over_ui(ev.position):
				_ui_fingers[idx] = true
				return
			_touches[idx] = ev.position
			_tap[idx] = {"pos": ev.position, "t": Time.get_ticks_msec(), "moved": false}
			_orbit_vel = Vector2.ZERO
			spin = false
			_cam_goal_set = false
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
				_orbit_vel = Vector2.ZERO
			_touches.erase(idx)
			_tap.erase(idx)
			if _touches.size() == 1:
				for k in _tap:
					_tap[k]["moved"] = true
	elif ev is InputEventScreenDrag:
		var idx2: int = ev.index
		if _ui_fingers.has(idx2) or not _touches.has(idx2):
			return
		var prev := {}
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
			pitch = clampf(pitch + rel.y, -80.0, 80.0)
			var dt := maxf(0.008, float(now - _last_drag_ms) / 1000.0)
			_orbit_vel = _orbit_vel.lerp(Vector2(-rel.x, rel.y) / dt, 0.5).limit_length(400.0)
		elif _touches.size() >= 2:
			var ks := _touches.keys()
			var a0: Vector2 = prev[ks[0]]
			var a1: Vector2 = prev[ks[1]]
			var b0: Vector2 = _touches[ks[0]]
			var b1: Vector2 = _touches[ks[1]]
			var d0 := a0.distance_to(a1)
			var d1 := b0.distance_to(b1)
			if d0 > 8.0 and d1 > 8.0:
				dist = clampf(dist * d0 / d1, 0.5, 7.0)
			var mid_rel := ((b0 + b1) - (a0 + a1)) * 0.5
			var per_px := 2.0 * dist * tan(deg_to_rad(cam.fov * 0.5)) / maxf(_logical_size().y, 1.0)
			cam_target += (-cam.global_transform.basis.x * mid_rel.x + cam.global_transform.basis.y * mid_rel.y) * per_px
			_orbit_vel = Vector2.ZERO
		_last_drag_ms = now

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion or ev is InputEventMouseButton:
		if ev.device == InputEvent.DEVICE_ID_EMULATION:
			return
	if ev is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if (ev.position - _mouse_down_pos).length() > TAP_SLOP:
				_mouse_dragged = true
			yaw -= ev.relative.x * 0.35
			pitch = clampf(pitch + ev.relative.y * 0.35, -80.0, 80.0)
			spin = false
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
			cam_target += (-cam.global_transform.basis.x * ev.relative.x + cam.global_transform.basis.y * ev.relative.y) * dist * 0.0014
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_mouse_down_pos = ev.position
				_mouse_dragged = false
			elif not _mouse_dragged:
				_on_tap(ev.position)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(0.5, dist * 0.9)
		elif ev.pressed and ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(7.0, dist * 1.1)
	elif ev is InputEventKey and ev.pressed:
		if ev.keycode == KEY_F:
			_frame()
		elif ev.keycode == KEY_SPACE:
			_toggle_ignite()

func _on_tap(pos: Vector2) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap_ms < 320 and pos.distance_to(_last_tap_pos) < 40.0:
		_last_tap_ms = 0
		_frame()
		return
	_last_tap_ms = now
	_last_tap_pos = pos
	var hit := _pick(pos)
	if hit.is_empty():
		return
	var slot: String = hit["slot"]
	if slot == "blade":
		if ignited:
			_clash(hit["pos"])
	elif slot == "pommel" and sel["blade"] == "double":
		pass
	_show_tab(slot)
	_flash_slot(slot)
	if slot != "blade":
		_focus_slot(slot)

func _pick(pos: Vector2) -> Dictionary:
	# small parts first: a generous finger radius around the switch window and crystal window
	var best := ""
	var best_d := 34.0
	for slot in ["switch", "crystal"]:
		if not _bodies.has(slot):
			continue
		var wp: Vector3 = (_bodies[slot] as Node3D).global_position
		if cam.is_position_behind(wp):
			continue
		var d := cam.unproject_position(wp).distance_to(pos)
		if d < best_d:
			best_d = d
			best = slot
	if best != "":
		return {"slot": best, "pos": (_bodies[best] as Node3D).global_position}
	var from := cam.project_ray_origin(pos)
	var to := from + cam.project_ray_normal(pos) * 20.0
	var q := PhysicsRayQueryParameters3D.create(from, to)
	var r := get_world_3d().direct_space_state.intersect_ray(q)
	if not r.is_empty():
		var col: Node = r["collider"]
		if col.has_meta("slot"):
			return {"slot": col.get_meta("slot"), "pos": r["position"]}
	# otherwise the nearest part centre within a finger
	best_d = 52.0
	for slot in _bodies:
		var wp2: Vector3 = (_bodies[slot] as Node3D).global_position
		if cam.is_position_behind(wp2):
			continue
		var d2 := cam.unproject_position(wp2).distance_to(pos)
		if d2 < best_d:
			best_d = d2
			best = slot
	if best != "":
		return {"slot": best, "pos": (_bodies[best] as Node3D).global_position}
	return {}

func _flash_slot(slot: String) -> void:
	var node: Node3D = null
	if slot == "blade":
		return
	if info["parts"].has(slot):
		node = info["parts"][slot]
	if node == null:
		return
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	fm.albedo_color = Color(0.2, 0.55, 0.75, 0.55)
	for mi in _meshes_of(node):
		mi.material_overlay = fm
	var tw := create_tween()
	tw.tween_property(fm, "albedo_color:a", 0.0, 0.7)
	tw.finished.connect(func() -> void:
		for mi in _meshes_of(node):
			if is_instance_valid(mi):
				mi.material_overlay = null)

func _meshes_of(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes_of(c))
	return out

func _clash(wpos: Vector3) -> void:
	_clash_t = 0.25
	_play_fx("clash", -2.0)
	var p := CPUParticles3D.new()
	p.emitting = true
	p.one_shot = true
	p.amount = 56
	p.lifetime = 0.55
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 3.4
	p.gravity = Vector3(0, -4.5, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var qm := QuadMesh.new()
	qm.size = Vector2(0.011, 0.011)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	qm.material = m
	p.mesh = qm
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.95, 0.8, 1.0))
	g.set_color(1, rig.color * Color(1, 1, 1, 0))
	p.color_ramp = g
	add_child(p)
	p.global_position = wpos
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)

# --- per frame ------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_time += delta
	if spin:
		yaw += delta * 12.0
	if _cam_goal_set:
		var k := clampf(delta * 6.0, 0.0, 1.0)
		cam_target = cam_target.lerp(_goal_target, k)
		dist = lerpf(dist, _goal_dist, k)
		if cam_target.distance_to(_goal_target) < 0.002 and absf(dist - _goal_dist) < 0.004:
			_cam_goal_set = false
	if _touches.is_empty() and _orbit_vel.length() > 2.0:
		yaw += _orbit_vel.x * delta
		pitch = clampf(pitch + _orbit_vel.y * delta, -80.0, 80.0)
		_orbit_vel *= exp(-delta * 4.5)
	# ignite / retract
	var target := 1.0 if ignited else 0.0
	ext_t = move_toward(ext_t, target, delta / 0.5)
	var e := _smooth(ext_t)
	rig.set_extension(e)
	_update_blade_bodies()
	# swing
	if swing:
		_swing_t += delta
		pivot.rotation = Vector3(sin(_swing_t * 1.9) * 0.75, sin(_swing_t * 0.7) * 0.5, sin(_swing_t * 1.3) * 1.0)
	else:
		pivot.rotation = pivot.rotation.lerp(Vector3.ZERO, clampf(delta * 6.0, 0.0, 1.0))
	var angv := (pivot.rotation - _prev_rot).length() / maxf(delta, 0.0001)
	_prev_rot = pivot.rotation
	_swing_speed = lerpf(_swing_speed, angv, clampf(delta * 8.0, 0.0, 1.0))
	_clash_t = maxf(0.0, _clash_t - delta)
	rig.boost = _clash_t * 18.0
	_color_update()
	# hum
	var hum_lin := vol * e * (0.55 + clampf(_swing_speed * 0.06, 0.0, 0.5)) * (1.0 if sound_on else 0.0)
	hum_p.volume_db = linear_to_db(maxf(hum_lin, 0.0001))
	hum_p.pitch_scale = 1.0 + clampf(_swing_speed * 0.07, 0.0, 0.6) - _clash_t * 0.4
	if not hum_p.playing:
		hum_p.play()
	# camera
	var yr := deg_to_rad(yaw)
	var pr := deg_to_rad(pitch)
	cam.position = cam_target + Vector3(sin(yr) * cos(pr), sin(pr), cos(yr) * cos(pr)) * dist
	cam.look_at(cam_target, Vector3.UP)
	_frames += 1
	if _shot_path != "" and _frames > 30:
		RenderingServer.frame_post_draw.connect(_save_shot, CONNECT_ONE_SHOT)
		set_process(false)

func _save_shot() -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(_shot_path)
	get_tree().quit()
