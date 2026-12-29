class_name PartCards
extends RefCounted
## How the picker's cells look: part cards, slot tiles and filter chips.

const OK := 0
const WARN := 1
const BLOCKED := 2

const CARD := Color(0.17, 0.185, 0.21)
const CYAN := Color(0.25, 0.85, 1.0)
const YELLOW := Color(1.0, 0.78, 0.28)
const RED := Color(0.95, 0.42, 0.40)

static var _para := {}
static var _boxes := {}

static func _box(fill: Color, border := Color.TRANSPARENT, bw := 0, radius := 8) -> StyleBoxFlat:
	var key := [fill, border, bw, radius]
	if not _boxes.has(key):
		var s := StyleBoxFlat.new()
		s.bg_color = fill
		s.border_color = border
		s.set_border_width_all(bw)
		s.set_corner_radius_all(radius)
		s.anti_aliasing = true
		_boxes[key] = s
	return _boxes[key]

static func _text(ci: CanvasItem, text: String, pos: Vector2, width: float, font_size: int, color: Color, lines := 1, centre := false) -> void:
	var key := [text, int(width), font_size, lines, centre]
	if not _para.has(key):
		if _para.size() > 600:
			_para.clear()
		var p := TextParagraph.new()
		p.width = width
		p.max_lines_visible = lines
		p.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		p.alignment = HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT
		p.add_string(text, ThemeDB.fallback_font, font_size)
		_para[key] = p
	_para[key].draw(ci.get_canvas_item(), pos, color)

## Part card: picture, key number, name, and a sign when it will not fit (red) or comes with a warning (yellow).
static func part(c: Control, id: String, title: String, number: String, state: int, current: bool) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), r)
	var ph := c.size.y - 40.0
	var pic := Rect2(4, 4, c.size.x - 8, ph - 4)
	PartPicture.draw(c, id, pic, 0.42 if state == BLOCKED else 1.0)
	if number != "":
		_mark(c, pic, number)
	var at := pic.position + Vector2(12, 12)
	if state == BLOCKED:
		_no_sign(c, at)
	elif state == WARN:
		c.draw_circle(at, 9, YELLOW, true, -1.0, true)
		c.draw_line(at + Vector2(0, -5), at + Vector2(0, 1.5), Color.BLACK, 2.2)
		c.draw_circle(at + Vector2(0, 4.8), 1.4, Color.BLACK)
	var house: String = PartDB.get_part(id).get("maker", "")
	if house != "":                         # a stripe in the maker's colour under the picture
		c.draw_rect(Rect2(6, ph - 1, c.size.x - 12, 2.5), Color(PartDB.makers[house]["color"], 0.35 if state == BLOCKED else 0.95))
	_text(c, title, Vector2(6, ph + 3), c.size.x - 12, 13, Color(0.55, 0.57, 0.6) if state == BLOCKED else Color(0.94, 0.95, 0.97), 2)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

## Card of a saved build, with the photo taken when it was saved.
static func build(c: Control, photo: Texture2D, title: String, mark: String, current: bool) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), r)
	var pic := Rect2(4, 4, c.size.x - 8, c.size.y - 44.0)
	c.draw_rect(pic, PartPicture.BG_MODEL)
	if photo != null:
		var k := minf(pic.size.x / photo.get_width(), pic.size.y / photo.get_height())
		var size := photo.get_size() * k
		c.draw_texture_rect(photo, Rect2(pic.get_center() - size * 0.5, size), false)
	_mark(c, pic, mark)
	_text(c, title, Vector2(6, c.size.y - 37.0), c.size.x - 12, 13, Color(0.94, 0.95, 0.97), 2)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

static func _mark(c: Control, pic: Rect2, text: String) -> void:
	var w := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	c.draw_rect(Rect2(pic.position.x, pic.end.y - 16, w + 8, 16), Color(0.05, 0.06, 0.08, 0.8))
	c.draw_string(ThemeDB.fallback_font, Vector2(pic.position.x + 4, pic.end.y - 4), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.9, 0.95, 1.0))

# ---------------------------------------------------------------- rounds

const BRASS := Color(0.80, 0.62, 0.27)
## Shape of a round by family: [length, width, neck width (share of the case), case share of the length, tip roundness]
const _ROUND := {"rim": [0.42, 0.10, 1.0, 0.62, 0.9], "pistol": [0.50, 0.20, 1.0, 0.62, 0.9], "smg": [0.58, 0.18, 0.8, 0.66, 0.7],
	"inter": [0.80, 0.16, 0.6, 0.66, 0.1], "full": [0.96, 0.20, 0.62, 0.68, 0.1], "mag": [0.86, 0.26, 1.0, 0.70, 0.8],
	"shot": [0.78, 0.30, 1.0, 1.0, 0.0], "special": [0.82, 0.24, 0.8, 0.6, 0.4]}

## A round lying on its side; its tip wears the colour of its load, so that two loads can be told apart.
static func _draw_round(c: Control, area: Rect2, cal: String, load: String, dim := 1.0) -> void:
	var rec: Dictionary = PartDB.calibers.get(cal, {})
	var sh: Array = _ROUND.get(rec.get("caliber_family", ""), _ROUND["inter"])
	var tall := float(rec.get("ballistic", {}).get("mass_g", 5.0))
	var unit := minf(area.size.x * 0.86, area.size.y * 2.4)
	var l: float = unit * sh[0]
	var w: float = unit * sh[1] * clampf(0.9 + tall * 0.012, 0.9, 1.2)
	var at := area.get_center() - Vector2(l, w) * 0.5
	var fade := Color(dim, dim, dim)
	var tip := Color(0.72, 0.45, 0.32) if load == "" else Color.from_hsv(fmod(absf(float(load.hash() % 997)) / 997.0, 1.0), 0.55, 0.85)
	var body: float = l * sh[3]
	if rec.get("caliber_family", "") == "shot":
		var hull := Color(0.70, 0.20, 0.18) if load == "" else tip
		_shaded(c, Rect2(at.x + l * 0.24, at.y, l * 0.76, w), hull * fade)
		_shaded(c, Rect2(at.x, at.y - 1, l * 0.26, w + 2), BRASS * fade)
		return
	var neck: float = w * sh[2]
	var mid := at.y + w * 0.5
	# bullet: straight sides, then a nose
	var from := at.x + body
	var pts := PackedVector2Array([Vector2(from - 2, mid - neck * 0.46), Vector2(from + (l - body) * 0.3, mid - neck * 0.46)])
	for k in range(1, 12):
		var f := k / 11.0
		var y := (1.0 - f) if sh[4] < 0.3 else sqrt(maxf(0.0, 1.0 - f * f))
		y = lerpf(y, sqrt(maxf(0.0, 1.0 - f * f)), 0.45)
		pts.append(Vector2(lerpf(from + (l - body) * 0.3, at.x + l, f), mid - neck * 0.46 * y))
	for k in range(pts.size() - 1, -1, -1):
		if absf(pts[k].y - mid) > 0.2:
			pts.append(Vector2(pts[k].x, 2.0 * mid - pts[k].y))
	c.draw_colored_polygon(pts, tip * fade)
	var brass := BRASS * fade
	if sh[2] < 1.0:
		var b2 := body * 0.74
		c.draw_colored_polygon(PackedVector2Array([Vector2(at.x + b2 - 1, at.y), Vector2(at.x + body * 0.86, mid - neck * 0.5), Vector2(at.x + body, mid - neck * 0.5),
			Vector2(at.x + body, mid + neck * 0.5), Vector2(at.x + body * 0.86, mid + neck * 0.5), Vector2(at.x + b2 - 1, at.y + w)]), brass)
		_shaded(c, Rect2(at.x, at.y, b2, w), brass)
	else:
		_shaded(c, Rect2(at.x, at.y, body, w), brass)
	c.draw_rect(Rect2(at.x + l * 0.035, at.y, maxf(1.5, l * 0.025), w), Color(0.35, 0.26, 0.1) * fade)

static func _shaded(c: Control, r: Rect2, col: Color) -> void:
	c.draw_rect(r, col)
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.18), Vector2(r.size.x, r.size.y * 0.16)), col.lightened(0.35))
	c.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.76), Vector2(r.size.x, r.size.y * 0.24)), col.darkened(0.3))

static func round(c: Control, cal: String, load: String, title: String, mark: String, state: int, current: bool) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), r)
	var pic := Rect2(4, 4, c.size.x - 8, c.size.y - 44.0)
	c.draw_rect(pic, PartPicture.BG_MODEL * (Color(0.42, 0.42, 0.42) if state == BLOCKED else Color.WHITE))
	_draw_round(c, pic, cal, load, 0.42 if state == BLOCKED else 1.0)
	if mark != "":
		_mark(c, pic, mark)
	if state == BLOCKED:
		_no_sign(c, pic.position + Vector2(12, 12))
	_text(c, title, Vector2(6, c.size.y - 37.0), c.size.x - 12, 13, Color(0.55, 0.57, 0.6) if state == BLOCKED else Color(0.94, 0.95, 0.97), 2)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

static func round_tile(c: Control, cal: String, load: String, title: String, current: bool, bad := false) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), r)
	var pic := Rect2(3, 3, c.size.x - 6, c.size.y - 21)
	c.draw_rect(pic, PartPicture.BG_MODEL)
	_draw_round(c, pic, cal, load, 0.42 if bad else 1.0)
	if bad:
		_no_sign(c, pic.position + Vector2(11, 11))
	_text(c, title, Vector2(3, c.size.y - 17), c.size.x - 6, 11, Color(0.86, 0.89, 0.93), 1, true)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

static func round_row(c: Control, cal: String, load: String, title: String, current: bool, depth: int, bad := false) -> void:
	var name: String = "No round fits every part" if bad else PartDB.calibers.get(cal, {}).get("name", cal)
	if load != "":
		name += ", " + String(PartDB.loads[load]["name"])
	slot_row(c, "", title, false, current, depth, name)
	var h := c.size.y - 6.0
	var pic := Rect2(6.0 + minf(depth, 6) * 12.0, 3, h * 1.65, h)
	c.draw_rect(pic, PartPicture.BG_MODEL)
	_draw_round(c, pic, cal, load, 0.42 if bad else 1.0)

static func _no_sign(c: Control, at: Vector2) -> void:
	c.draw_circle(at, 9, Color(0.05, 0.06, 0.08), true, -1.0, true)
	c.draw_arc(at, 6.5, 0, TAU, 20, RED, 2.0, true)
	c.draw_line(at + Vector2(-4.5, 4.5), at + Vector2(4.5, -4.5), RED, 2.0, true)

## Slot tile: what sits in the slot, or a plus sign (amber when the gun needs something there).
static func slot(c: Control, id: String, title: String, required: bool, current: bool) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), r)
	var pic := Rect2(3, 3, c.size.x - 6, c.size.y - 21)
	var ink := Color(0.86, 0.89, 0.93)
	if id != "":
		PartPicture.draw(c, id, pic, 1.0, false)
	else:
		ink = YELLOW if required else Color(0.60, 0.64, 0.70)
		var m := pic.get_center()
		c.draw_line(m - Vector2(8, 0), m + Vector2(8, 0), ink, 2.0)
		c.draw_line(m - Vector2(0, 8), m + Vector2(0, 8), ink, 2.0)
	_text(c, title, Vector2(3, c.size.y - 17), c.size.x - 6, 11, ink, 1, true)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

## One line of the slot list: the picture of what is in the slot, the slot's name, the part's name. Deeper slots sit further in.
static func slot_row(c: Control, id: String, title: String, required: bool, current: bool, depth: int, text := "") -> void:
	var x := 6.0 + minf(depth, 6) * 12.0
	c.draw_style_box(_box(Color(0.12, 0.27, 0.34) if current else CARD), Rect2(x - 6.0, 0, c.size.x - x + 6.0, c.size.y))
	var h := c.size.y - 6.0
	var ink := Color(0.94, 0.95, 0.97)
	var name := "Empty"
	if id != "":
		PartPicture.draw(c, id, Rect2(x, 3, h * 1.65, h), 1.0, false)
		name = PartDB.get_part(id).get("name", "")
	else:
		ink = YELLOW if required else Color(0.60, 0.64, 0.70)
		name = "Needed" if required else "Empty"
	if text != "":
		name = text
		ink = Color(0.94, 0.95, 0.97)
	var tx := x + h * 1.65 + 8.0
	_text(c, title, Vector2(tx, 2), c.size.x - tx - 6.0, 11, Color(0.62, 0.68, 0.74))
	_text(c, name, Vector2(tx, 2.0 + h * 0.42), c.size.x - tx - 6.0, 14 if h > 34 else 13, ink)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), Rect2(x - 6.0, 0, c.size.x - x + 6.0, c.size.y))

static func chip(c: Control, title: String, current: bool, square := false, stripe := Color.TRANSPARENT) -> void:
	c.draw_style_box(_box(Color(0.20, 0.55, 0.68) if current else CARD, Color.TRANSPARENT, 0, 6 if square else 16), Rect2(0, 2, c.size.x, c.size.y - 4))
	if stripe.a > 0.0:                      # the same colour as under the cards
		c.draw_rect(Rect2(14, c.size.y - 7, c.size.x - 28, 2.5), stripe)
	_text(c, title, Vector2(0, c.size.y * 0.5 - 10), c.size.x, 14, Color.WHITE if current else Color(0.82, 0.85, 0.89), 1, true)

static func chip_width(title: String) -> float:
	return ThemeDB.fallback_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 26.0

## The number people compare within a kind of part.
static func key_number(rec: Dictionary) -> String:
	if rec["category"] == "receiver":
		return ""
	for m in rec.get("modifiers", []):
		if m["stat"] == "magazine_size" and m["op"] == "set" and not m.has("state"):
			return "%d round%s" % [int(m["value"]), "" if int(m["value"]) == 1 else "s"]
	var len_mm = rec.get("ammo", {}).get("length_mm")
	if len_mm != null:
		return "%d mm" % int(len_mm)
	return zoom_text(rec.get("optic", {}))

## "4x", "5-25x", or "" for sights that do not magnify. Magnifiers multiply the optic they sit behind: "x3".
static func zoom_text(o: Dictionary) -> String:
	if o.has("zoom_min"):
		return "%s-%sx" % [Words.number(o["zoom_min"]), Words.number(o["zoom_max"])]
	if float(o.get("zoom", 1.0)) > 1.0:
		return "%sx" % Words.number(o["zoom"])
	if o.has("zoom_mult_min"):
		return "x%s-%s" % [Words.number(o["zoom_mult_min"]), Words.number(o["zoom_mult_max"])]
	if float(o.get("zoom_mult", 1.0)) > 1.0:
		return "x%s" % Words.number(o["zoom_mult"])
	return ""

const _FAMILY_NAMES := {
	"opt_backup_and_flip_up_iron_sights": "Backup irons", "opt_close_range_variable_optics": "Close variables",
	"opt_field_variable_scopes": "Field scopes", "opt_fixed_power_scopes": "Fixed scopes", "opt_front_iron_sights": "Front irons",
	"opt_long_range_scopes": "Long-range scopes", "opt_night_vision_optics": "Night vision", "opt_rear_iron_sights": "Rear irons",
	"opt_red_dot_and_reflex_sights": "Red dots", "opt_smart_and_digital_optics": "Smart optics", "opt_thermal_optics": "Thermal",
	"mnt_mounts_risers_and_extenders": "Mounts", "ext_mounts_risers_and_extenders": "Mounts", "ext_rail_extenders": "Rail extenders",
	"brl_barrel_profiles_and_special_types": "Special", "brl_caliber_family_and_exotic_barrels": "Caliber special",
	"brl_extenders_fire_units_and_multi_caliber_modul": "Multi-caliber", "brl_pistol_barrels": "Pistol",
	"brl_rifle_barrels_by_role": "Rifle", "brl_shotgun_barrels": "Shotgun",
	"mag_double_stack_and_dual_feed_box_magazines": "Double-stack", "mag_single_stack_box_magazines": "Single-stack",
	"mag_drum_and_pan_magazines": "Drums and pans", "mag_helical_and_spiral_magazines": "Helical",
	"mag_well_adapters_and_multi_caliber_feeds": "Adapters", "ext_couplers_and_multi_mag_systems": "Couplers",
	"mag_auxiliary_fire_unit_feeds": "Second-unit feeds", "mag_belt_and_box_feeds": "Belts",
	"mag_internal_and_fixed_magazines": "Internal", "mag_stripper_clips_en_bloc_and_chargers": "Clips", "mag_tube_magazines": "Tubes",
	"mz_bayonets_and_muzzle_end_attachments": "Bayonets", "mz_hybrids_and_utility_muzzle_devices": "Hybrids",
	"mz_muzzle_brakes": "Brakes", "ext_thread_adapters_and_mounts": "Adapters", "mz_thread_adapters_and_mounts": "Adapters",
	"ext_extenders_fire_units_and_multi_caliber_modul": "Extenders",
	"trg_a_single_stage_triggers": "Single-stage", "ext_a_single_stage_triggers": "Single-stage", "trg_b_two_stage_triggers": "Two-stage",
	"trg_c_match_triggers": "Match", "trg_d_burst_and_mode_groups": "Burst", "trg_e_rhythm_and_combo_triggers": "Rhythm",
	"acc_novelty_slot_attachments_non_realistic_game_": "Novelty", "acc_optic_add_ons": "Optic add-ons",
	"acc_sleeves_covers_and_tethers": "Sleeves and covers", "lsr_aim_lasers": "Lasers",
	"lsr_light_laser_combos_and_novelty_beams": "Light and laser", "lgt_light_laser_combos_and_novelty_beams": "Light and laser",
}

## Short name of a part's family for the filter chips; "" for hand-made parts, which have a chip of their own.
static func family_label(rec: Dictionary) -> String:
	if rec["category"] == "receiver":
		return {"smg": "SMG", "dmr": "DMR"}.get(rec.get("class", ""), String(rec.get("class", "")).capitalize())
	var f: String = rec.get("part_family", "")
	if _FAMILY_NAMES.has(f):
		return _FAMILY_NAMES[f]
	if f == "" or not String(rec["id"]).begins_with(f.get_slice("_", 0) + "_") and not f.begins_with("ext_"):   # hand-made families are named after the maker
		return ""
	var words := f.split("_", false)
	words.remove_at(0)
	if words.size() > 1 and words[0].length() == 1:
		words.remove_at(0)
	while words.size() > 1 and (words[-1].length() <= 3 or words[-1] in ["grip", "front"]):
		words.remove_at(words.size() - 1)
	return " ".join(words).capitalize().to_lower().replace("_", " ").substr(0, 1).to_upper() + " ".join(words).substr(1)

const _SLOT_NAMES := {"pin": "Firing pin", "feed": "Feed", "magwell": "Mag well", "acc": "Add-on", "opt_acc": "Optic add-on",
	"piggy": "Piggyback", "sight_rear": "Rear sight", "sight_front": "Front sight", "optic_cut": "Optic cut",
	"trigger_group": "Trigger", "charging_handle": "Charge handle", "bolt_release": "Bolt release", "rail_side_l": "Left rail",
	"rail_side_r": "Right rail", "rail_under": "Under rail", "rail_top": "Top rail", "aux": "Aux", "module": "Module"}

static func slot_label(key: String) -> String:
	var base := key.get_slice("#", 0)
	var n := key.get_slice("#", 1) if key.contains("#") else ""
	if base.begins_with("unit_") and base.length() == 6:         # the barrels of a frame: unit_a, unit_b...
		return "Barrel set " + base.right(1).to_upper()
	if base.begins_with("fu_"):
		return "Fire unit " + base.get_slice("_", base.get_slice_count("_") - 1)
	if not _SLOT_NAMES.has(base) and base.get_slice_count("_") > 1 and base.get_slice("_", base.get_slice_count("_") - 1).is_valid_int():
		n = base.get_slice("_", base.get_slice_count("_") - 1)
		base = base.trim_suffix("_" + n)
	var t: String = _SLOT_NAMES.get(base, base.replace("_", " ").capitalize())
	if not _SLOT_NAMES.has(base):
		t = t.substr(0, 1) + t.substr(1).to_lower()
	return t + (" " + n if n != "" else "")
