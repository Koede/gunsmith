"""Fifteen barrels for the ridge_thread seat, modelled as solids.

Mount is the shoulder at x=0 (flush with the receiver front); the breech runs back to x=-0.022 inside the receiver
and the threaded muzzle ends at x=L, where the muzzle slot sits. Everything forward of the barrel nut stays under
r=0.0150 so it clears every handguard. Variant keys match data/parts/barrels.json asset.variant: the five existing
barrels are remade and ten new ones join them. Anchors and length stay in scripts/parts/barrel.gd (CAD table).
Zones: metal (the barrel), steel_dark (gas block, lugs, collars), steel_bright, alu, carbon, mark_white.

Run: /tmp/cadenv/bin/python tools/cad/barrels.py [name ...]
"""
import math
import sys
from build123d import (Pos, Rot, Axis, Plane, Polygon, Box, Cylinder, Sphere, Compound, RegularPolygon, Helix,
                       Circle, Vector, extrude, revolve, fillet, sweep)
from common import export_zones, safe_fillet
from receiver import bx, cyl_x

BORE = 0.0029
SHOULDER = [(-0.022, 0.0105), (-0.0005, 0.0105), (0.0, 0.0148), (0.017, 0.0148)]


def ok(shape, name):
    if shape is None or not shape.is_valid or shape.volume <= 0:
        raise RuntimeError(f"{name}: invalid solid")
    return shape


def lathe(pts):
    return revolve(Polygon(*pts, align=None), Axis.X)


def ring(x, w, r_out, r_in):
    return cyl_x(r_out, x, x + w) - cyl_x(r_in, x - 0.001, x + w + 0.001)


def radial(x, a, r, shape):
    return Pos(x, 0, 0) * Rot(a, 0, 0) * Pos(0, r, 0) * shape


def core(prof, L):
    """Turned barrel from an (x, r) outline with a real bore, thread grooves and a recessed crown."""
    m = lathe(SHOULDER + prof + [(L, BORE), (-0.022, BORE)])
    grooves = [ring(L - 0.0222 + i * 0.0013, 0.0005, 0.0072, 0.0061) for i in range(16)]
    m = m - Compound(children=grooves)
    m = m - cyl_x(0.0047, L - 0.0007, L + 0.001)                            # recessed target crown
    notches = [radial(0.0085, 30.0 * i, 0.0151, Box(0.0026, 0.0022, 0.0034)) for i in range(12)]
    m = m - Compound(children=notches)
    lands = [radial(L - 0.0105, 60.0 * i + 30.0, BORE, Box(0.020, 0.0006, 0.0010)) for i in range(6)]
    return m - Compound(children=lands)


def breech():
    """Locking lugs on the chamber extension, and the crush washer behind the shoulder."""
    lugs = [radial(-0.0115, 45.0 * i, 0.0108, Box(0.0075, 0.0024, 0.0050)) for i in range(8)]
    washer = ring(-0.004, 0.0038, 0.0152, 0.0106)
    return lugs + [washer]


def gas(gx, gr, low=False):
    """Low-profile gas block clamped on the barrel, its tube back to the receiver, a roll pin and set screws."""
    ro = gr + (0.0028 if low else 0.0040)
    blk = cyl_x(ro, gx - 0.011, gx + 0.011) - cyl_x(gr - 0.0002, gx - 0.012, gx + 0.012)
    blk = blk + bx(gx - 0.011, gx + 0.004, gr, gr + 0.0048, -0.0040, 0.0040)
    blk = safe_fillet(blk, blk.edges().filter_by(Axis.X, reverse=True), 0.0010)
    blk = blk - Pos(gx - 0.003, gr + 0.0030, 0) * Rot(90, 0, 0) * Cylinder(0.0011, 0.012)
    pin = Pos(gx - 0.003, gr + 0.0030, 0) * Rot(90, 0, 0) * Cylinder(0.0010, 0.0086)
    tube = cyl_x(0.0023, 0.012, gx - 0.004) - cyl_x(0.0015, 0.011, gx - 0.003)
    tube = Pos(0, gr + 0.0026, 0) * tube
    screws = []
    for dx in (-0.005, 0.005):
        s = Pos(gx + dx, -ro + 0.0002, 0) * Rot(90, 0, 0) * Cylinder(0.0017, 0.0012)
        screws.append(s - Pos(gx + dx, -ro - 0.0002, 0) * Rot(90, 0, 0) * extrude(RegularPolygon(0.0008, 6), 0.0010))
    return [blk, pin, tube] + screws


def flute(x0, x1, a, r, w=0.0030, depth=0.0008):
    rf = w / 2
    c = r + rf - depth
    cap = cyl_x(rf, x0, x1) + Pos(x0, 0, 0) * Sphere(rf) + Pos(x1, 0, 0) * Sphere(rf)
    return Rot(a, 0, 0) * Pos(0, c, 0) * cap


def legend(x0, r, a=-38.0, n=6):
    """Etched legend near the shoulder: a short row of fine marks."""
    return [radial(x0 + i * 0.0042, a, r - 0.00005, Box(0.0030 if i % 3 else 0.0018, 0.0002, 0.0009)) for i in range(n)]


def finish(m, name):
    return ok(m, name)


# --------------------------------------------------------------------------------------------- designs
def b10():
    """Ridge 10: short carbine profile, four short flutes."""
    L, gx = 0.254, 0.184
    m = core([(0.017, 0.0128), (0.075, 0.0128), (0.095, 0.0106), (0.2335, 0.0106), (0.2335, 0.0066), (L, 0.0066)], L)
    m = m - Compound(children=[flute(0.100, 0.170, 45.0 + 90.0 * i, 0.0106) for i in range(4)])
    return {"metal": finish(m, "b10"), "steel_dark": breech() + gas(gx, 0.0106), "mark_white": legend(0.024, 0.0128)}


def b16():
    """Ridge 16: line profile, six flutes either side of the gas block."""
    L, gx = 0.406, 0.300
    m = core([(0.017, 0.0132), (0.120, 0.0132), (0.145, 0.0108), (0.386, 0.0108), (0.386, 0.0066), (L, 0.0066)], L)
    fl = [flute(0.155, 0.282, 60.0 * i, 0.0108) for i in range(6)] + \
         [flute(0.318, 0.376, 60.0 * i, 0.0108, 0.0026) for i in range(6)]
    m = m - Compound(children=fl)
    return {"metal": finish(m, "b16"), "steel_dark": breech() + gas(gx, 0.0108), "mark_white": legend(0.024, 0.0132)}


def b20():
    """Strake 20: heavy match contour, eight long flutes, cooling grooves under a muzzle collar."""
    L, gx = 0.508, 0.385
    m = core([(0.017, 0.0138), (0.430, 0.0138), (0.430, 0.0150), (0.486, 0.0150), (0.486, 0.0066), (L, 0.0066)], L)
    fl = [flute(0.050, 0.365, 45.0 * i, 0.0138, 0.0042, 0.0010) for i in range(8)]
    m = m - Compound(children=fl)
    m = m - Compound(children=[ring(0.440 + i * 0.010, 0.0042, 0.0160, 0.0141) for i in range(4)])
    return {"metal": finish(m, "b20"), "steel_dark": breech() + gas(gx, 0.0138, True),
            "mark_white": legend(0.022, 0.0138)}


def b14_helix():
    """Helix 14: six spiral flutes making a half turn along the exposed length."""
    L, gx, r = 0.356, 0.240, 0.0118
    m = core([(0.017, 0.0132), (0.100, 0.0132), (0.120, r), (0.330, r), (0.334, 0.0066), (L, 0.0066)], L)
    x0, x1, rf = 0.128, 0.326, 0.0016
    c = r + rf - 0.0009
    h = x1 - x0
    cutters = []
    for i in range(6):
        path = Helix(pitch=2 * h, height=h, radius=c)
        start = path.position_at(0)
        prof = Plane(origin=start, z_dir=path.tangent_at(0)) * Circle(rf)
        g = sweep(prof, path, is_frenet=True)
        cutters.append(Rot(60.0 * i, 0, 0) * Pos(x0, 0, 0) * Rot(0, 90, 0) * g)
    m2 = m - Compound(children=cutters)
    m = m2 if m2.is_valid and m2.volume < m.volume else m
    band = ring(0.3285, 0.0015, 0.0120, r - 0.0003)
    return {"metal": finish(m, "helix"), "steel_dark": breech() + gas(gx, r), "steel_bright": band,
            "mark_white": legend(0.024, 0.0132, n=8)}


def b12_jacket():
    """Vent 12: carbine barrel wearing a perforated cooling jacket over its forward third."""
    L, gx, r = 0.305, 0.170, 0.0105
    m = core([(0.017, 0.0128), (0.090, 0.0128), (0.105, r), (0.282, r), (0.282, 0.0066), (L, 0.0066)], L)
    jx0, jx1 = 0.205, 0.280
    jacket = ring(jx0, jx1 - jx0, 0.0148, 0.0136)
    holes = []
    for row in range(3):
        for k in range(12):
            a = k * 30.0 + (15.0 if row % 2 else 0.0)
            holes.append(radial(jx0 + 0.014 + row * 0.022, a, 0.0130, Cylinder(0.0030, 0.006, rotation=(90, 0, 0))))
    jacket = ok(jacket - Compound(children=holes), "jacket holes")
    collars = [ring(jx0 - 0.006, 0.008, 0.0150, r - 0.0002), ring(jx1 - 0.002, 0.008, 0.0150, r - 0.0002)]
    collars = [safe_fillet(cl, cl.edges(), 0.0006) for cl in collars]
    bolts = [Pos(x, 0, 0.0150) * Cylinder(0.0016, 0.0012) for x in (jx0 - 0.002, jx1 + 0.002)]
    return {"metal": [finish(m, "jacket"), jacket], "steel_dark": breech() + gas(gx, r) + collars + bolts,
            "mark_white": legend(0.024, 0.0128)}


def b18_bull():
    """Anvil 18: straight bull barrel, no flutes, chamfered muzzle step and a polished witness band."""
    L, gx, r = 0.457, 0.360, 0.0145
    m = core([(0.017, r), (0.433, r), (0.437, 0.0110), (0.437, 0.0066), (L, 0.0066)], L)
    m = m - ring(0.120, 0.0010, 0.0160, r - 0.0003)
    band = ring(0.405, 0.006, r + 0.0001, r - 0.0004)
    return {"metal": finish(m, "bull"), "steel_dark": breech() + gas(gx, r, True), "steel_bright": band,
            "mark_white": legend(0.024, r, n=9)}


def b11_ported():
    """Gill 11: short barrel with three pairs of ports drilled through the top near the muzzle."""
    L, gx, r = 0.279, 0.180, 0.0112
    m = core([(0.017, 0.0128), (0.070, 0.0128), (0.085, r), (0.258, r), (0.258, 0.0066), (L, 0.0066)], L)
    ports = []
    for x in (0.214, 0.228, 0.242):
        for a in (-22.0, 22.0):
            ports.append(Pos(x, 0, 0) * Rot(a, 0, 0) * Pos(0, 0.006, 0) * Cylinder(0.0014, 0.014, rotation=(90, 0, 0)))
    m = ok(m - Compound(children=ports), "ports")
    m = m - Compound(children=[ring(0.198 + i * 0.0025, 0.0010, 0.0130, r - 0.0004) for i in range(3)])
    return {"metal": finish(m, "ported"), "steel_dark": breech() + gas(gx, r), "mark_white": legend(0.024, 0.0128)}


def b15_dimple():
    """Dimple 15: golf-ball lightening, staggered spherical dishes over the exposed length."""
    L, gx, r = 0.381, 0.290, 0.0122
    m = core([(0.017, 0.0132), (0.085, 0.0132), (0.100, r), (0.360, r), (0.360, 0.0066), (L, 0.0066)], L)
    dishes = []
    for row in range(22):
        x = 0.110 + row * 0.0078
        if abs(x - gx) < 0.016:
            continue
        for k in range(8):
            a = k * 45.0 + (22.5 if row % 2 else 0.0)
            dishes.append(radial(x, a, r + 0.0011, Sphere(0.0024)))
    for row in range(5):
        x = 0.310 + row * 0.0078
        for k in range(8):
            dishes.append(radial(x, k * 45.0 + (22.5 if row % 2 else 0.0), r + 0.0011, Sphere(0.0024)))
    m = ok(m - Compound(children=dishes), "dimples")
    return {"metal": finish(m, "dimple"), "steel_dark": breech() + gas(gx, r), "mark_white": legend(0.024, 0.0132)}


def b16_carbon():
    """Weave 16: slim steel liner wrapped in a carbon sleeve between steel end collars."""
    L, gx = 0.406, 0.150
    m = core([(0.017, 0.0128), (0.135, 0.0128), (0.160, 0.0085), (0.386, 0.0085), (0.386, 0.0066), (L, 0.0066)], L)
    sleeve = lathe([(0.168, 0.0086), (0.168, 0.0118), (0.172, 0.0126), (0.376, 0.0126), (0.380, 0.0118),
                    (0.380, 0.0086)])
    collars = [ring(0.162, 0.006, 0.0130, 0.0084), ring(0.380, 0.006, 0.0130, 0.0084)]
    collars = [safe_fillet(cl, cl.edges(), 0.0006) for cl in collars]
    return {"metal": finish(m, "carbon"), "carbon": sleeve, "steel_dark": breech() + gas(gx, 0.0128) + collars,
            "mark_white": legend(0.024, 0.0128)}


def b20_rib():
    """Ribbed Sporter 20: slim sporter taper carrying a ventilated sighting rib and a bead."""
    L, gx = 0.508, 0.200
    m = core([(0.017, 0.0130), (0.060, 0.0128), (0.486, 0.0092), (0.486, 0.0066), (L, 0.0066)], L)
    y_top, x0, x1 = 0.0150, 0.225, 0.482
    rib = bx(x0, x1, y_top - 0.0016, y_top, -0.0030, 0.0030)
    rib = rib - Compound(children=[bx(x0 + 0.002 + i * 0.0020, x0 + 0.0028 + i * 0.0020, y_top - 0.0004, y_top + 0.001,
                                      -0.004, 0.004) for i in range(int((x1 - x0 - 0.004) / 0.0020))])
    posts = []
    for i in range(9):
        x = x0 + 0.010 + i * 0.030
        rr = 0.0130 + (0.0092 - 0.0128) * (x - 0.060) / 0.426
        p = bx(x - 0.0035, x + 0.0035, rr - 0.0008, y_top - 0.0010, -0.0022, 0.0022)
        posts.append(safe_fillet(p, p.edges().filter_by(Axis.Y), 0.0008))
    rib = ok(rib + Compound(children=posts), "rib")
    bead = Pos(x1 - 0.004, y_top + 0.0012, 0) * Sphere(0.0014)
    return {"metal": [finish(m, "rib barrel"), rib], "steel_dark": breech() + gas(gx, 0.0127), "steel_bright": bead,
            "mark_white": legend(0.024, 0.0130)}


def b8_stub():
    """Stub 8: very short heavy barrel ringed with machined heat-sink grooves."""
    L, gx, r = 0.203, 0.150, 0.0130
    m = core([(0.017, r), (0.172, r), (0.180, 0.0090), (0.181, 0.0066), (L, 0.0066)], L)
    m = m - Compound(children=[ring(0.028 + i * 0.0075, 0.0028, 0.0145, r - 0.0016) for i in range(14)
                               if abs(0.028 + i * 0.0075 - gx) > 0.014])
    return {"metal": finish(m, "stub"), "steel_dark": breech() + gas(gx, r, True), "mark_white": legend(0.020, r, n=3)}


def b14_octa():
    """Octa 14: classic octagonal barrel, round at the shoulder, flats along its length."""
    L, gx = 0.356, 0.080
    m = core([(0.017, 0.0130), (0.096, 0.0130), (0.100, 0.0130), (0.336, 0.0130), (0.336, 0.0066), (L, 0.0066)], L)
    oct_ = Plane(origin=(0.098, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0)) * RegularPolygon(0.0119 / math.cos(math.pi / 8),
                                                                                         8, rotation=22.5)
    octa = extrude(oct_, 0.238, dir=(1, 0, 0))
    keep = cyl_x(0.03, -0.03, 0.098) + octa + cyl_x(0.0066 + 0.0001, 0.336, L + 0.001)
    m = m & keep
    m = ok(m, "octa")
    return {"metal": m, "steel_dark": breech() + gas(gx, 0.0130, True), "mark_white": legend(0.024, 0.0130)}


def b16_pencil():
    """Pencil 16 Stainless: ultra-slim lightweight profile in bright stainless, pinned gas block."""
    L, gx = 0.406, 0.330
    m = core([(0.017, 0.0118), (0.040, 0.0118), (0.052, 0.0090), (0.386, 0.0090), (0.386, 0.0066), (L, 0.0066)], L)
    return {"steel_bright": finish(m, "pencil"), "steel_dark": breech() + gas(gx, 0.0090),
            "mark_white": legend(0.022, 0.0118, n=4)}


def b18_sink():
    """Bracket 18: barrel carrying a clamp-on aluminium heat sink of long radial fins."""
    L, gx, r = 0.457, 0.370, 0.0110
    m = core([(0.017, 0.0130), (0.080, 0.0130), (0.092, r), (0.437, r), (0.437, 0.0066), (L, 0.0066)], L)
    x0, x1 = 0.110, 0.300
    sink = ring(x0, x1 - x0, 0.0122, r - 0.0002)
    fins = [Rot(30.0 * i + 15.0, 0, 0) * bx(x0 + 0.004, x1 - 0.004, 0.0118, 0.0147, -0.0006, 0.0006) for i in range(12)]
    sink = ok(sink + Compound(children=fins), "sink")
    clamps = [ring(x0 - 0.006, 0.006, 0.0140, r - 0.0002), ring(x1, 0.006, 0.0140, r - 0.0002)]
    clamps = [safe_fillet(c, c.edges(), 0.0006) for c in clamps]
    return {"metal": finish(m, "sink barrel"), "alu": sink, "steel_dark": breech() + gas(gx, r) + clamps,
            "mark_white": legend(0.024, 0.0130)}


def b13_scallop():
    """Tiger 13: scalloped barrel, staggered shallow oval dishes milled down all four sides."""
    L, gx, r = 0.330, 0.250, 0.0125
    m = core([(0.017, 0.0132), (0.070, 0.0132), (0.080, r), (0.310, r), (0.310, 0.0066), (L, 0.0066)], L)
    cuts = []
    for i in range(11):
        x = 0.094 + i * 0.0145
        if abs(x - gx) < 0.020:
            continue
        for k in range(4):
            a = k * 90.0 + (45.0 if i % 2 else 0.0)
            cuts.append(radial(x, a, r + 0.030 - 0.0013, Pos(0, 0, 0) * Sphere(0.030)))
    m = ok(m - Compound(children=cuts), "scallops")
    return {"metal": m, "steel_dark": breech() + gas(gx, r), "mark_white": legend(0.024, 0.0132)}


DESIGNS = [b10, b16, b20, b14_helix, b12_jacket, b18_bull, b11_ported, b15_dimple, b16_carbon, b20_rib, b8_stub,
           b14_octa, b16_pencil, b18_sink, b13_scallop]

if __name__ == "__main__":
    want = sys.argv[1:]
    for fn in DESIGNS:
        if want and fn.__name__ not in want:
            continue
        zones = fn()
        for k, v in zones.items():
            for sh in (v if isinstance(v, list) else [v]):
                if not sh.is_valid:
                    print("WARN invalid", fn.__name__, k)
        export_zones(fn.__name__, zones, coarse=1.8)
