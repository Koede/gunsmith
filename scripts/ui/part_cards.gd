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
		var w := ThemeDB.fallback_font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		c.draw_rect(Rect2(pic.position.x, pic.end.y - 16, w + 8, 16), Color(0.05, 0.06, 0.08, 0.8))
		c.draw_string(ThemeDB.fallback_font, Vector2(pic.position.x + 4, pic.end.y - 4), number, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.9, 0.95, 1.0))
	var at := pic.position + Vector2(12, 12)
	if state == BLOCKED:
		c.draw_circle(at, 9, Color(0.05, 0.06, 0.08), true, -1.0, true)
		c.draw_arc(at, 6.5, 0, TAU, 20, RED, 2.0, true)
		c.draw_line(at + Vector2(-4.5, 4.5), at + Vector2(4.5, -4.5), RED, 2.0, true)
	elif state == WARN:
		c.draw_circle(at, 9, YELLOW, true, -1.0, true)
		c.draw_line(at + Vector2(0, -5), at + Vector2(0, 1.5), Color.BLACK, 2.2)
		c.draw_circle(at + Vector2(0, 4.8), 1.4, Color.BLACK)
	_text(c, title, Vector2(6, ph + 3), c.size.x - 12, 13, Color(0.55, 0.57, 0.6) if state == BLOCKED else Color(0.94, 0.95, 0.97), 2)
	if current:
		c.draw_style_box(_box(Color.TRANSPARENT, CYAN, 2), r)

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

static func chip(c: Control, title: String, current: bool) -> void:
	c.draw_style_box(_box(Color(0.20, 0.55, 0.68) if current else CARD, Color.TRANSPARENT, 0, 16), Rect2(0, 2, c.size.x, c.size.y - 4))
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
	var z = rec.get("optic", {}).get("zoom")
	if z is Array and not z.is_empty():
		return "%s-%sx" % [String.num(z[0], 1).trim_suffix(".0"), String.num(z[z.size() - 1], 1).trim_suffix(".0")]
	if z is float and z > 1.0:
		return "%sx" % String.num(z, 1).trim_suffix(".0")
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
	if base.begins_with("fu_"):
		return "Fire unit " + base.get_slice("_", base.get_slice_count("_") - 1)
	if not _SLOT_NAMES.has(base) and base.get_slice_count("_") > 1 and base.get_slice("_", base.get_slice_count("_") - 1).is_valid_int():
		n = base.get_slice("_", base.get_slice_count("_") - 1)
		base = base.trim_suffix("_" + n)
	var t: String = _SLOT_NAMES.get(base, base.replace("_", " ").capitalize())
	if not _SLOT_NAMES.has(base):
		t = t.substr(0, 1) + t.substr(1).to_lower()
	return t + (" " + n if n != "" else "")

const _TAG_WORDS := {
	"belt_cover": "a belt cover", "top_cover": "a top cover", "tube_under": "a tube under the barrel", "tube_side": "a side tube",
	"tube_stock": "a tube in the stock", "clip_bridge": "a clip guide", "optic_unity": "a red dot or 1x optic",
	"stock_mount": "a stock mount", "buf_tube": "a buffer tube", "bipod_ready": "a bipod mount", "precision": "a precision receiver",
	"mounted": "a mounted gun", "hammer_fired": "a hammer", "heat_gauge": "a heat gauge", "rail_fwd": "a forward rail",
	"heavy_bullet": "a heavy bullet load", "mag_rail_slot": "a rail on the magazine", "rk_scope": "a scope", "rk_long": "a long-range scope",
	"rk_closevar": "a close-range variable optic", "rk_dot": "a red dot", "rk_thermal": "a thermal optic",
	"cat:safety": "a safety", "cat:trigger_group": "a trigger group", "cat:stock": "a stock", "feed:enbloc": "a clip feed",
	"feed:internal": "an internal magazine", "feed:break": "a break action", "feed:cluster": "a barrel cluster",
	"fam:rim": "rimfire ammo", "fam:inter": "rifle ammo", "fam:full": "full-power ammo", "fam:shot": "shotgun ammo",
	"fam:pistol": "pistol ammo", "fam:mag": "magnum ammo", "layout:bullpup": "a bullpup layout",
	"mode:auto": "full auto", "mode:semi": "semi auto", "mode:burst": "a burst mode",
}
const _SCOPE_WORDS := {"host": "on the part it goes on", "build": "on this gun", "fire_unit": "in this fire unit", "ancestors": "behind it", "self": ""}

## The validator speaks in tags ("Needs cycle:lever (host)"); say it in words.
static func plain_reason(text: String) -> String:
	var re := RegEx.create_from_string("^(\\w+) ([\\w:]+) \\((\\w+)\\)$")
	var m := re.search(text)
	if m == null or not _SCOPE_WORDS.has(m.get_string(3)):
		return text
	var tag := m.get_string(2)
	var what: String = _TAG_WORDS.get(tag, "")
	if what == "":
		var v := tag.get_slice(":", 1) if tag.contains(":") else tag.trim_suffix("_class")
		v = v.replace("_", " ")
		if tag.begins_with("class:") or tag.ends_with("_class"):
			what = "a %s receiver" % {"smg": "SMG", "dmr": "DMR", "pdw": "PDW", "bolt": "bolt-action"}.get(v, v)
		elif tag.begins_with("cycle:"):
			what = "a %s action" % v
		elif tag.begins_with("feed:"):
			what = "a %s feed" % v
		else:
			what = v
	return "%s %s %s" % [m.get_string(1), what, _SCOPE_WORDS[m.get_string(3)]]
