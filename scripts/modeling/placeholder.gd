class_name Placeholder
extends RefCounted
## Generated placeholder models (handoff feature 13 rule 12). Every part gets a box or tube sized from its category and
## data (barrel length, magazine capacity, receiver class), tinted by category, with the `mount` anchor and one anchor per
## offered slot. A real glTF later keeps the same record, anchors and zone names. Axes here follow the legacy workbench
## (+X toward the muzzle, +Y up); the assembly keeps that convention until real scenes land.

# fits.type -> [length x, height y, width z (metres), mount style, shape, zone, tint]
const DIMS := {
	"barrel": [0.40, 0.027, 0.027, "rear", "cyl", "metal", Color(0.55, 0.57, 0.6)],
	"muzzle": [0.07, 0.034, 0.034, "rear", "cyl", "steel_dark", Color(0.35, 0.37, 0.4)],
	"choke": [0.04, 0.03, 0.03, "rear", "cyl", "steel_dark", Color(0.35, 0.37, 0.4)],
	"bayonet_mount": [0.15, 0.02, 0.012, "rear", "box", "steel_bright", Color(0.7, 0.7, 0.74)],
	"handguard": [0.22, 0.055, 0.05, "rear", "box", "polymer", Color(0.3, 0.33, 0.38)],
	"stock": [0.24, 0.085, 0.04, "front", "box", "polymer", Color(0.34, 0.3, 0.26)],
	"cheek_rest": [0.1, 0.03, 0.04, "bottom", "box", "polymer", Color(0.3, 0.3, 0.3)],
	"butt_pad": [0.02, 0.1, 0.045, "front", "box", "rubber", Color(0.15, 0.15, 0.15)],
	"grip": [0.045, 0.1, 0.036, "top", "box", "polymer", Color(0.3, 0.27, 0.24)],
	"foregrip": [0.03, 0.09, 0.03, "bottom", "box", "polymer", Color(0.3, 0.27, 0.24)],
	"magazine_well": [0.032, 0.14, 0.03, "top", "box", "metal", Color(0.5, 0.45, 0.3)],
	"feed": [0.05, 0.06, 0.05, "top", "box", "metal", Color(0.5, 0.45, 0.3)],
	"magazine_base": [0.036, 0.012, 0.034, "top", "box", "polymer", Color(0.25, 0.25, 0.27)],
	"mag_follower": [0.026, 0.008, 0.026, "center", "box", "polymer", Color(0.6, 0.6, 0.62)],
	"mag_spring": [0.02, 0.05, 0.02, "center", "cyl", "steel_bright", Color(0.7, 0.7, 0.72)],
	"mag_catch": [0.008, 0.012, 0.008, "center", "box", "steel_dark", Color(0.4, 0.4, 0.42)],
	"loader": [0.05, 0.03, 0.03, "bottom", "box", "metal", Color(0.45, 0.45, 0.5)],
	"optic_mount": [0.07, 0.02, 0.04, "bottom", "box", "alu", Color(0.45, 0.5, 0.55)],
	"optic": [0.1, 0.055, 0.04, "bottom", "box", "alu", Color(0.3, 0.45, 0.6)],
	"accessory": [0.06, 0.03, 0.03, "bottom", "box", "alu", Color(0.5, 0.4, 0.55)],
	"rail_cover": [0.07, 0.012, 0.025, "bottom", "box", "polymer", Color(0.3, 0.3, 0.3)],
	"aux": [0.05, 0.03, 0.03, "top", "box", "polymer", Color(0.45, 0.45, 0.3)],
	"novelty": [0.05, 0.05, 0.04, "top", "box", "polymer", Color(0.8, 0.4, 0.7)],
	"fire_unit": [0.0, 0.0, 0.0, "center", "none", "metal", Color(0.5, 0.5, 0.5)],
	"chamber": [0.05, 0.03, 0.03, "center", "cyl", "steel_dark", Color(0.45, 0.4, 0.3)],
	"firing_pin": [0.04, 0.012, 0.012, "center", "cyl", "steel_dark", Color(0.45, 0.4, 0.3)],
	"bolt": [0.1, 0.03, 0.026, "center", "cyl", "steel_bright", Color(0.7, 0.7, 0.72)],
	"trigger_group": [0.05, 0.05, 0.02, "top", "box", "steel_dark", Color(0.4, 0.4, 0.45)],
	"selector": [0.012, 0.02, 0.018, "center", "box", "steel_dark", Color(0.4, 0.4, 0.45)],
	"charging_handle": [0.06, 0.012, 0.03, "center", "box", "steel_dark", Color(0.4, 0.4, 0.45)],
	"bolt_release": [0.02, 0.014, 0.012, "center", "box", "steel_dark", Color(0.4, 0.4, 0.45)],
	"gas_system": [0.07, 0.02, 0.02, "bottom", "cyl", "steel_dark", Color(0.35, 0.35, 0.38)],
	"recoil_spring": [0.08, 0.015, 0.015, "center", "cyl", "steel_bright", Color(0.7, 0.7, 0.72)],
	"buffer": [0.1, 0.02, 0.02, "front", "cyl", "steel_dark", Color(0.35, 0.35, 0.38)],
	"ejection_port": [0.04, 0.012, 0.004, "center", "box", "steel_dark", Color(0.3, 0.3, 0.3)],
	"behavior_module": [0.05, 0.04, 0.03, "top", "box", "alu", Color(0.7, 0.5, 0.3)],
	"bracket": [0.04, 0.02, 0.03, "top", "box", "alu", Color(0.5, 0.5, 0.5)],
}
const RECEIVER_DIMS := {  # class -> [length, height, width]
	"rifle": [0.27, 0.075, 0.042], "carbine": [0.24, 0.072, 0.042], "dmr": [0.29, 0.078, 0.044], "smg": [0.22, 0.07, 0.04],
	"support": [0.34, 0.095, 0.06], "bolt": [0.3, 0.06, 0.04], "shotgun": [0.3, 0.07, 0.045], "lever": [0.28, 0.065, 0.04],
	"pistol": [0.17, 0.05, 0.03], "revolver": [0.17, 0.065, 0.035], "exotic": [0.25, 0.08, 0.05],
}
# slot id -> fraction of the host box half-extents [u (x), v (y), w (z)]
const SLOT_FRAC := {
	"fu_1": [0.9, 0.2, 0.0], "fu_2": [0.9, 0.2, 0.0], "fu_3": [0.9, 0.2, 0.0], "fu_4": [0.9, 0.2, 0.0],
	"stock": [-1.0, 0.1, 0.0], "grip": [-0.55, -1.0, 0.0], "handguard": [0.9, 0.2, 0.0], "rail_top": [0.0, 1.0, 0.0],
	"rail_under": [0.6, -1.0, 0.0], "rail_under2": [0.2, -1.0, 0.0], "foregrip": [0.85, -1.0, 0.0],
	"rail_side_l": [0.3, 0.0, 1.0], "rail_side_r": [0.3, 0.0, -1.0], "rail_lattice": [0.0, 0.0, 1.0],
	"trigger_group": [-0.2, -1.0, 0.0], "selector": [-0.35, 0.1, 1.0], "charging_handle": [-0.5, 0.7, -1.0],
	"bolt_release": [0.0, 0.3, 1.0], "bolt": [0.0, 0.1, 0.0], "spring": [-0.7, 0.1, 0.0], "buffer": [-1.0, 0.1, 0.0],
	"ejection_port": [0.1, 0.6, 1.0], "sight_rear": [-0.7, 1.0, 0.0], "sight_front": [0.8, 1.0, 0.0], "aux_1": [0.5, -1.0, 0.8],
	"aux_2": [0.1, -1.0, -0.8], "module": [0.0, 0.0, -1.0], "cheek": [-0.8, 1.0, 0.0], "bayonet": [1.0, -0.6, 0.0],
	"light_socket": [0.5, 0.0, -1.0], "novelty": [0.7, 0.8, 0.0], "muzzle": [1.0, 0.0, 0.0], "gas": [0.5, 1.0, 0.0],
	"choke": [1.0, 0.0, 0.0], "magwell": [0.0, -1.0, 0.0], "muzzle_cap": [1.0, 0.0, 0.0],
	"base": [0.0, -1.0, 0.0], "follower": [0.0, 0.8, 0.0], "catch": [-1.0, 0.4, 0.0], "acc": [0.0, 0.0, 1.0],
	"reticle": [0.6, 0.8, 0.0], "opt_acc": [0.0, 1.0, 0.0], "piggy": [0.0, 1.0, 0.0], "loader": [0.0, 0.0, 1.0],
	"pin": [-0.8, 0.0, 0.0], "chamber": [0.8, 0.1, 0.0], "barrel": [1.0, 0.2, 0.0], "feed": [-0.2, -1.0, 0.0],
	"fu_over_1": [0.9, -0.4, 0.0],
}

static func dims_of(rec: Dictionary) -> Dictionary:
	var cat: String = rec["category"]
	var ft: String = rec.get("fits", {}).get("type", "")
	if cat == "receiver":
		var d: Array = RECEIVER_DIMS.get(rec.get("class", "rifle"), RECEIVER_DIMS["rifle"])
		return {"L": d[0], "H": d[1], "W": d[2], "mount": "center", "shape": "box", "zone": "alu", "tint": Color(0.36, 0.4, 0.46)}
	var d: Array = DIMS.get(ft, [0.05, 0.03, 0.03, "top", "box", "polymer", Color(0.6, 0.6, 0.6)])
	var out := {"L": d[0], "H": d[1], "W": d[2], "mount": d[3], "shape": d[4], "zone": d[5], "tint": d[6]}
	match ft:
		"barrel":
			var len_mm: float = rec.get("ammo", {}).get("length_mm", 400)
			out["L"] = len_mm / 1000.0
			out["H"] = 0.022 + 0.0 * len_mm
			out["W"] = out["H"]
		"magazine_well", "feed":
			var cap := 20.0
			for m in rec.get("modifiers", []):
				if m["stat"] == "magazine_size" and m["op"] == "set":
					cap = float(m["value"])
			var drum: bool = "feed:drum" in rec.get("tags", [])
			out["H"] = clampf(0.05 + 0.0032 * cap, 0.07, 0.30) if not drum else 0.09
			if drum:
				out["L"] = clampf(0.05 + 0.0006 * cap, 0.08, 0.2)
				out["W"] = out["L"]
			elif cap > 40:
				out["W"] = 0.06
			if ft == "feed":
				out["mount"] = "top"
		"optic":
			if rec["id"].begins_with("opt_") and "iron_sight" in rec.get("tags", []):
				out["L"] = 0.03
				out["H"] = 0.03
				out["mount"] = "bottom"
		"stock":
			out["H"] = 0.085
	return out

static func _center_extents(d: Dictionary) -> Array:
	var L: float = d["L"]
	var H: float = d["H"]
	match d["mount"]:
		"rear":
			return [Vector3(L * 0.5, 0, 0), Vector3(L, H, d["W"])]
		"front":
			return [Vector3(-L * 0.5, 0, 0), Vector3(L, H, d["W"])]
		"top":
			return [Vector3(0, -H * 0.5, 0), Vector3(L, H, d["W"])]
		"bottom":
			return [Vector3(0, H * 0.5, 0), Vector3(L, H, d["W"])]
	return [Vector3.ZERO, Vector3(L, H, d["W"])]

static func build(rec: Dictionary, q: float) -> ModelBuilder:
	var b := ModelBuilder.new(q)
	var d := dims_of(rec)
	var ce := _center_extents(d)
	var center: Vector3 = ce[0]
	var size: Vector3 = ce[1]
	b.anchor_at("mount", Vector3.ZERO)
	if d["shape"] != "none":
		var zone: String = d["zone"]
		var m := b.mb(zone)
		if d["shape"] == "cyl":
			m.add_cyl(size.y * 0.5, center.x - size.x * 0.5, center.x + size.x * 0.5, Transform3D(Basis.IDENTITY, Vector3(0, center.y, center.z)), 0.0015, 24)
		else:
			m.add_box(size, minf(0.004, minf(size.y, size.z) * 0.15), Transform3D(Basis.IDENTITY, center))
		# a slim tinted stripe so categories read at a glance (the finish colours the main body)
	b.meta["tint"] = d["tint"]
	b.meta["size"] = size
	var sa := slot_anchors(rec)
	for a in sa:
		b.anchors[a] = sa[a]
	return b

## Estimated slot positions on the category's box: anchor name -> Transform3D.
static func slot_anchors(rec: Dictionary) -> Dictionary:
	var out := {}
	var ce := _center_extents(dims_of(rec))
	var center: Vector3 = ce[0]
	var size: Vector3 = ce[1]
	var cat: String = rec["category"]
	for s in PartDB.slots_of(rec["id"]):
		var frac: Array = SLOT_FRAC.get(s["id"], [0.0, 1.0, 0.0])
		if cat == "extender" and rec["id"].begins_with("ext_bundle"):
			frac = _bundle_frac(s["id"])
		var cap: int = int(s["offer"].get("capacity", 1))
		var u: float = frac[0]
		if cap > 1:
			u = lerpf(-0.6, 0.6, float(s["pos"] - 1) / float(cap - 1))
		var pos := center + Vector3(u * size.x * 0.5, frac[1] * size.y * 0.5, frac[2] * size.z * 0.5)
		if cat == "extender" and rec["id"].begins_with("ext_bundle"):
			pos = _bundle_pos(s["id"])
		out[s["anchor"]] = Transform3D(_face_basis(s["offer"]["type"], frac), pos)
	return out

## Rail parts (accessory, foregrip) are modelled standing on their mount, so the slot turns local +Y away from the host.
static func _face_basis(slot_type: String, frac: Array) -> Basis:
	if slot_type in ["accessory", "foregrip"]:
		if absf(frac[2]) >= 1.0:
			return Basis(Vector3.RIGHT, PI * 0.5 * signf(frac[2]))
		if frac[1] <= -1.0:
			return Basis(Vector3.RIGHT, PI)
	return Basis.IDENTITY

static func _bundle_frac(_id: String) -> Array:
	return [0.0, 0.0, 0.0]

static func _bundle_pos(slot_id: String) -> Vector3:
	match slot_id:
		"barrel": return Vector3(0.0, 0.0, 0.0)
		"chamber": return Vector3(-0.03, 0.0, 0.0)
		"pin": return Vector3(-0.08, 0.0, 0.0)
		"feed": return Vector3(-0.09, -0.032, 0.0)
	return Vector3.ZERO
