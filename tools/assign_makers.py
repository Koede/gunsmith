#!/usr/bin/env python3
"""Decides who makes each part and writes content/base/data/makers.json.

Five houses (handoff feature 15, rule 16), each good at one thing. A part goes to the house whose trade its numbers suit
best, a fixed share of every category to each house, and the rest stays without a name. Run it after parts or their
numbers change:  python3 tools/assign_makers.py
"""
import glob
import json
import os
from collections import defaultdict

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "content", "base")
SHARE = 0.13        # of a category, for each house

MAKERS = [
    {"id": "halvorn", "name": "Halvorn Works", "color": "d98a3d", "desc": "Heavy, plain and hard to break.",
     "tiers": [{"count": 4, "modifiers": [{"stat": "durability", "op": "add", "value": 8}, {"stat": "reliability", "op": "add", "value": 3}]},
               {"count": 6, "modifiers": [{"stat": "recoil_v", "op": "mul_pct", "value": -8}, {"stat": "recoil_h", "op": "mul_pct", "value": -8}]}]},
    {"id": "kestrel", "name": "Kestrel-Vane", "color": "5fb0e6", "desc": "Light parts for quick hands.",
     "tiers": [{"count": 4, "modifiers": [{"stat": "handling", "op": "add", "value": 4}]},
               {"count": 6, "modifiers": [{"stat": "reload_time", "op": "mul_pct", "value": -12}, {"stat": "handling", "op": "add", "value": 3}]}]},
    {"id": "ombra", "name": "Ombra", "color": "9a86d6", "desc": "Quiet, cool and out of sight.",
     "tiers": [{"count": 4, "modifiers": [{"stat": "noise", "op": "add", "value": -5}]},
               {"count": 6, "modifiers": [{"stat": "heat_gain", "op": "mul_pct", "value": -15}, {"stat": "noise", "op": "add", "value": -5}]}]},
    {"id": "vanta", "name": "Vanta", "color": "6fc49a", "desc": "Made for one exact shot.",
     "tiers": [{"count": 4, "modifiers": [{"stat": "spread", "op": "mul_pct", "value": -8}]},
               {"count": 6, "modifiers": [{"stat": "steadiness", "op": "add", "value": 5}, {"stat": "range", "op": "mul_pct", "value": 8}]}]},
    {"id": "halo_forge", "name": "Halo Forge", "color": "e06c8c", "desc": "Faster, louder, more of it.",
     "tiers": [{"count": 4, "modifiers": [{"stat": "fire_rate", "op": "mul_pct", "value": 6}]},
               {"count": 6, "modifiers": [{"stat": "damage", "op": "mul_pct", "value": 6}, {"stat": "magazine_size", "op": "mul_pct", "value": 10}]}]},
]
# one part from every house
VARIETY = {"id": "variety", "name": "Variety pack", "makers": 5, "modifiers": [{"stat": "steadiness", "op": "add", "value": 4}]}

# how much one point of a stat says about a house
TRADE = {
    "halvorn": {"durability": 1 / 6, "reliability": 1 / 4, "recoil_v": -1 / 12},
    "kestrel": {"handling": 1 / 4, "reload_time": -1 / 10},
    "ombra": {"noise": -1 / 6, "heat_gain": -1 / 8, "recoil_h": -1 / 14},
    "vanta": {"spread": -1 / 5, "range": 1 / 8, "steadiness": 1 / 4, "velocity": 1 / 4},
    "halo_forge": {"fire_rate": 1 / 7, "magazine_size": 1 / 15, "damage": 1 / 5, "recoil_v": 1 / 14},
}
IN_NAME = {"Halo": "halo_forge", "Kestrel": "kestrel", "Vanta": "vanta", "Halvorn": "halvorn", "Ombra": "ombra"}


def main():
    parts = {}
    for f in sorted(glob.glob(os.path.join(ROOT, "parts", "*", "*.json"))):
        for p in json.load(open(f)):
            parts[p["id"]] = p
    by_cat = defaultdict(list)
    for p in parts.values():
        by_cat[p["category"]].append(p)
    classes = defaultdict(list)
    for p in by_cat["receiver"]:
        classes[p.get("class")].append(p)
    out = {}
    for cat, group in sorted(by_cat.items()):
        masses = sorted(p.get("mass_kg", 0.0) for p in group)
        rows = []
        for p in group:
            has = defaultdict(float)
            for m in p.get("modifiers", []):
                if m["op"] in ("add", "mul_pct"):
                    has[m["stat"]] += float(m["value"]) * (0.5 if "state" in m or "when" in m else 1.0)
            if cat == "receiver":
                peers = classes[p.get("class")]
                for s, v in p.get("base_stats", {}).items():
                    mean = sum(q.get("base_stats", {}).get(s, v) for q in peers) / len(peers)
                    has[s] += (v - mean) if s in ("handling", "steadiness", "reliability", "durability", "noise") else 100.0 * (v - mean) / max(abs(mean), 0.01)
            rank = masses.index(p.get("mass_kg", 0.0)) / max(1, len(masses) - 1)
            for house, trade in TRADE.items():
                score = sum(has[s] * k for s, k in trade.items())
                if house == "halvorn":
                    score += (rank - 0.5) * 1.6
                elif house == "kestrel":
                    score += (0.5 - rank) * 1.6
                elif house == "ombra":
                    score += 0.6 * float((p.get("extra") or {}).get("stealth", 0) or 0)
                rows.append((round(score, 6), p["id"], house))
        quota = {h: max(1, round(len(group) * SHARE)) for h in TRADE}
        for p in group:
            for word, house in IN_NAME.items():
                if p["name"].startswith(word + " "):
                    out[p["id"]] = house
                    quota[house] -= 1
        for score, pid, house in sorted(rows, key=lambda r: (-r[0], r[1], r[2])):
            if score > 0.35 and pid not in out and quota[house] > 0:
                out[pid] = house
                quota[house] -= 1
    data = {"makers": MAKERS, "variety": VARIETY, "parts": dict(sorted(out.items()))}
    with open(os.path.join(ROOT, "data", "makers.json"), "w") as f:
        json.dump(data, f, indent=1)
        f.write("\n")
    count = defaultdict(int)
    for h in out.values():
        count[h] += 1
    print(len(parts), "parts,", dict(count), "without a maker:", len(parts) - len(out))


if __name__ == "__main__":
    main()
