class_name RangeHud
extends Control
## Everything drawn over the range: buttons for thumbs, ammunition, heat, the state of the gun, the target seen from close
## by, the scope picture and the result of a string. Buttons are plain zones, because two thumbs press them at once and
## the engine's own buttons follow only the first finger.

const INK := Color(0.93, 0.95, 0.98)
const DIM := Color(0.68, 0.73, 0.80)
const PANEL := Color(0.05, 0.06, 0.08, 0.82)
const CYAN := Color(0.25, 0.85, 1.0)
const AMBER := Color(1.0, 0.78, 0.28)
const RED := Color(0.96, 0.42, 0.38)
const GREEN := Color(0.5, 0.9, 0.55)

var range_node: FiringRange
var _zones: Array = []                 # [id, centre, radius] or [id, Rect2]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fit()
	get_viewport().size_changed.connect(_fit)

func _fit() -> void:
	size = range_node.bench._logical_size()

func touch_screen() -> bool:
	return DisplayServer.is_touchscreen_available() or size.x < 900.0

func zone_at(p: Vector2) -> String:
	for z in _zones:
		if z[1] is Rect2:
			if z[1].grow(4.0).has_point(p):
				return z[0]
		elif p.distance_to(z[1]) < z[2] + 6.0:
			return z[0]
	return ""

func _text(t: String, at: Vector2, px: int, col := INK, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string(ThemeDB.fallback_font, at, t, align, width, px, col)

func _wide(t: String, px: int) -> float:
	return ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _box(r: Rect2, col := PANEL, radius := 10) -> void:
	draw_style_box(PartCards._box(col, Color.TRANSPARENT, 0, radius), r)

func _round_button(id: String, c: Vector2, r: float, label: String, on := false, col := PANEL) -> void:
	_zones.append([id, c, r])
	draw_circle(c, r, Color(0.16, 0.44, 0.55, 0.85) if on else col, true, -1.0, true)
	draw_arc(c, r, 0, TAU, 40, Color(1, 1, 1, 0.35), 1.5, true)
	_text(label, c + Vector2(-r, 5), 14, INK, HORIZONTAL_ALIGNMENT_CENTER, r * 2.0)

func _pill(id: String, at: Vector2, label: String, w := 0.0, col := PANEL) -> float:
	var wide := maxf(w, _wide(label, 14) + 24.0)
	var r := Rect2(at, Vector2(wide, 40))
	_zones.append([id, r])
	_box(r, col)
	_text(label, at + Vector2(0, 25), 14, INK, HORIZONTAL_ALIGNMENT_CENTER, wide)
	return at.x + wide + 6.0

func _draw() -> void:
	_zones.clear()
	var g := range_node
	var mid := size * 0.5
	if g.scoped() and g.ads > 0.93:
		_scope(mid)
	elif g.ads > 0.9 and g.sight.get("dot", false):
		if g.sight.get("shut", false):
			var tube := minf(size.x, size.y) * 0.25
			draw_circle(mid, tube, g.sight["tint"])
			draw_arc(mid, tube, 0, TAU, 80, Color(0.03, 0.03, 0.035), tube * 0.16, true)
			draw_arc(mid, tube * 0.93, 0, TAU, 80, Color(0.35, 0.37, 0.4, 0.5), 1.5, true)
		draw_circle(mid, 2.6, Color(1.0, 0.15, 0.1), true, -1.0, true)
	elif g.ads < 0.5 and g.action.is_empty():
		var gap: float = 7.0 + float(g.chosen()[0].stats.get("spread", 5.0)) * g.chosen()[0].heat_spread() * 1.4 if not g.units.is_empty() else 10.0
		for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			draw_line(mid + d * gap, mid + d * (gap + 8.0), Color(1, 1, 1, 0.8), 2.0)
	if g.ads > 0.5 and g.readouts != null and not g.units.is_empty():
		_beside_sights(mid)
	var struck := 1.0 - (g._clock - g._hit_t) / 0.22        # it hit: seen even when the kick throws the target out of the glass
	if struck > 0.0:
		for d in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
			draw_line(mid + d * 7.0, mid + d * 14.0, Color(0, 0, 0, 0.5 * struck), 4.0, true)
			draw_line(mid + d * 7.0, mid + d * 14.0, Color(CYAN, struck), 2.5, true)
	var touch := touch_screen()
	# along the top: where to
	var keys := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED        # no pointer to press them with: name the keys
	var drill := g.drill
	if g.picking:
		_drill_list(keys)
		return
	if not g.ammo.is_empty():
		_ammo_list(keys)
		return
	if g.fun_open:
		_fun_list(keys)
		return
	var x := _pill("bench", Vector2(8, 8), "B  Bench" if keys else "Bench")
	if drill != null:
		_pill("stop", Vector2(x, 8), "G  Stop" if keys else "Stop")
		_drill_head(drill)
	else:
		x = _free_pills(x, keys, touch)
	_target_view(Vector2(size.x - 118.0, 54.0) if size.x < size.y else Vector2(size.x - 124.0, 8.0), 110.0)
	_thumbs(mid, touch)
	if drill != null and drill.phase == "done":
		_drill_result(drill, mid, keys)

## What the counters and gauges on the gun say, where the eye is while it aims.
func _beside_sights(mid: Vector2) -> void:
	var g := range_node
	var r := g.readouts
	var u: GunCycle = g.chosen()[0]
	var x := mid.x - 58.0
	var say_ := func(t: String, y: float, px: int, col: Color) -> void:
		var at := Vector2(x - _wide(t, px), mid.y + y)
		draw_string_outline(ThemeDB.fallback_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 5, Color(0, 0, 0, 0.75))
		_text(t, at, px, col)
	if r.has(GunReadouts.COUNTS):
		say_.call(str(u.rounds()), 62.0, 28, RED if u.rounds() <= GunReadouts.LOW else AMBER)
	if r.has(["ext_smart_cassette"]):
		say_.call("%d fired" % int(u.state["shots"]), 80.0, 12, GREEN)
	if r.has(["opt_range_readout_dot"]) and g._clock - g._ads_since > 1.0 and g._ads_since >= 0.0 or g.tricks.pinged > g._clock or g.tricks.has.has("trg_rangefinder_wall") and g.fire_held:
		say_.call("%d m" % g.distance, -46.0, 16, RED.lightened(0.2))
	if r.has(["opt_heat_gauge_optic", "ext_smart_cassette"]):
		var heat := 0.0
		for v: GunCycle in g.units:
			heat = maxf(heat, v.state["heat"])
		draw_arc(mid, 52.0, PI * 0.80, PI * 1.20, 24, Color(0, 0, 0, 0.6), 7.0, true)
		if heat > 1.0:
			draw_arc(mid, 52.0, PI * 0.80, PI * (0.80 + 0.40 * heat / 100.0), 24, RED if heat >= GunCycle.HOT else AMBER if heat >= 40.0 else CYAN, 4.0, true)
	if r.has(["opt_fire_unit_readout_dot"]):
		for i in g.units.size():
			var v: GunCycle = g.units[i]
			draw_circle(mid + Vector2((i - (g.units.size() - 1) * 0.5) * 16.0, 62.0), 5.0, RED if v.jammed() else GREEN if int(v.state["chamber"]) > 0 else AMBER, true, -1.0, true)

func _free_pills(x: float, keys: bool, touch: bool) -> float:
	var g := range_node
	x = _pill("target", Vector2(x, 8), ("T  " if keys else "") + g.target_kind)
	x = _pill("distance", Vector2(x, 8), ("D  " if keys else "") + "%d m" % g.distance)
	x = _pill("clean", Vector2(x, 8), "C  Clean" if keys else "Clean")
	var narrow := size.x < 400.0               # the lights go down a row on a small phone
	if not narrow:
		x = _pill("lights", Vector2(x, 8), ("L  " if keys else "") + g.lights)
	if not touch:
		x = _pill("rest", Vector2(x, 8), ("Z  " if keys else "") + ("Stand up" if g.resting else "Rest on the counter"))
	var won := RangeDrill.medals_won()
	var label := ("G  " if keys else "") + ("Drills" if won == 0 else "Drills %d/%d" % [won, RangeDrill.all().size()])
	var row := 54.0 if size.x < 560.0 else 8.0
	x = _pill("drills", Vector2(8.0 if size.x < 560.0 else x, row), label)
	if narrow:
		x = _pill("lights", Vector2(x, row), g.lights)
	return _pill("fun", Vector2(x, row), "U  Fun" if keys else "Fun", 0.0, PANEL if g.fun.is_empty() else Color(0.16, 0.44, 0.55, 0.85))

func _thumbs(mid: Vector2, touch: bool) -> void:
	var g := range_node
	# thumbs
	var low := size.y - (40.0 if size.y > size.x else 16.0)
	var bad := g.jammed_unit()
	if touch and not (g.drill != null and g.drill.phase == "done"):
		_round_button("fire", Vector2(size.x - 62, low - 58), 48, "FIRE", g.fire_held, Color(0.50, 0.16, 0.13, 0.82))
		if g._charging >= 0.0:
			draw_arc(Vector2(size.x - 62, low - 58), 53, -PI * 0.5, -PI * 0.5 + TAU * g.charged_by(), 48, AMBER if g.charged_by() < 1.0 else GREEN, 5.0, true)
		elif g.mode == "manual" and g._cycle_t >= 0.0 and g._cycle_time > 0.4:        # through a scope the bolt is not seen
			draw_arc(Vector2(size.x - 62, low - 58), 53, -PI * 0.5, -PI * 0.5 + TAU * g._cycle_t, 48, INK, 4.0, true)
		_round_button("aim", Vector2(size.x - 62, low - 160), 36, "Aim", g.ads_on)
		_round_button("reload", Vector2(size.x - 160, low - 40), 36, "Clear" if bad != null else "Reload", false, Color(0.62, 0.42, 0.08, 0.9) if bad != null else PANEL)
		if g.modes.size() > 1:
			_round_button("mode", Vector2(size.x - 152, low - 122), 28, g.mode.capitalize())
		_round_button("rest", Vector2(size.x - 152, low - 188), 28, "Rest", g.resting)
		if g.glow.switched():
			_round_button("glow", Vector2(size.x - 62, low - 236) if size.y > size.x else Vector2(size.x - 218, low - 96), 28, "Light", g.glow.mode != "Off" and not g.glow.modes.is_empty() or g.glow.held)
		if g.toys.any():
			var at := Vector2(46, low - 196) if size.y > size.x else Vector2(size.x - 242, low - 34)
			_round_button("toy", at, 30, g.toys.label())
			if g.toys.filled() < 1.0:
				draw_arc(at, 33, -PI * 0.5, -PI * 0.5 + TAU * g.toys.filled(), 40, AMBER, 3.0, true)
	elif g._charging >= 0.0:
		draw_arc(mid, 26, -PI * 0.5, -PI * 0.5 + TAU * g.charged_by(), 48, AMBER if g.charged_by() < 1.0 else GREEN, 4.0, true)
	_gun_state(Vector2(10, low - 92.0), touch)
	if g._streak >= 2 and g.tricks != null and g.tricks.has.has("acc_combo_tracker"):
		_text("Combo x%d" % g._streak, Vector2(0, mid.y + 64.0), 18, AMBER, HORIZONTAL_ALIGNMENT_CENTER, size.x)
	var px := 10.0 if g.links.size() < 2 else 170.0
	var lanes := g.lane_units()
	if not lanes.is_empty():
		var u: GunCycle = g.units[lanes[0]]
		px = _pill("lane", Vector2(px, low - 138.0), ("" if touch else "S  ") + "To %s: %d" % [AmmoLanes.names(g.build, u.unit)[1], int(u.state["other"])])
	if not touch and g.toys.any():
		px = _pill("toy", Vector2(px, low - 138.0), "Q  " + g.toys.label() + ("" if g.toys.filled() >= 1.0 else " in %d" % ceili(g.toys.up()["ready"] - g._clock)))
	if not touch and g.glow.switched():
		_pill("glow", Vector2(px, low - 138.0), "E  " + ("Hold for light" if g.glow.modes.is_empty() else "Lights: " + g.glow.mode.to_lower() + (", hold for more" if g.glow.squeezed() else "")))
	if g.links.size() > 1:
		_pill("link", Vector2(10, low - 138.0), {"All": "All barrels", "In turn": "Barrels in turn"}.get(g.link, g.link + " only"))
	_working(Vector2(12, low - (148.0 if g.links.size() > 1 or not lanes.is_empty() or not touch and (g.glow.switched() or g.toys.any()) else 102.0)))
	if g.drill == null or g.drill.phase == "run":
		_middle(mid, low, bad, touch)

const MEDAL := [Color(0.35, 0.38, 0.43), Color(0.80, 0.50, 0.24), Color(0.80, 0.83, 0.88), Color(1.0, 0.80, 0.25)]

func _medal(at: Vector2, r: float, m: int) -> void:
	draw_circle(at, r, MEDAL[m] if m > 0 else Color(0, 0, 0, 0.3), true, -1.0, true)
	draw_arc(at, r, 0, TAU, 32, MEDAL[m].darkened(0.3) if m > 0 else MEDAL[0], 1.5, true)
	if m > 0:
		draw_arc(at, r * 0.62, 0, TAU, 32, MEDAL[m].darkened(0.25), 1.5, true)

## The list to pick from: one column on a phone held upright, two when there is width.
func _drill_list(keys: bool) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.05, 0.72))
	var all := RangeDrill.all()
	var cols := 1 if size.x < 620.0 else 2
	var w := minf(size.x - 16.0, 420.0 * cols)
	var rows := ceilf(float(all.size()) / cols)
	var h := minf(52.0, (size.y - 62.0) / rows - 6.0)
	var tall := 50.0 + rows * (h + 6.0) + 4.0
	var box := Rect2((size.x - w) * 0.5, maxf(4.0, (size.y - tall) * 0.5), w, tall)
	_box(box, Color(0.07, 0.08, 0.10, 0.96), 14)
	_text("Drills", box.position + Vector2(14, 31), 18)
	_pill("drills", box.position + Vector2(w - 84, 4), "G  Close" if keys else "Close", 76, Color(0.20, 0.23, 0.28))
	for i in all.size():
		var d: Dictionary = all[i]
		var cw := (w - 16.0 - (cols - 1) * 6.0) / cols
		var r := Rect2(box.position + Vector2(8.0 + (i % cols) * (cw + 6.0), 48.0 + (i / cols) * (h + 6.0)), Vector2(cw, h))
		_zones.append(["drill:%d" % i, r])
		_box(r, Color(0.16, 0.18, 0.22))
		var best := RangeDrill.best(d["id"])
		_medal(r.position + Vector2(24, h * 0.5), 12.0, int(best.get("medal", 0)))
		var both := h >= 42.0
		_text(d["name"], r.position + Vector2(46, h * 0.40 if both else h * 0.5 + 5.0), 15)
		if both:
			_text(d["goal"], r.position + Vector2(46, h * 0.75), 12, DIM)
		if not best.is_empty():
			_text(RangeDrill.say(d, best["value"]), r.position + Vector2(0, h * 0.40 if both else h * 0.5 + 5.0), 13, CYAN, HORIZONTAL_ALIGNMENT_RIGHT, cw - 12)

## What the gun can be fed, a page at a time.
func _ammo_list(keys: bool) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.05, 0.72))
	var g := range_node
	var cols := 1 if size.x < 620.0 else 2
	var w := minf(size.x - 16.0, 420.0 * cols)
	var h := 46.0
	var fit := maxi(1, int((size.y - 66.0) / (h + 6.0))) * cols
	var pages := ceili(float(g.ammo.size()) / fit)
	var from := (g.ammo_page % pages) * fit
	var rows := ceilf(float(mini(fit, g.ammo.size())) / cols)
	var tall := 50.0 + rows * (h + 6.0) + 4.0
	var box := Rect2((size.x - w) * 0.5, maxf(4.0, (size.y - tall) * 0.5), w, tall)
	_box(box, Color(0.07, 0.08, 0.10, 0.96), 14)
	_text("Load" if g.wheel.is_empty() else "Chamber %d of %d" % [g.wheel_at + 1, g.wheel.size()], box.position + Vector2(14, 31), 18)
	var shut := "Close" if g.wheel.is_empty() or g.wheel_at == 0 else "Done"
	_pill("ammo", box.position + Vector2(w - 84, 4), "N  " + shut if keys else shut, 76, Color(0.20, 0.23, 0.28))
	if pages > 1:
		_pill("more", box.position + Vector2(w - 184, 4), "More %d/%d" % [g.ammo_page % pages + 1, pages], 94, Color(0.16, 0.44, 0.55))
	for i in range(from, mini(from + fit, g.ammo.size())):
		var a: Dictionary = g.ammo[i]
		var k := i - from
		var cw := (w - 16.0 - (cols - 1) * 6.0) / cols
		var r := Rect2(box.position + Vector2(8.0 + (k % cols) * (cw + 6.0), 48.0 + (k / cols) * (h + 6.0)), Vector2(cw, h))
		_zones.append(["ammo:%d" % i, r])
		_box(r, Color(0.14, 0.34, 0.42) if a["on"] else Color(0.16, 0.18, 0.22))
		var one: bool = a["says"] == ""
		_text(a["name"], r.position + Vector2(14, h * 0.5 + 5.0 if one else 19.0), 15)
		var says: String = a["says"]
		while _wide(says, 12) > cw - 28.0:
			says = says.trim_suffix("…").left(-2).strip_edges() + "…"
		_text(says, r.position + Vector2(14, 36), 12, DIM)
		_text("In the gun" if a["on"] else "Round" if a["round"] else "", r.position + Vector2(0, 19), 11, CYAN if a["on"] else DIM, HORIZONTAL_ALIGNMENT_RIGHT, cw - 12)

## Switches that change the range and count for nothing.
func _fun_list(keys: bool) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.05, 0.5))
	var g := range_node
	var w := minf(size.x - 16.0, 420.0)
	var h := 50.0
	var tall := 74.0 + FiringRange.FUN.size() * (h + 6.0)
	var box := Rect2((size.x - w) * 0.5, maxf(4.0, (size.y - tall) * 0.5), w, tall)
	_box(box, Color(0.07, 0.08, 0.10, 0.96), 14)
	_text("Just for fun", box.position + Vector2(14, 31), 18)
	_pill("fun", box.position + Vector2(w - 84, 4), "U  Close" if keys else "Close", 76, Color(0.20, 0.23, 0.28))
	for i in FiringRange.FUN.size():
		var f: Array = FiringRange.FUN[i]
		var r := Rect2(box.position + Vector2(8, 48.0 + i * (h + 6.0)), Vector2(w - 16.0, h))
		_zones.append(["fun:" + f[0], r])
		var on: bool = g.fun.has(f[0])
		_box(r, Color(0.14, 0.34, 0.42) if on else Color(0.16, 0.18, 0.22))
		_text(f[1], r.position + Vector2(14, 21), 15)
		_text(f[2], r.position + Vector2(14, 39), 12, DIM)
		_text("On" if on else "Off", r.position + Vector2(0, 30), 14, CYAN if on else DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - 30.0)
	_text("Off again when you leave or start a drill.", box.position + Vector2(14, tall - 11.0), 12, DIM)

## What is asked, the clock, and the medal that can still be had.
func _drill_head(d: RangeDrill) -> void:
	var g := range_node
	var up := size.x < size.y
	var at := Vector2(8, 54) if up else Vector2(170, 8)
	var w := (size.x - 134.0) if up else minf(size.x - 310.0, 420.0)
	_box(Rect2(at, Vector2(w, 66)))
	_text(d.rec["name"], at + Vector2(12, 22), 15)
	var goal: String = d.rec["goal"]
	while _wide(goal, 12) > w - 20.0:
		goal = goal.left(-2) + "…" if not goal.ends_with("…") else goal.left(-3) + "…"
	_text(goal, at + Vector2(12, 38), 12, DIM)
	if d.phase == "ready":
		_text("Get ready", at + Vector2(12, 57), 13, AMBER)
		var n := str(ceili(maxf(d.t, 0.01)))
		draw_string_outline(ThemeDB.fallback_font, Vector2(0, size.y * 0.34), n, HORIZONTAL_ALIGNMENT_CENTER, size.x, 64, 10, Color(0, 0, 0, 0.6))
		_text(n, Vector2(0, size.y * 0.34), 64, INK, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		return
	_text("%.1f s" % d.t, at + Vector2(0, 23), 16, CYAN, HORIZONTAL_ALIGNMENT_RIGHT, w - 12)
	if d.timed():
		var m := d.within_reach()
		_medal(at + Vector2(20, 53), 7.0, m)
		_text("%s until %.1f s" % [RangeDrill.MEDALS[m - 1], float(d.rec["medals"][m - 1])] if m > 0 else "%d s to finish it" % maxi(0, ceili(float(d.rec["limit"]["time_s"]) - d.t)), at + Vector2(34, 57), 12, INK)
	elif g.target_kind == "Pop-ups":
		_text("%d hit, %d to come" % [g.pops_hit, FiringRange.POPS - g.pops], at + Vector2(12, 57), 13, INK)
	else:
		_text("%d shots left" % d.shots_left(g.string_shot), at + Vector2(12, 57), 13, INK)

func _drill_result(d: RangeDrill, mid: Vector2, _keys: bool) -> void:
	var w := minf(size.x - 20.0, 340.0)
	var r := Rect2(mid.x - w * 0.5, 190.0 if size.y > size.x else 90.0, w, 176)
	_box(r, Color(0.05, 0.08, 0.11, 0.95), 14)
	_medal(r.position + Vector2(44, 46), 24.0, d.medal)
	_text(RangeDrill.say(d.rec, d.value) if d.finished else "Out of time", r.position + Vector2(84, 40), 22, CYAN if d.medal > 0 else INK)
	_text("%s medal" % RangeDrill.MEDALS[d.medal - 1] if d.medal > 0 else "No medal this time", r.position + Vector2(84, 61), 14, MEDAL[d.medal] if d.medal > 0 else DIM)
	var next := ""
	if d.medal < 3:
		next = "%s: %s" % [RangeDrill.MEDALS[d.medal], RangeDrill.say(d.rec, float(d.rec["medals"][d.medal]))]
		next += " or less" if d.timed() else ""
	var best := RangeDrill.best(d.rec["id"])
	_text(next if next != "" else "Nothing left to win here", r.position + Vector2(16, 92), 13)
	_text("Your best so far" if d.record else "Best: %s with the %s" % [RangeDrill.say(d.rec, best["value"]), best["gun"]] if not best.is_empty() else "", r.position + Vector2(16, 111), 12, GREEN if d.record else DIM)
	_pill("again", r.position + Vector2(12, 124), "Again", w * 0.5 - 18.0, Color(0.16, 0.44, 0.55))
	_pill("stop", r.position + Vector2(w * 0.5 + 6.0, 124), "Done", w * 0.5 - 18.0, Color(0.20, 0.23, 0.28))

func _up(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)

## Parts whose situation has come: what they do for the next shot, the newest lines nearest the counter.
func _working(at: Vector2) -> void:
	var seen := {}
	for a in range_node.active:
		var good: bool = Words.good(a["m"]["stat"], float(a["m"].get("value", 0.0)))
		seen["%s %s" % [a["id"], good]] = ["%s: %s" % [PartDB.get_part(a["id"])["name"], Words.state(a["m"]["state"])], good]        # the last step of a ladder says it
	for u: GunCycle in range_node.chosen():
		if u.heat_spread() > 1.0:
			seen["hot"] = ["Hot barrel: wider groups", false]
	var lines: Array = seen.values()
	if lines.size() > 3:
		lines = lines.slice(0, 2) + [["and %d more" % (lines.size() - 2), true]]
	var room := size.x - 200.0 if size.x < size.y else 190.0 if touch_screen() else 420.0
	for i in lines.size():
		var y := at.y - (lines.size() - 1 - i) * 16.0
		var t: String = lines[i][0]
		while _wide(t, 11) > room and t.length() > 8:
			t = t.left(-2).strip_edges() + "…" if not t.ends_with("…") else t.left(-3).strip_edges() + "…"
		draw_string_outline(ThemeDB.fallback_font, Vector2(at.x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 4, Color(0, 0, 0, 0.6))
		_text(t, Vector2(at.x, y), 11, GREEN if lines[i][1] else AMBER)

const KINDS := [Color(0.93, 0.36, 0.28), Color(0.36, 0.72, 1.0), Color(1.0, 0.80, 0.30), Color(0.48, 0.86, 0.48), Color(0.82, 0.58, 1.0)]

## The chambers of a cylinder that holds different rounds, the one that is up on the left. A color for each kind.
func _wheel(right: Vector2, u: GunCycle) -> void:
	var all := AmmoLanes.chambers(range_node.build, u.unit, u.capacity)
	var kinds := []
	for l in all:
		if not l in kinds:
			kinds.append(l)
	var step := minf(13.0, 92.0 / all.size())
	for k in all.size():
		var at := right - Vector2((all.size() - k) * step - 6.0, 0)
		var col: Color = KINDS[kinds.find(all[(int(u.state.get("up", 0)) + k) % all.size()]) % KINDS.size()]
		if k < u.rounds():
			draw_circle(at, step * 0.38, col, true, -1.0, true)
		else:
			draw_arc(at, step * 0.34, 0, TAU, 16, Color(col, 0.45), 1.2, true)
		if k == 0:
			draw_arc(at, step * 0.38 + 2.5, 0, TAU, 20, INK, 1.4, true)

func _gun_state(at: Vector2, touch: bool) -> void:
	var g := range_node
	var w := 176.0 if size.x > 380.0 else 150.0
	_box(Rect2(at, Vector2(w, 92)))
	if g.units.is_empty():
		_text("Cannot fire", at + Vector2(10, 30), 16, RED)
		return
	var what := g.ammo_name()
	if g.drill == null:                    # the box is the way to other rounds
		_zones.append(["ammo", Rect2(at, Vector2(w, 92))])
		what = ("N  " if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else "") + what
		_text("›", at + Vector2(w - 14, 85), 16, CYAN)
	while _wide(what, 11) > w - 28.0:
		what = what.trim_suffix("…").left(-2).strip_edges() + "…"
	_text(what, at + Vector2(10, 84), 11, CYAN if g.drill == null else DIM)
	var x := at.x + 10
	var list: Array = g.chosen()
	if list.size() > 2:                    # many barrels: say the emptiest once, and how many there are
		_text("%d ×" % list.size(), Vector2(x, at.y + 30), 16, DIM)
		x += 30
		list = [list.reduce(func(a, b): return a if a.rounds() <= b.rounds() else b)]
	for u: GunCycle in list:
		var whole := u.full_mag() < u.capacity                # a cylinder or a breech: no round on top
		var t := "%d" % (u.rounds() if whole else int(u.state["mag"]))
		_text(t, Vector2(x, at.y + 30), 24, INK if int(t) > 0 else AMBER)
		x += _wide(t, 24) + 3
		if whole:
			x += 12
			continue
		_text("+%d" % u.state["chamber"], Vector2(x, at.y + 30), 14, DIM if int(u.state["chamber"]) > 0 else RED)
		x += 28
	if AmmoLanes.mixed(g.build, g.units[0].unit):
		_wheel(Vector2(at.x + w - 12, at.y + 22), g.units[0])
	elif g.tricks.safe:
		_text("Safe", Vector2(at.x, at.y + 28), 13, AMBER, HORIZONTAL_ALIGNMENT_RIGHT, w - 10)
	elif g.units.size() == 1:
		_text(g.mode.capitalize() if g.mode != "manual" else "By hand", Vector2(at.x, at.y + 28), 12, DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - 10)
	var heat := 0.0
	var foul := 0.0
	var risk := 0.0
	for u: GunCycle in g.units:
		heat = maxf(heat, u.state["heat"])
		foul = maxf(foul, u.state["foul"])
		risk = maxf(risk, u.forecast())
	for row in [["Heat", heat, 42.0, [GunCycle.HOT, GunCycle.CRITICAL]], ["Dirt", foul, 54.0, [45.0, 65.0]]]:
		var y: float = at.y + row[2]
		_text(row[0], Vector2(at.x + 10, y + 4), 11, DIM)
		var bar := Rect2(at.x + 42, y - 4, w - 52, 6)
		draw_rect(bar, Color(1, 1, 1, 0.13))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * row[1] / 100.0, 6)), RED if row[1] >= row[3][1] else AMBER if row[1] >= row[3][0] else Color(0.45, 0.72, 0.85))
	what = "Dud" if g.units.all(func(u): return u.next_round) else "Jam"
	_text(what + " chance %s" % ("none" if risk < 0.005 else "%d%% a shot" % ceili(risk * 100.0)), Vector2(at.x + 10, at.y + 69), 11, DIM if risk < 0.005 else AMBER if risk < 0.15 else RED)

## What needs saying in the middle: a stoppage and its cause, what the hands are doing, the result of a string.
func _middle(mid: Vector2, low: float, bad: GunCycle, touch: bool) -> void:
	var g := range_node
	# clear of the thumbs' buttons and of the view of the target
	var y := size.y * 0.60 if not touch else 214.0 if size.y > size.x else 84.0
	if not g.action.is_empty():
		var label: String = {"reload": "Reloading", "load": "Loading one by one, fire to stop", "clear": "Clearing", "clean": "Cleaning", "lane": "Switching"}[g.action["name"]]
		if bad != null:
			label = GunCycle.STOPPAGES[bad.state["stop"]]["clear"]
		var w := maxf(140.0, _wide(label, 15)) + 24.0
		_box(Rect2(mid.x - w * 0.5, y - 22, w, 42))
		_text(label, Vector2(0, y - 3), 15, INK, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		draw_rect(Rect2(mid.x - 60, y + 8, 120, 5), Color(1, 1, 1, 0.2))
		draw_rect(Rect2(mid.x - 60, y + 8, 120.0 * clampf(g.action["t"] / g.action["time"], 0, 1), 5), CYAN)
		return
	if bad != null:
		var s: Dictionary = GunCycle.STOPPAGES[bad.state["stop"]]
		var w := minf(size.x - 20.0, 360.0)
		var causes: Array = bad.state["causes"].map(func(c): return "%s %d%%" % [c[0], c[1]])
		var why := "Because of " + ", ".join(causes) if not causes.is_empty() else ""
		while _wide(why, 12) > w - 16.0:                       # the biggest causes come first
			causes.pop_back()
			why = "Because of " + ", ".join(causes) + " and more" if not causes.is_empty() else ""
		var r := Rect2(mid.x - w * 0.5, y - 26, w, 84)
		_box(r, Color(0.20, 0.09, 0.05, 0.88))
		_text(s["name"], Vector2(r.position.x, y - 4), 18, AMBER, HORIZONTAL_ALIGNMENT_CENTER, w)
		_text(s["says"], Vector2(r.position.x, y + 14), 13, INK, HORIZONTAL_ALIGNMENT_CENTER, w)
		_text(why, Vector2(r.position.x, y + 31), 12, DIM, HORIZONTAL_ALIGNMENT_CENTER, w)
		_text("Tap Clear" if touch else "Press R to clear it", Vector2(r.position.x, y + 49), 13, CYAN, HORIZONTAL_ALIGNMENT_CENTER, w)
		return
	if g.card_age < (6.0 if g.string_shot == 0 else 2.5) and not g.card.is_empty():
		_card(mid, y)
	elif g.message_age < 2.5:
		var lines := g.message.split("\n")
		_box(Rect2(mid.x - 140, y - 24, 280, 16 + lines.size() * 20))
		for i in lines.size():
			_text(lines[i], Vector2(0, y - 2 + i * 20), 15, AMBER, HORIZONTAL_ALIGNMENT_CENTER, size.x)
	elif g.string_shot == 0 and g._clock < 6.0 and not g.units.is_empty():
		var say_: String = "Drag to look, Aim for the sights, FIRE to shoot" if touch else "Mouse to aim, left to fire, right for the sights, R reload, V mode, X barrels" if g.links.size() > 1 else "Mouse to aim, left to fire, right for the sights, R reload, V mode"
		var w := _wide(say_, 14) + 24.0
		var top := size.y - 40.0 if not touch else low - (330.0 if size.y > size.x and (g.glow.switched() or g.toys.any()) else 258.0)
		_box(Rect2(mid.x - w * 0.5, top, w, 28))
		_text(say_, Vector2(0, top + 19), 14, INK, HORIZONTAL_ALIGNMENT_CENTER, size.x)

func _card(mid: Vector2, y: float) -> void:
	var c := range_node.card
	var before: Dictionary = c["before"]
	var last: String = "last time" if before.get("gun", c["gun"]) == c["gun"] else "the " + before["gun"]
	var lines := []
	var head := ""
	match c["kind"]:
		"Paper":
			head = "%d of %d" % [c["score"], c["shots"] * 10]
			if c["group"] > 0.0:
				lines.append("Group %.1f cm at %d m" % [c["group"], c["distance"]])
				lines.append("The gun alone: %.1f cm. Your aim alone: %.1f cm" % [c["by_gun"], c["by_hand"]])
				lines.append("Middle %.1f cm %s, %.1f cm %s" % [absf(c["at"].x), "right" if c["at"].x >= 0 else "left", absf(c["at"].y), "high" if c["at"].y >= 0 else "low"])
			else:
				lines.append("Three hits on the paper make a group")
			if before.get("group", 0.0) > 0.0 and c["group"] > 0.0:
				lines.append("%+.1f cm and %+d points against %s" % [c["group"] - before["group"], c["score"] - before["score"], last])
		"Plates":
			head = "%.1f seconds" % c["time"]
			lines.append("Five plates with %d shots at %d m" % [c["shots"], c["distance"]])
			if not before.is_empty():
				lines.append("%+.1f s against %s" % [c["time"] - before["time"], last])
		"Table":
			head = "%.1f seconds" % c["time"]
			lines.append("The whole table with %d shot%s at %d m" % [c["shots"], "" if c["shots"] == 1 else "s", c["distance"]])
			if not before.is_empty():
				lines.append("%+.1f s against %s" % [c["time"] - before["time"], last])
		"Pop-ups":
			head = "%d of %d hit" % [c["hits"], FiringRange.POPS]
			if c["hits"] > 0:
				lines.append("%.2f s each, with %d shot%s at %d m" % [c["time"], c["shots"], "" if c["shots"] == 1 else "s", c["distance"]])
			if not before.is_empty():
				lines.append("%+d hits against %s" % [c["hits"] - before["hits"], last])
		"Runner":
			head = "%d of %d hits" % [c["hits"], c["shots"]]
			lines.append("Moving plate at %d m" % c["distance"])
			if not before.is_empty():
				lines.append("%+d hits against %s" % [c["hits"] - before["hits"], last])
	if not c.get("fun", []).is_empty():
		lines.append("With " + ", ".join(c["fun"]).to_lower())
	if c["jams"] > 0:
		lines.append("%d stoppage%s" % [c["jams"], "" if c["jams"] == 1 else "s"])
	var w := minf(size.x - 20.0, 320.0)
	var h := 42.0 + lines.size() * 18.0
	_box(Rect2(mid.x - w * 0.5, y - 26, w, h), Color(0.05, 0.09, 0.12, 0.88))
	_text(head, Vector2(mid.x - w * 0.5, y), 20, CYAN, HORIZONTAL_ALIGNMENT_CENTER, w)
	for i in lines.size():
		_text(lines[i], Vector2(mid.x - w * 0.5, y + 20 + i * 18.0), 13, INK, HORIZONTAL_ALIGNMENT_CENTER, w)

## The target from close by, with this string's hits: at 100 m nobody sees a hole.
func _target_view(at: Vector2, s: float) -> void:
	var g := range_node
	_box(Rect2(at, Vector2(s, s + 20)))
	var c := at + Vector2(s, s) * 0.5
	if g.target_kind == "Paper":
		var k := (s * 0.5 - 6.0) / 27.0
		draw_circle(c, 25.0 * k, Color(0.90, 0.87, 0.79), true, -1.0, true)
		draw_circle(c, 10.0 * k, Color(0.12, 0.12, 0.13), true, -1.0, true)
		for r in FiringRange.RINGS_CM:
			draw_arc(c, r * k, 0, TAU, 40, Color(0.5, 0.5, 0.5, 0.6), 0.8, true)
		for i in g.shots.size():
			var p: Vector2 = g.shots[i]["at"] / g.big()
			if p.length() < 40.0 and g.shots[i]["hit"]:
				var q := c + Vector2(p.x, -p.y).limit_length(27.5) * k
				draw_circle(q, 2.8, CYAN if i == g.shots.size() - 1 else AMBER, true, -1.0, true)
	elif g.junk != null:
		var k := (s - 14.0) / 3.2
		for p in g.junk.props:
			if not p["done"]:
				draw_circle(c + Vector2(p["home"].x * k, 18.0 - (p["home"].y - RangeJunk.TABLE_Y) * k), maxf(2.5, p["r"] * k * 0.8), p["tint"].lightened(0.25), true, -1.0, true)
		draw_line(at + Vector2(7, s * 0.5 + 20), at + Vector2(s - 7, s * 0.5 + 20), DIM, 2.0)
	else:
		var n: int = g._targets.size()
		for i in n:
			var t: Dictionary = g._targets[i]
			var row := g.target_kind == "Plates"       # they stand close together: spread over the picture
			var q := c + Vector2((i - (n - 1) * 0.5) * (s - 16.0) / n if row else t["x"] / FiringRange.LANE_HALF * (s * 0.5 - 8.0), 0)
			draw_circle(q, maxf(3.0, t["r"] / g.big() * (48.0 if row else 60.0)), Color(0.35, 0.37, 0.4) if t["down"] > 0.0 else GREEN if t["swing"] > 0.0 else INK, true, -1.0, true)
	var score := 0
	for h in g.shots:
		score += h["score"]
	if g.junk != null:
		_text("%d left" % g.junk.left_over(), at + Vector2(0, s + 13), 12, DIM, HORIZONTAL_ALIGNMENT_CENTER, s)
		return
	if g.target_kind == "Pop-ups":
		_text("%d hit, %d to come" % [g.pops_hit + int(g._pop >= 0 and g._targets[g._pop]["down"] > 0.0), FiringRange.POPS - g.pops], at + Vector2(0, s + 13), 12, DIM, HORIZONTAL_ALIGNMENT_CENTER, s)
		return
	_text("%d of %d  ·  %d pts" % [mini(g.shots.size(), 99), FiringRange.STRING_SHOTS if g.drill == null else int(g.drill.rec["limit"].get("shots", 10)), score] if g.target_kind != "Plates" else "%d of 5 down" % g._targets.filter(func(t): return t["down"] > 0.0).size(), at + Vector2(0, s + 13), 12, DIM, HORIZONTAL_ALIGNMENT_CENTER, s)

func _scope(mid: Vector2) -> void:
	var r := minf(size.x, size.y) * 0.46
	var far := size.length()
	draw_circle(mid, r, range_node.sight["tint"])
	draw_arc(mid, r + far * 0.5, 0, TAU, 96, Color(0.01, 0.01, 0.012), far)
	draw_arc(mid, r, 0, TAU, 96, Color(0, 0, 0, 0.55), 7.0, true)
	var ink := Color(0, 0, 0, 0.9)
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(mid + d * r, mid + d * r * 0.42, ink, 3.0, true)
		draw_line(mid + d * r * 0.42, mid + d * 3.0, ink, 1.0, true)
	for i in range(1, 5):
		for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
			var p: Vector2 = mid + d * r * 0.085 * i
			draw_line(p - d.orthogonal() * 4.0, p + d.orthogonal() * 4.0, ink, 1.0)
	draw_circle(mid, 1.6, Color(0.9, 0.1, 0.05), true, -1.0, true)
	_text("%sx" % Words.number(snappedf(range_node.zoom_now(), 0.1)), mid + Vector2(r * 0.5, r * 0.74), 12, Color(0, 0, 0, 0.7))
