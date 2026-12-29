#!/usr/bin/env python3
"""Compile the Part 5 catalog tables of docs/design/HANDOFF.md into content/base/ JSON.

Usage: python3 tools/import_catalog.py [HANDOFF.md]

Writes content/base/data/{calibers,loads,effects,patterns}.json, content/base/parts/<category>/<family>.json
and content/base/data/ids.lock.json (append-only uid table; existing uids are never changed).
Every row of a catalog table becomes one record, following the "Fit and tags (data)" grammar of the catalogs.
Rows or fragments the grammar cannot place are kept as `deferred` text so nothing is silently lost, and the
import report lists them. Hand-authored shared tables (stats, slots, standards, shared_models, presets, migrations, ...)
and hand-written part files (content/base/parts/<category>/detailed_*.json) are not touched.
"""
import json, os, re, sys, collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from catalog_fixes import FIXES, STATE_TAGS, WORDS, open_up

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "docs/design/HANDOFF.md")
OUT = os.path.join(ROOT, "content/base")
STATS = {"damage", "fire_rate", "velocity", "spread", "recoil_v", "recoil_h", "range", "penetration", "noise",
         "heat_gain", "durability", "reliability", "magazine_size", "reload_time", "weight", "handling",
         "steadiness", "complexity", "price"}
AUTHORED = "detailed_"      # part files with this prefix are hand-written; the importer never touches them
PREFIX_CAT = {
    "rcv": "receiver", "brl": "barrel", "chb": "chamber", "pin": "firing_pin", "feed": "feed", "mag": "magazine",
    "mz": "muzzle_device", "hg": "handguard", "stk": "stock", "chk": "cheek_rest", "btp": "butt_pad", "grp": "grip",
    "fgp": "foregrip", "rcov": "rail_cover", "opt": "optic", "mnt": "optic_mount", "ret": "reticle", "bolt": "bolt",
    "gas": "gas_system", "spr": "recoil_spring", "buf": "buffer", "trg": "trigger_group", "saf": "selector",
    "chg": "charging_handle", "rel": "bolt_release", "lgt": "light", "lsr": "laser", "bpd": "bipod", "sln": "sling",
    "acc": "accessory", "ext": "extender", "ejp": "ejection_port",
}
FAMILY_BASE = {  # glossary catalog 0.9: ballistic baselines per caliber family
    "rim": ("rim_small", 2.6, 0.10, 0.30, 0.00060, 4, "std", [0.9, 1.1]),
    "pistol": ("std_pistol", 8.0, 0.32, 1.00, 0.00065, 8, "std", [0.9, 1.1]),
    "smg": ("std_smg", 5.5, 0.30, 1.10, 0.00055, 12, "std", [0.9, 1.1]),
    "inter": ("std_mid", 4.0, 1.60, 1.75, 0.00042, 24, "std", [0.8, 1.1]),
    "full": ("std_full", 9.5, 3.00, 2.40, 0.00036, 32, "std", [0.8, 1.1]),
    "mag": ("std_mag", 12.0, 1.90, 2.00, 0.00050, 36, "plus_p", [0.9, 1.2]),
    "shot": ("std_shell", 28.0, 1.80, 1.20, 0.00090, 6, "std", [0.9, 1.1]),
    "special": ("std_special", 5.0, 0.20, 0.50, 0.00070, 4, "std", [0.9, 1.1]),
}
report = collections.Counter()
warnings = []


def warn(rid, msg):
    warnings.append(f"{rid}: {msg}")
    report["warn"] += 1


def split_top(s, sep=";"):
    out, depth, bt, cur = [], 0, False, ""
    for ch in s:
        if ch == "`":
            bt = not bt
        if not bt:
            if ch in "[{(":
                depth += 1
            elif ch in "]})":
                depth -= 1
        if ch == sep and depth == 0 and not bt:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def num(s):
    s = s.strip().replace("+", "")
    f = float(s)
    return int(f) if f == int(f) and "." not in s else f


def bt(s):
    return re.findall(r"`([^`]*)`", s)


def jload(s):
    try:
        return json.loads(s)
    except Exception:
        return None


# ---------------------------------------------------------------- wording and settings
LESS_MORE = {"recoil", "noise", "weight", "muzzle flash", "heat", "spread", "glow"}


def plain(text):
    """Player-facing text without the design tables' shorthand: `Acc +1` -> `accuracy +1`, `Rec -` -> `less recoil`."""
    if not text:
        return text
    t = re.sub(r"\s*\((?:deferred|D|stored as|needs)[^)]*\)|\s*\(trick-reload minigame\)", "", text)
    t = re.sub(r"`(cal_[a-z]+)`", lambda m: CAL_NAMES.get(m.group(1), m.group(1)), t)
    t = re.sub(r"`fam:([a-z]+)`|\bfam:([a-z]+)", lambda m: FAM_NAMES.get(m.group(1) or m.group(2), "") + " ammo", t)
    t = t.replace("`", "")
    for k in sorted(WORDS, key=len, reverse=True):
        w = WORDS[k]

        def run(m, w=w):
            many = len(m.group(1)) > 1
            up = m.group(1)[0] == "+"
            if w in LESS_MORE:
                return ("much " if many else "") + ("more " if up else "less ") + w
            return ("much " if many else "") + ("better " if up else "worse ") + w
        t = re.sub(r"\b" + k + r" ?(\++|-+)(?![\d+-])", run, t)
        t = re.sub(r"\b" + k + r" ?([+-]\d)", w + r" \1", t)
        if k not in ("Cap", "Con", "Hot", "Sig", "Vis", "Pen", "Rate", "ER", "Dur"):
            t = re.sub(r"\b" + k + r"\b", w, t)
    # shorthand inside a sentence; the ability's name before the colon stays as written
    head, colon, rest = t.partition(": ")
    if not colon:
        head, rest = "", t
    for k, w in {"Fam Rim": "rimfire", "Fam Shot": "shotgun shells", "Con": "concealment", "Dur": "durability", "Cap": "capacity", "Pen": "penetration",
                 "THR-S": "small-thread muzzle devices", "Well-S": "small wells", "Well-R": "rifle wells", "Mobility": "mobility"}.items():
        rest = re.sub(r"(?<![-\w])" + k + r"(?= |,|\.|;|$|[+-]\d)(?! that holds)", w, rest)
    rest = re.sub(r"(?<=[a-z])([+-]\d)", r" \1", rest)
    t = head + colon + rest
    return t[:1].upper() + t[1:]


CAL_NAMES = {}
FAM_NAMES = {"rim": "rimfire", "pistol": "pistol", "smg": "submachine gun", "inter": "intermediate", "full": "full-power", "mag": "magnum",
             "shot": "shotgun", "special": "special"}


def parse_settings(text, label, rid):
    """`settings [...]` of a row: each setting's modifiers become records; `@key=value` is a live state."""
    raw = jload(text)
    if not isinstance(raw, list):
        warn(rid, "settings cell cannot be read")
        return None
    out = []
    for s in raw:
        r = {"id": s["id"], "label": s.get("label") or s["id"].replace("_", " ").capitalize()}
        if s.get("default"):
            r["default"] = True
        for k in ("class", "family", "link", "span", "length_add_mm", "mass_kg"):
            if k in s:
                r[k] = s[k]
        mods, notes = [], []
        for m in s.get("modifiers", []):
            m2 = re.match(r"^([a-z_]+) (add|mul_pct|set) ([+-]?[\d.]+)(?: @([a-z_]+)=([a-z_:]+))?$", m)
            if m2 and m2.group(1) in STATS:
                rec = {"stat": m2.group(1), "op": m2.group(2), "value": num(m2.group(3)), "label": label}
                if m2.group(4):
                    v = m2.group(5)
                    rec["state"] = {m2.group(4): {"ne": v[3:]} if v.startswith("ne:") else v}
                mods.append(rec)
            else:
                notes.append(m)
        if mods:
            r["modifiers"] = mods
        if notes:
            r["deferred"] = notes
        out.append(r)
    if not any(s.get("default") for s in out):
        out[0]["default"] = True
    return out


def apply_fix(rec):
    f = FIXES.get(rec["id"])
    if not f:
        open_up(rec)
        return
    used_fixes.add(rec["id"])
    for k in ("requires", "requires_any", "forbids", "fits", "ammo", "desc", "special", "modifiers", "settings", "wells"):
        if k in f:
            rec[k] = json.loads(json.dumps(f[k]))
    rec.setdefault("tags", [])
    rec["tags"] = [t for t in rec["tags"] if t != "tag"]
    rec["tags"] += [t for t in f.get("tags+", []) if t not in rec["tags"]]
    rec["tags"] = [t for t in rec["tags"] if t not in f.get("tags-", [])]
    if "modifiers+" in f:
        rec["modifiers"] = rec.get("modifiers", []) + json.loads(json.dumps(f["modifiers+"]))
    for k, key in (("ammo_accepts+", "accepts"), ("ammo_families+", "accepts_families")):
        if k in f:
            rec["ammo"][key] = rec["ammo"].get(key, []) + f[k]
    if "offers+" in f or "offers-" in f:
        offs = {o["id"]: o for o in rec.get("offers", [])}
        for o in f.get("offers+", []):
            offs[o["id"]] = {**offs.get(o["id"], {}), **json.loads(json.dumps(o))}
        rec["offers"] = [o for o in offs.values() if o["id"] not in f.get("offers-", [])]
    rec.update(json.loads(json.dumps(f.get("set", {}))))
    open_up(rec)


used_fixes = set()


# ---------------------------------------------------------------- table scan
def scan_tables(lines, start):
    """Yield (heading_stack, header_cols, [row cells]) for every markdown table after `start`."""
    heads = {}
    i = start
    n = len(lines)
    while i < n:
        l = lines[i]
        m = re.match(r"^(#{1,6}) (.*)", l)
        if m:
            heads[len(m.group(1))] = m.group(2).strip()
            for k in list(heads):
                if k > len(m.group(1)):
                    del heads[k]
        if l.startswith("|") and i + 1 < n and re.match(r"^\|[-| :]+\|\s*$", lines[i + 1]):
            hdr = [c.strip() for c in l.strip().strip("|").split("|")]
            rows = []
            j = i + 2
            while j < n and lines[j].startswith("|"):
                rows.append((j + 1, [c.strip() for c in split_cells(lines[j])]))
                j += 1
            yield dict(heads), hdr, rows
            i = j
            continue
        i += 1


def split_cells(line):
    """Split a table row on ' | ', ignoring pipes inside backticks."""
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    out, cur, bt_ = [], "", False
    for ch in s:
        if ch == "`":
            bt_ = not bt_
        if ch == "|" and not bt_:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return out


# ---------------------------------------------------------------- modifiers cell
def clean_when(rec):
    """Conditions on things only the range knows become live states; a scope is one word."""
    w = rec.get("when")
    if not w:
        return
    if "scope" in w:
        w["scope"] = w["scope"].split()[0]
    for k in ("has", "none"):
        v = w.get(k)
        tag = v if isinstance(v, str) else (v[0] if isinstance(v, list) and len(v) == 1 else None)
        if tag in STATE_TAGS:
            name, val = STATE_TAGS[tag]
            rec["state"] = {name: val if k == "has" else not val}
            del rec["when"]
            return


def parse_modifiers(cell, label, rid):
    mods, blocks, tags, deferred, cond = [], {}, [], [], []
    for tok in split_top(cell):
        t = tok.strip().strip("`").strip()
        if not t or t.lower() in ("none", "-"):
            continue
        m = re.match(r"^([a-z_]+)\s+(set|add|mul_pct|clamp)\s+([+-]?\d+(?:\.\d+)?)\s*(.*)$", t)
        if m and m.group(1) in STATS:
            rec = {"stat": m.group(1), "op": m.group(2), "value": num(m.group(3)), "label": label}
            rest = m.group(4).strip()
            for key in ("state", "when", "stack_group", "synergy"):
                mm = re.search(key + r"\s+(\{.*\}|[a-z_:]+)", rest)
                if mm:
                    v = jload(mm.group(1)) if mm.group(1).startswith("{") else mm.group(1)
                    if key in ("when", "state") and not isinstance(v, dict):
                        continue                          # prose ("... when the ..."), not a condition
                    if v is not None:
                        rec[key] = v
            clean_when(rec)
            mods.append(rec)
            continue
        if t.startswith("settings ") and t.rstrip("`").endswith("]"):
            blocks["settings"] = parse_settings(t[9:].rstrip("`"), label, rid)
            if blocks["settings"] is None:
                del blocks["settings"]
            continue
        m = re.match(r"^(physics|handling|cycle|light|power|extra|economy|malf|fx|optic|settings|novelty|ammo)\.?([a-z_.]*)\s*(.*)$", t)
        if m and (m.group(2) or m.group(3)):
            blk, key, rest = m.group(1), m.group(2), m.group(3).strip()
            val = None
            st = None
            ms = re.search(r"\s(state|when)\s+(\{.*\})\s*$", rest)
            if ms:
                st = {ms.group(1): jload(ms.group(2))}
                rest = rest[: ms.start()].strip()
            if rest.startswith("{") or rest.startswith("["):
                val = jload(rest)
            elif re.match(r"^x\d", rest):
                val = float(rest[1:].split()[0])
            elif re.match(r"^[+-]?\d+(\.\d+)?$", rest):
                val = num(rest)
            elif rest in ("true", "false"):
                val = rest == "true"
            elif re.match(r"^[a-z_\"]+$", rest.strip('"')) and rest:
                val = rest.strip('"')
            if not key and isinstance(val, dict):
                blocks.setdefault(blk, {}).update(val)
                continue
            if not key and blk == "fx":
                mm = re.match(r"^([a-z_]+)\s+([+-]?\d+)", rest)
                if mm:
                    blocks.setdefault("fx", {})[mm.group(1)] = num(mm.group(2))
                    continue
            if key and val is not None:
                if st:
                    cond.append({"path": f"{blk}.{key}", "value": val, **st})
                else:
                    d = blocks.setdefault(blk, {})
                    parts = key.split(".")
                    for p in parts[:-1]:
                        d = d.setdefault(p, {})
                    d[parts[-1]] = val
                continue
        m = re.match(r"^fx\s+([a-z_]+)\s+([+-]\d+)", t)
        if m:
            blocks.setdefault("fx", {})[m.group(1)] = num(m.group(2))
            continue
        m = re.match(r"^provides\s+`?([a-z0-9_:]+)`?", t)
        if m:
            tags.append(m.group(1))
            continue
        deferred.append(t)
    return mods, blocks, tags, cond, deferred


# ---------------------------------------------------------------- fit cell
def parse_entry_list(s):
    """Parse a list of slot entries: `id`/`std` (type `t`, capacity N, ...) separated by top-level commas."""
    out = []
    s = re.sub(r"\)(?: x\d+)? and (?=`)", "), ", s)
    for ent in split_top(s, ","):
        ent = ent.strip()
        if not ent:
            continue
        m = re.match(r"^`([a-z0-9_]+(?:`,\s*`[a-z0-9_]+)*)`(?:\s*/\s*`([a-z0-9_]+)`)?\s*(.*)$", ent)
        if not m:
            continue
        ids = [x for x in re.findall(r"[a-z0-9_]+", m.group(1))]
        std = m.group(2)
        rest = m.group(3)
        d = {"type": None, "standard": std, "capacity": 1, "role": None}
        pm = re.match(r"^\((.*)\)", rest)
        inner = pm.group(1) if pm else rest
        mt = re.search(r"type `([a-z_]+)`", inner)
        if mt:
            d["type"] = mt.group(1)
        mt = re.search(r"standard `([a-z_]+)`", inner)
        if mt:
            d["standard"] = mt.group(1)
        mt = re.search(r"capacity (\d+)", inner)
        if mt:
            d["capacity"] = int(mt.group(1))
        mt = re.search(r"role `([a-z_]+)`", inner)
        if mt:
            d["role"] = mt.group(1)
        mt = re.search(r"positions (\[[^\]]*\])", inner)
        if mt:
            d["positions"] = jload(mt.group(1))
        mt = re.search(r"also_accepts (\[[^\]]*\])", inner)
        if mt:
            d["also_accepts"] = jload(mt.group(1))
        mt = re.search(r"condition: `([a-z_:]+)` on the (fire unit|host|build)", inner)
        if mt:
            d["condition"] = {"requires": [mt.group(1)], "scope": {"fire unit": "fire_unit"}.get(mt.group(2), mt.group(2))}
        for sid in ids:
            e = dict(d)
            e["id"] = sid
            out.append(e)
    return out


def parse_fit(cell, rec, rid):
    toks = split_top(cell)
    mode = None
    ammo = rec.setdefault("ammo", {})
    for tok in toks:
        t = tok.strip()
        tl = t.lstrip("`")
        mk = re.match(r"^`?kind`? `([a-z]+)`, subtype `([a-z_]+)`(?:, pref[^:]*)?:?\s*(.*)$", t)
        if mk:
            rec["kind"] = mk.group(1)
            rec["subtype"] = mk.group(2)
            t = mk.group(3).strip()
            tl = t
            if not t:
                continue
        if t == "`receiver`":
            continue
        m = re.match(r"^fits `([a-z_]+)`/`([a-z_0-9]+)`(.*)$", t)
        if m:
            f = {"type": {"bayonet": "bayonet_mount"}.get(m.group(1), m.group(1)), "standard": m.group(2), "also_fits": []}
            r = m.group(3)
            mm = re.search(r"also_fits (\[[^\]]*\])", r)
            if mm:
                f["also_fits"] = jload(mm.group(1)) or []
            mm = re.search(r"roles (\[[^\]]*\])", r)
            if mm:
                f["roles"] = jload(mm.group(1)) or []
            rec["fits"] = f
            continue
        m = re.match(r"^fits `([a-z_]+)`$", t)
        if m:
            rec["fits"] = {"type": m.group(1), "standard": "", "also_fits": []}
            continue
        m = re.match(r"^(mass_kg|rarity|complexity|span|price|class|fire_unit_slots|weight_ref|length_mm|length_add_mm)\s+`?([a-z0-9_.+-]+)`?$", t)
        if m:
            k, v = m.group(1), m.group(2)
            if k in ("class",):
                rec["class"] = v
            elif k == "length_mm":
                ammo["length_mm"] = num(v)
            elif k == "length_add_mm":
                rec.setdefault("extra", {})["length_add_mm"] = num(v)
            else:
                try:
                    rec[k] = num(v)
                except ValueError:
                    pass
            continue
        m = re.match(r"^price x([0-9.]+)", t)
        if m:
            rec["price_mult"] = float(m.group(1))
            continue
        m = re.match(r"^class `([a-z]+)`", t)
        if m:
            rec["class"] = m.group(1)
            continue
        m = re.match(r"^(?:ammo[:.] ?)?(accepts_families|accepts|also_families)[: ]\s*`?(\[[^\]]*\])`?", t)
        if m:
            ammo[m.group(1)] = jload(m.group(2)) or []
            mode = "ammo"
            continue
        m = re.match(r"^ammo\.accepts:? `([a-z_0-9, `]+)`", t)
        if m:
            ammo["accepts"] = re.findall(r"[a-z0-9_]+", m.group(1))
            mode = "ammo"
            continue
        m = re.match(r"^ammo: accepts: `([a-z_0-9]+)`", t)
        if m:
            ammo["accepts"] = [m.group(1)]
            continue
        m = re.search(r"also_families: `?\[?\"?([a-z, \"]+)", t)
        if m and "ammo" in t:
            ammo["also_families"] = re.findall(r"[a-z]+", m.group(1))
            continue
        m = re.search(r"ammo\.accepts: `([a-z0-9_]+)`", t)
        if m:
            ammo["accepts"] = [m.group(1)]
            mm = re.search(r"also_families: `?([a-z]+)", t)
            if mm:
                ammo["also_families"] = [mm.group(1)]
            continue
        m = re.match(r"^(pressure_rating|bore)\s+([a-z_+]+)$", t)
        if m:
            ammo[m.group(1)] = m.group(2)
            continue
        m = re.match(r"^`?ammo\.multi`?:? ?(null|`?\{.*\}`?)", t)
        if m:
            continue
        if re.match(r"^ammo: accepts `", t):
            ammo["accepts"] = re.findall(r"cal_[a-z0-9_]+", t)
            continue
        if re.match(r"^ammo: ", t):
            m2 = re.search(r"accepts_families `?(\[[^\]]*\])", t)
            if m2:
                ammo["accepts_families"] = jload(m2.group(1)) or []
            continue
        m = re.match(r"^(requires|forbids|requires_any)\s*(?:\(scope `?([a-z_]+)`?\))?:?\s*(.*)$", t)
        if m:
            key, scope, rest = m.group(1), m.group(2), m.group(3)
            sc2 = re.search(r"\(scope `?([a-z_]+)`?\)", rest)
            if sc2:
                scope = scope or sc2.group(1)
                rest = re.sub(r"\(scope `?[a-z_]+`?\)", "", rest)
            if key == "requires" and re.match(r"^\s*:?\s*any of\b", rest):
                key, rest = "requires_any", re.sub(r"^\s*:?\s*any of", "", rest)
            tags = re.findall(r"`([a-z0-9_:]+)`", rest)
            if not tags and re.fullmatch(r"\s*[a-z0-9_:]+(\s*,\s*[a-z0-9_:]+)*\s*", rest):      # receivers write them bare
                tags = re.findall(r"[a-z0-9_:]+", rest)
            entries = [{"tag": x, "scope": scope} if scope and scope != "build" else x for x in tags]
            rec.setdefault(key, []).extend(entries)
            continue
        m = re.match(r"^provides:? (.*)$", t)
        if m:
            if "(loader)" in t:
                continue
            rec.setdefault("tags", [])
            for x in re.findall(r"`([a-z0-9_:]+)`", m.group(1)):
                if x not in rec["tags"] and x != "tag":          # "tag" is the word, not a tag
                    rec["tags"].append(x)
            continue
        m = re.match(r"^offers(?: beyond the class set)?:? (.*)$", t)
        if m:
            rec.setdefault("offers", []).extend(parse_entry_list(m.group(1)))
            continue
        if re.match(r"^`[a-z0-9_]+`", t) and ("(type" in t or "/`" in t):
            rec.setdefault("offers", []).extend(parse_entry_list(t))
            continue
        m = re.match(r"^slot `([a-z_]+)` also accepts (\[[^\]]*\])", t)
        if m:
            rec.setdefault("slot_also", {})[m.group(1)] = jload(m.group(2)) or []
            continue
        m = re.match(r"^cycle\.modes (\[[^\]]*\])", t)
        if m:
            rec["cycle"] = {"modes": jload(m.group(1)) or []}
            continue
        m = re.match(r"^base_stats: class set `([a-z]+)`", t)
        if m:
            rec["base_stats_class"] = m.group(1)
            continue
        m = re.match(r"^(no slot|net unit slots|net slot)", t)
        if m:
            rec.setdefault("deferred", []).append(t)
            continue
        m = re.match(r"^(overlay: .*|id = .*|on base barrels.*|mass x[0-9.]+)", t)
        if m:
            rec.setdefault("overlay_notes", []).append(t)
            if t.startswith("mass x"):
                rec["mass_mult"] = float(t[6:])
            continue
        if t:
            rec.setdefault("deferred", []).append(t)
            report["fit_deferred"] += 1
    if not ammo:
        rec.pop("ammo", None)


# ---------------------------------------------------------------- build records
def slug_family(heading, prefix):
    s = re.sub(r"`[^`]*`", "", heading)
    s = re.sub(r"^[0-9. ]+", "", s)
    s = re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")
    return f"{prefix}_{s}"[:48]


ID_TYPE = {"gas": "gas_system", "pin": "firing_pin", "magwell": "magazine_well", "cheek": "cheek_rest", "bayonet": "bayonet_mount",
           "rail_top": "optic_mount", "spring": "recoil_spring", "base": "magazine_base", "follower": "mag_follower",
           "catch": "mag_catch", "acc": "accessory", "reticle": "accessory", "opt_acc": "accessory", "piggy": "optic",
           "sight_front": "optic", "sight_rear": "optic", "module": "behavior_module", "light_socket": "accessory",
           "foregrip": "foregrip", "feed": "feed", "span": "accessory"}


def default_type(i):
    if i in ID_TYPE:
        return ID_TYPE[i]
    if i.startswith("rail_"):
        return "accessory"
    if re.match(r"^aux_\d+$", i):
        return "aux"
    if re.match(r"^fu_\d+$", i):
        return "fire_unit"
    return i


ROLE = {"rail_side_l": "rail_side", "rail_side_r": "rail_side", "rail_under2": "rail_under"}      # the roles parts ask for


def normalize_offer(o, owner_id):
    t = o.get("type") or default_type(o["id"])
    std = o.get("standard") or ("rail_m" if o["id"].startswith("rail_") else "")
    out = {"id": o["id"], "type": t, "standard": std, "rule": "optional", "capacity": o.get("capacity", 1),
           "anchor": "slot_" + o["id"], "role": ROLE.get(o.get("role") or o["id"], o.get("role") or o["id"])}
    for k in ("positions", "also_accepts", "condition"):
        if k in o:
            out[k] = o[k]
    return out


def build_part(cells, hdr, heads, lineno, state):
    idx = {h: i for i, h in enumerate(hdr)}
    name = cells[idx["Name"]].strip("`")
    rid = cells[idx["Id"]].strip("`")
    rec = {"id": rid, "name": name, "desc": cells[idx["Identity"]] if "Identity" in idx else ""}
    if "Impl" in idx:
        rec["impl"] = cells[idx["Impl"]]
    mods, blocks, tags, cond, deferred = parse_modifiers(cells[idx["Modifiers (data)"]], name, rid)
    rec["modifiers"] = mods
    for k, v in blocks.items():
        rec[k] = v
    if cond:
        rec["conditional_blocks"] = cond
    rec["tags"] = list(tags)
    if deferred:
        rec["deferred"] = deferred
    parse_fit(cells[idx["Fit and tags (data)"]], rec, rid)
    if "special" in idx:
        pass
    if "Special" in idx and cells[idx["Special"]].lower() != "none":
        rec["special"] = cells[idx["Special"]]
    return rec


def finish_record(rec, section, heads, state):
    rid = rec["id"]
    pre = rid.split("_")[0]
    if rid.startswith("acc_opt_") or rid.startswith("acc_mag_"):
        pre = "acc"
    cat = PREFIX_CAT.get(pre)
    if rid.startswith("mag_") and rec.get("fits", {}).get("type") in ("loader", "magazine_base", "mag_follower", "mag_spring", "mag_catch"):
        cat = "magazine"
    if not cat:
        warn(rid, "unknown prefix")
        cat = "accessory"
    rec["category"] = cat
    rec.setdefault("kind", "part")
    rec.setdefault("tags", [])
    rec.setdefault("requires", [])
    rec.setdefault("forbids", [])
    rec.setdefault("requires_any", [])
    rec["scope"] = "build"
    # normalise offers
    offs = []
    seen = set()
    for o in rec.get("offers", []):
        n = normalize_offer(o, rid)
        if n["id"] in seen:
            continue
        seen.add(n["id"])
        offs.append(n)
    offs = [o for o in offs if o["id"] != "span"]
    if cat == "barrel" and "fixed_front_post" not in rec.get("tags", []) and "sight_front" not in seen:
        offs.append({"id": "sight_front", "type": "optic", "standard": "iron_f", "rule": "optional", "capacity": 1,
                     "anchor": "slot_sight_front", "role": "sight_front"})
    rec["offers"] = offs
    if cat == "barrel":                                    # a pinned device takes the muzzle for good (barrels catalog 0.4)
        for o in offs:
            if o["type"] == "muzzle" and o["standard"].startswith("thr_"):
                o["also_accepts"] = o.get("also_accepts", []) + ["pin_fixed"]
    if cat == "extender":                                  # a clip-on extender sits in the slot of the part it extends
        same = {o["type"] for o in offs}
        if rec.get("fits", {}).get("type") in same:
            rec["requires"] = [e for e in rec["requires"] if not (isinstance(e, dict) and e["scope"] == "host" and e["tag"].startswith("cat:"))]
    if "mass_kg" not in rec:
        rec["mass_kg"] = 0.1
        report["no_mass"] += 1
    rec.setdefault("rarity", 0)
    rec.setdefault("complexity", 1)
    rec.setdefault("span", 1)
    for k in ("desc", "special"):
        if k in rec:
            rec[k] = plain(rec[k])
    if cat != "receiver":
        apply_fix(rec)
        rec["modifiers"] = [m for m in rec.get("modifiers", []) if m["op"] == "set" or m["value"] != 0]      # "velocity +0" says nothing
    if "suppressor" in rec["tags"]:                        # the table counts noise in small steps; a can has to be worth its weight
        for m in rec.get("modifiers", []) + [m for x in rec.get("settings", []) for m in x.get("modifiers", [])]:
            if m["stat"] == "noise" and m["op"] == "add" and m["value"] < 0:
                m["value"] *= 2
    if "price" not in rec:
        price_by_worth(rec)
    return rec


# ---------------------------------------------------------------- price of the parts whose table has no Cost column
PRICE_BASE = {"barrel": 110, "muzzle_device": 60, "magazine": 20, "extender": 80, "accessory": 35}
WORTH = {"handling": 6, "range": 15, "noise": 14, "reliability": 8, "steadiness": 8, "velocity": 50, "durability": 10, "heat_gain": 4}
DOWN = {"spread", "recoil_v", "recoil_h", "noise", "heat_gain", "reload_time"}


def price_by_worth(rec):
    """A part costs more the more it does: its good changes count in full, its bad ones take a third off."""
    worth, rounds = 0.0, 0
    mods = rec.get("modifiers", [])
    if rec.get("settings"):                                # the position that does the most
        mods = mods + max((x.get("modifiers", []) for x in rec["settings"]), key=lambda l: sum(abs(m["value"]) for m in l), default=[])
    vertical = any(m["stat"] == "recoil_v" for m in mods)
    for m in mods:
        if m["op"] == "set":
            if m["stat"] == "magazine_size":
                rounds = m["value"]
            continue
        v = m["value"] / (WORTH.get(m["stat"], 8) if m["op"] == "add" else 20.0)
        if m["stat"] in DOWN:
            v = -v
        if m["stat"] == "recoil_h" and vertical:           # the pair counts once
            continue
        worth += (v if v > 0 else v / 3) * (0.4 if "state" in m or "when" in m else 1)
    worth = max(-1.5, min(worth, 8))
    base = PRICE_BASE.get(rec["category"], 60) + min(rounds, 60) * 0.9 + max(0, min(rounds, 500) - 60) * 0.4
    base += 90 * max(0, sum(1 for o in rec.get("offers", []) if o["type"] == "fire_unit") - 1)
    rec["price_guessed"] = True
    rec["price"] = max(5, int(round(base * (1 + 0.35 * worth) / 5.0)) * 5)
    if rec["rarity"] == 0:
        rec["rarity"] = 3 if worth >= 4.5 else 2 if worth >= 3 else 1 if worth >= 1.5 else 0


# ---------------------------------------------------------------- receivers
CLASS_SET = {  # glossary platforms 0.5/0.6
    "rifle": dict(well="well_r", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b", "hg_heavy"]), grip="grip_a", chg=True, rel=True, bolt=True, port=True, buf=True),
    "carbine": dict(well="well_r", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b"]), grip="grip_a", chg=True, rel=True, bolt=True, port=True, buf=True),
    "dmr": dict(well="well_r", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b", "hg_heavy"]), grip="grip_a", chg=True, rel=True, bolt=True, port=True, buf=True),
    "smg": dict(well="well_p", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b"]), grip="grip_a", chg=True, rel=True, bolt=True, port=True, buf=True),
    "support": dict(well="well_h", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b", "hg_heavy"]), grip="grip_a", chg=True, rel=False, bolt=True, port=True, buf=True),
    "bolt": dict(well="well_r", stock="stk_a", stock_also=[], hg=("hg_a", ["hg_b"]), grip=None, chg=False, rel=False, bolt=True, port=True, buf=False),
    "shotgun": dict(well=None, stock="stk_s", stock_also=["stk_a"], hg=None, grip=None, chg=False, rel=False, bolt=True, port=True, buf=False),
    "lever": dict(well=None, stock="stk_s", stock_also=["stk_a"], hg=None, grip=None, chg=False, rel=False, bolt=True, port=True, buf=False),
    "pistol": dict(well="well_s", stock=None, stock_also=[], hg=None, grip="grip_p", chg=False, rel=True, bolt=True, port=True, buf=False),
    "revolver": dict(well=None, stock=None, stock_also=[], hg=None, grip="grip_p", chg=False, rel=False, bolt=False, port=False, buf=False),
    "exotic": dict(well="well_s", stock="stk_a", stock_also=[], hg=None, grip="grip_a", chg=True, rel=True, bolt=True, port=True, buf=False),
}
CLASS_BASE = {  # weight_ref, fire_rate, spread, recoil_v, recoil_h, range, noise, heat, durability, reliability, handling, steadiness, reload
    "rifle": (3.0, 600, 6.0, 40, 12, 55, 70, 30, 80, 86, 70, 50, 2.4, ["semi", "auto"], "gas", 0.90, 450),
    "carbine": (2.8, 650, 6.5, 38, 12, 48, 70, 30, 78, 78, 76, 46, 2.3, ["semi"], "gas", 0.80, 400),
    "pistol": (1.0, 450, 9.0, 34, 14, 32, 62, 24, 75, 80, 88, 36, 1.9, ["semi"], "blowback", 0.35, 220),
    "revolver": (1.1, 180, 7.5, 44, 16, 36, 76, 18, 90, 92, 84, 40, 4.5, ["semi"], "manual", 0.55, 300),
    "smg": (2.2, 800, 8.0, 30, 12, 34, 66, 34, 72, 74, 80, 44, 2.2, ["semi", "auto"], "blowback", 0.70, 350),
    "shotgun": (3.4, 240, 22.0, 55, 14, 25, 85, 20, 85, 80, 64, 44, 3.0, ["manual"], "pump", 1.20, 380),
    "bolt": (3.8, 50, 3.0, 55, 10, 80, 80, 20, 90, 88, 58, 62, 3.2, ["manual"], "manual", 1.30, 500),
    "lever": (3.0, 90, 5.5, 42, 11, 50, 72, 20, 85, 84, 68, 66, 3.4, ["manual"], "lever", 1.10, 420),
    "dmr": (4.2, 180, 3.8, 42, 10, 70, 72, 28, 80, 80, 60, 58, 2.6, ["semi"], "gas", 1.40, 650),
    "support": (8.0, 700, 7.0, 36, 14, 55, 78, 38, 90, 70, 38, 56, 6.5, ["auto"], "gas", 3.00, 900),
    "exotic": (3.0, 400, 6.0, 30, 10, 50, 60, 30, 70, 70, 70, 50, 2.5, ["semi"], "manual", 1.00, 800),
}
STAT_KEYS = ["fire_rate", "spread", "recoil_v", "recoil_h", "range", "noise", "heat_gain", "durability", "reliability",
             "handling", "steadiness", "reload_time"]


def build_receiver(rec):
    cls = rec.get("class") or rec.pop("base_stats_class", "rifle")
    rec["class"] = cls
    cs = CLASS_SET.get(cls, CLASS_SET["rifle"])
    cb = CLASS_BASE[cls]
    rec["weight_ref"] = rec.get("weight_ref", cb[0])
    rec["base_stats"] = dict(zip(STAT_KEYS, cb[1:13]))
    rec.setdefault("cycle", {"modes": cb[13]})
    rec.pop("base_stats_class", None)
    tags = set(rec.get("tags", []))
    n_units = int(rec.get("fire_unit_slots", 1))
    rec["fire_unit_slots"] = n_units

    def slot(id_, type_, std, rule="optional", cap=1, role=None, also=None, **kw):
        s = {"id": id_, "type": type_, "standard": std, "rule": rule, "capacity": cap, "anchor": "slot_" + id_, "role": role or id_}
        if also:
            s["also_accepts"] = also
        s.update(kw)
        return s

    base = []
    for n in range(1, n_units + 1):
        base.append(slot(f"fu_{n}", "fire_unit", "fu_a", "required" if n == 1 else "optional", 1, "unit"))
    # the catalog has no trg_p parts, so pistol-class slots also accept the common group (documented gap, decision log in docs/BUILD_NOTES.md)
    base.append(slot("trigger_group", "trigger_group", "trg_p" if cls in ("pistol", "revolver") else "trg_a", "required", 1, "trigger",
                     also=["trg_a"] if cls in ("pistol", "revolver") else None))
    base.append(slot("selector", "selector", "saf_a"))
    base.append(slot("spring", "recoil_spring", "spr_a"))
    base.append(slot("sight_rear", "optic", "iron_r"))
    base.append(slot("aux_1", "aux", "aux_s", role="aux_point"))
    if cs["well"]:
        base.append(slot("magwell", "magazine_well", cs["well"]))
    if cs["stock"]:
        base.append(slot("stock", "stock", cs["stock"], also=cs["stock_also"] or None))
    if cs["hg"]:
        base.append(slot("handguard", "handguard", cs["hg"][0], also=cs["hg"][1]))
    if cs["grip"]:
        base.append(slot("grip", "grip", cs["grip"]))
    if cs["chg"]:
        base.append(slot("charging_handle", "charging_handle", "chg_a", role="charging"))
    if cs["rel"]:
        base.append(slot("bolt_release", "bolt_release", "rel_a", role="release"))
    if cs["bolt"]:
        base.append(slot("bolt", "bolt", "bolt_a", "required"))
    if cs["port"]:
        base.append(slot("ejection_port", "ejection_port", "port_a", role="port"))
    if cs["buf"] and "layout:bullpup" not in tags:
        base.append(slot("buffer", "buffer", "buf_a"))
        tags.add("buf_tube")
    if "layout:bullpup" in tags:
        base = [b for b in base if b["id"] not in ("stock", "buffer")]
    # rails from tags
    ex = {o["id"]: o for o in rec.get("offers", [])}
    rails = []
    if "rail_top" in tags and "rail_top" not in ex:
        rails.append(slot("rail_top", "optic_mount", "rail_a", cap=3, role="rail_top", positions=["front", "mid", "rear"]))
    if "rail_side" in tags:
        rails.append(slot("rail_side_l", "accessory", "rail_m", role="rail_side"))
        rails.append(slot("rail_side_r", "accessory", "rail_m", role="rail_side"))
    if "rail_under" in tags and "rail_under" not in ex:
        rails.append(slot("rail_under", "accessory", "rail_m", role="rail_under"))
        if cls in ("rifle", "carbine", "dmr", "smg", "support", "bolt") and "foregrip" not in ex:
            rails.append(slot("foregrip", "foregrip", "rail_a"))
    if "rail_under2" in tags:
        rails.append(slot("rail_under2", "accessory", "rail_m", role="rail_under"))
    if "bayo_lug" in tags:
        rails.append(slot("bayonet", "bayonet_mount", "bayo_lug"))
    if "novelty_slot" in tags:
        rails.append(slot("novelty", "novelty", "aux_s", role="novelty"))
    if "cheek_slot" in tags:
        rails.append(slot("cheek", "cheek_rest", "chk_a", role="cheek"))
    if "light_ready" in tags:
        rails.append(slot("light_socket", "accessory", "rail_m", role="light_socket"))
    if "bipod_ready" in tags or "extender_host" in tags:
        rails.append(slot("aux_2", "aux", "aux_s", role="aux_point"))
    if "fu_bay" in tags:
        rails.append(slot("module", "behavior_module", "bm_a", role="module"))
    if "optic_integral" in tags:
        base = [b for b in base if b["id"] != "sight_rear"]
    elif cls in ("pistol", "revolver", "smg", "exotic"):   # direct-cut optic seat (optics catalog 0.5: offered by a slide or receiver)
        base.append(slot("optic_cut", "optic", "cut_s", role="optic_cut", also=["cut_m", "dovetail"]))
    else:
        base.append(slot("optic_cut", "optic", "cut_l", role="optic_cut", also=["cut_m", "dovetail"]))
    # row-specific offers (Fit cell) override same ids; slot_also adjusts
    merged = {s["id"]: s for s in base + rails}
    for k, o in ex.items():
        merged[k] = normalize_offer(o, rec["id"]) if k not in merged else {**merged[k], **{kk: vv for kk, vv in normalize_offer(o, rec["id"]).items() if kk not in ("rule", "anchor")}}
    for sid, also in rec.pop("slot_also", {}).items():
        if sid in merged:
            merged[sid]["also_accepts"] = also
    if rec.get("fits"):
        rec.pop("fits")
    for d in rec.get("deferred", []):                      # "no slot: `bolt`, `ejection_port`"
        if d.startswith("no slot"):
            for sid in re.findall(r"`([a-z_]+)`", d) or re.findall(r"[a-z_]{4,}", d.split(":", 1)[1]):
                merged.pop(sid, None)
                if sid == "buffer":
                    tags.discard("buf_tube")
    # The magazine sits in the fire unit's feed slot; the receiver only says which wells that slot takes (glossary 7.4).
    well = merged.pop("magwell", None)
    if well and "wells" not in rec:
        rec["wells"] = [well["standard"]] + well.get("also_accepts", [])
    rec["offers"] = list(merged.values())
    for u, fams in rec.get("ammo", {}).get("unit_families", {}).items():
        for o in rec["offers"]:
            if o["id"] == u:
                o["families"] = fams
    if cls == "smg" and "pistol" in rec.get("ammo", {}).get("accepts_families", []):
        rec["ammo"]["accepts_families"] = rec["ammo"]["accepts_families"] + ["smg"]
        tags.add("fam:smg")
    for e in rec["forbids"]:                               # a built-in sight rules out glass, not a plain front post
        if isinstance(e, dict) and e["tag"] == "cat:optic":
            e["tag"] = "optic_glass"
    rec["tags"] = sorted(tags | {f"class:{cls}"})
    if cls == "revolver":
        bundle_id = "ext_bundle_revolver"
    elif "layout:break_action" in tags or "layout:revolver" in tags:
        bundle_id = "ext_bundle_breech"
    elif "feed:belt" in tags:
        bundle_id = "ext_bundle_belt"
    elif "feed:tube" in tags or "feed:internal" in tags or (cls in ("shotgun", "lever") and "feed:box" not in tags and "feed:drum" not in tags):
        bundle_id = "ext_bundle_tube"
    else:
        bundle_id = "ext_bundle_std"
    rec["defaults"] = {f"fu_{n}": bundle_id for n in range(1, n_units + 1)}
    rec["complexity_budget"] = 100
    mass_ref = cb[15]
    rec.setdefault("mass_kg", mass_ref)
    apply_fix(rec)
    rec["tags"].sort()
    return rec


# ---------------------------------------------------------------- main
def main():
    lines = open(SRC, encoding="utf-8").read().split("\n")
    start = next(i for i, l in enumerate(lines) if l.startswith("# Part 5."))
    end = next(i for i, l in enumerate(lines) if l.startswith("# Appendix."))
    parts, calibers, loads, effects, extenders, patterns = [], [], [], [], [], []
    overlays = []
    for heads, hdr, rows in scan_tables(lines[start:end], 0):
        if "Name" not in hdr or "Id" not in hdr:
            continue
        heading = heads.get(5) or heads.get(4) or heads.get(3) or ""
        h4 = heads.get(4, "")
        idx = {h: i for i, h in enumerate(hdr)}
        if "Fit and tags (data)" in hdr:
            for ln, cells in rows:
                if len(cells) != len(hdr):
                    report["bad_cells"] += 1
                    continue
                rid = cells[idx["Id"]].strip("`")
                rec = build_part(cells, hdr, heads, ln, None)
                if rid.startswith("_") or "overlay_notes" in rec:
                    rec["overlay"] = True
                    rec["section"] = heading
                    overlays.append(rec)
                    continue
                rec["section"] = heading
                parts.append(rec)
        elif "Modifiers (data)" in hdr and "Tags (data)" in hdr:
            sec = (heads.get(3) or "").lower()
            for ln, cells in rows:
                if len(cells) != len(hdr):
                    report["bad_cells"] += 1
                    continue
                name = cells[idx["Name"]].replace("(built-in load)", "").strip().strip("`")
                rid = cells[idx["Id"]].strip("`")
                mods, blocks, _t, cond, deferred = parse_modifiers(cells[idx["Modifiers (data)"]], name, rid)
                tagcell = cells[idx["Tags (data)"]]
                rec = {"id": rid, "name": name, "desc": cells[idx["Identity"]], "modifiers": mods}
                rec.update(blocks)
                if cond:
                    rec["conditional_blocks"] = cond
                rec["impl"] = cells[idx["Impl"]] if "Impl" in idx else ""
                if "Special" in idx:
                    rec["special"] = cells[idx["Special"]]
                if "Power" in idx:
                    rec["power"] = cells[idx["Power"]]
                if "Cost x" in idx:
                    rec["cost_mult"] = cells[idx["Cost x"]]
                m = re.search(r"tags: ([^;]*)", tagcell)
                rec["tags"] = re.findall(r"`([a-z0-9_:]+)`", m.group(1)) if m else []
                m = re.search(r"needs: ([^;]*)", tagcell)
                if m:
                    rec["needs_text"] = m.group(1).strip()
                m = re.search(r"requires_families: ([^;]*)", tagcell)
                if m:
                    rec["requires_families"] = re.findall(r"fam:([a-z_]+)", m.group(1))
                if deferred:
                    rec["deferred"] = deferred
                if rid.startswith("cal_"):
                    fam = next((t[4:] for t in rec["tags"] if t.startswith("fam:")), "special")
                    rec["caliber_family"] = fam
                    b = FAMILY_BASE.get(fam, FAMILY_BASE["special"])
                    rec["ballistic"] = {"case_profile": b[0], "mass_g": b[1], "charge_g": b[2], "gas_k": b[3], "drag_k": b[4],
                                        "pen": b[5], "pressure_class": b[6], "power_band": b[7], "pellets": 1}
                    calibers.append(rec)
                elif rid.startswith("chb_"):
                    rec["_chamber_cells"] = cells
                    rec["section"] = heading
                    parts.append(build_chamber(rec, cells, idx))
                elif rid.startswith("load_"):
                    loads.append(rec)
                elif rid.startswith("fxe_"):
                    extenders.append(rec)
                elif rid.startswith("fx_"):
                    effects.append(rec)
                elif rid.startswith("pp_"):
                    patterns.append(rec)
        report["tables"] += 1
    CAL_NAMES.update({c["id"]: c["name"] for c in calibers})
    for rec in calibers + loads + patterns + effects + extenders:
        for k in ("desc", "special"):
            if rec.get(k):
                rec[k] = plain(rec[k])
    # --- overlays: apply as variants on the base barrels/magazines of the same file (kept as shared tables)
    write_all(parts, overlays, calibers, loads, effects, extenders, patterns)


def build_chamber(rec, cells, idx):
    rec.pop("_chamber_cells", None)
    tagcell = cells[idx["Tags (data)"]]
    out = dict(rec)
    out["category"] = "chamber"
    out["kind"] = "part"
    out["fits"] = {"type": "chamber", "standard": "fu_a", "also_fits": []}
    ammo = {"accepts": [], "multi": None}
    m = re.search(r"ammo\.accepts: ((?:`[a-z0-9_]+`,? ?)+)", tagcell)
    if m:
        ammo["accepts"] = re.findall(r"`([a-z0-9_]+)`", m.group(1))
    m = re.search(r"accepts_families: (`?\[[^\]]*\]`?)", tagcell)
    if m:
        ammo["accepts_families"] = re.findall(r"[a-z@]+", m.group(1))
    m = re.search(r"ammo\.also_families: `?\[?\"?([a-z, \"]+)", tagcell)
    if m:
        ammo["also_families"] = re.findall(r"[a-z]+", m.group(1))
    if len(ammo["accepts"]) >= 2 or "multi" in tagcell.lower() and "null" not in tagcell.split("multi")[-1][:8]:
        ammo["multi"] = {"switch_penalty": {"delay_s": 1.8, "handling": -1}}
    out["ammo"] = ammo
    out["tags"] = []
    out.setdefault("mass_kg", 0.05)
    out.setdefault("price", 80)
    out.setdefault("rarity", 0)
    out.setdefault("complexity", 1)
    out.setdefault("span", 1)
    out["offers"] = []
    out["requires"] = []
    out["forbids"] = []
    out["requires_any"] = []
    out["scope"] = "build"
    return out


def slug(s):
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")


def write_all(parts, overlays, calibers, loads, effects, extenders, patterns):
    lock_path = os.path.join(OUT, "data/ids.lock.json")
    lock = json.load(open(lock_path)) if os.path.exists(lock_path) else {"next_uid": 1000, "ids": []}
    known = {e["id"]: e for e in lock["ids"]}
    nxt = lock["next_uid"]
    authored = {r["id"] for d, _dirs, fns in os.walk(os.path.join(OUT, "parts")) for fn in fns
                if fn.startswith(AUTHORED) and fn.endswith(".json") for r in json.load(open(os.path.join(d, fn)))}

    def uid(id_, kind):
        nonlocal nxt
        if id_ not in known:
            known[id_] = {"id": id_, "kind": kind, "uid": nxt, "added_in": 1}
            nxt += 1
        return known[id_]["uid"]

    by_file = collections.defaultdict(list)
    seen = set()
    cat_counts = collections.Counter()
    for rec in parts:
        rid = rec["id"]
        if rid in seen:
            warn(rid, "duplicate id in catalog, later row ignored")
            continue
        if rid in authored:
            warn(rid, "id already used by a hand-written detailed part, catalog row ignored")
            continue
        seen.add(rid)
        rec = finish_record(rec, rec.get("section", ""), {}, None)
        if rec["category"] == "receiver":
            rec = build_receiver(rec)
        sec = rec.pop("section", "")
        rec["uid"] = uid(rid, "part")
        rec["since"] = 1
        fam_prefix = rid.split("_")[0]
        rec["part_family"] = slug_family(sec, fam_prefix)
        by_file[(rec["category"], rec["part_family"])].append(rec)
        cat_counts[rec["category"]] += 1
    # unit bundle + hand-authored fire unit bundle
    for sub in ("std", "breech", "tube", "belt", "revolver"):
        rec = bundle(sub)
        rec["uid"] = uid(rec["id"], "part")
        rec["since"] = 1
        by_file[("extender", "ext_bundles")].append(rec)
        cat_counts["extender"] += 1
    # write part files (<= 40 records per file)
    parts_dir = os.path.join(OUT, "parts")
    # Drop only what an earlier run generated. detailed_*.json is written by hand (see docs/parts-format.md) and stays.
    for d, _dirs, fns in os.walk(parts_dir):
        for fn in fns:
            if fn.endswith(".json") and not fn.startswith(AUTHORED):
                os.remove(os.path.join(d, fn))
    nfiles = 0
    for (cat, fam), recs in sorted(by_file.items()):
        for ci in range(0, len(recs), 40):
            chunk = recs[ci : ci + 40]
            fn = fam + ("" if ci == 0 else f"_{ci // 40 + 1}") + ".json"
            os.makedirs(os.path.join(parts_dir, cat), exist_ok=True)
            with open(os.path.join(parts_dir, cat, fn), "w") as f:
                json.dump(chunk, f, indent=1)
            nfiles += 1
    # shared ammo tables
    os.makedirs(os.path.join(OUT, "data"), exist_ok=True)
    for rec in calibers:
        rec["uid"] = uid(rec["id"], "caliber")
    for rec in loads + effects + extenders + patterns:
        uid(rec["id"], "ammo")
    json.dump(calibers, open(os.path.join(OUT, "data/calibers.json"), "w"), indent=1)
    json.dump(loads, open(os.path.join(OUT, "data/loads.json"), "w"), indent=1)
    json.dump({"effects": effects, "extenders": extenders}, open(os.path.join(OUT, "data/effects.json"), "w"), indent=1)
    json.dump(patterns, open(os.path.join(OUT, "data/patterns.json"), "w"), indent=1)
    json.dump(overlays, open(os.path.join(OUT, "data/overlays.json"), "w"), indent=1)
    lock["next_uid"] = nxt
    lock["ids"] = sorted(known.values(), key=lambda e: e["uid"])
    json.dump(lock, open(lock_path, "w"), indent=1)
    print(f"parts {sum(cat_counts.values())} in {nfiles} files; calibers {len(calibers)} loads {len(loads)} effects {len(effects)} "
          f"extenders {len(extenders)} patterns {len(patterns)} overlays {len(overlays)}")
    for rid in sorted(set(FIXES) - used_fixes - authored):
        warn(rid, "catalog_fixes.py names a part that is not in the catalog")
    print(dict(cat_counts))
    print(dict(report))
    if warnings:
        print("\n".join(warnings[:40]))


def bundle(sub):
    feed = {
        "std": ("magazine_well", "well_r"), "breech": ("feed", "fu_a"), "tube": ("feed", "fu_a"),
        "belt": ("feed", "fu_a"), "revolver": ("feed", "fu_a"),
    }[sub]
    names = {"std": "Standard Unit Bundle", "breech": "Breech Unit Bundle", "tube": "Tube Unit Bundle",
             "belt": "Belt Unit Bundle", "revolver": "Cylinder Unit Bundle"}
    return {
        "id": f"ext_bundle_{sub}", "name": names[sub], "category": "extender", "kind": "part", "part_family": "ext_bundles",
        "desc": "Seats one barrel, chamber, firing pin and feed as a fire unit",
        "fits": {"type": "fire_unit", "standard": "fu_a", "also_fits": []},
        "offers": [
            {"id": "barrel", "type": "barrel", "standard": "shank_l", "also_accepts": ["shank_m", "shank_s"], "rule": "required", "capacity": 1, "anchor": "slot_barrel", "role": "barrel"},
            {"id": "chamber", "type": "chamber", "standard": "fu_a", "rule": "optional", "capacity": 1, "anchor": "slot_chamber", "role": "chamber"},
            {"id": "pin", "type": "firing_pin", "standard": "pin_a", "rule": "optional", "capacity": 1, "anchor": "slot_pin", "role": "pin"},
            {"id": "feed", "type": feed[0], "standard": feed[1], "also_accepts": ["well_s", "well_p", "well_h"] if sub == "std" else [],
             "rule": "required", "capacity": 1, "anchor": "slot_feed", "role": "feed"},
        ],
        "tags": [], "requires": [], "requires_any": [], "forbids": [], "scope": "build", "modifiers": [],
        "mass_kg": 0.0, "complexity": 0, "span": 1, "price": 0, "rarity": 0,
    }


main()
