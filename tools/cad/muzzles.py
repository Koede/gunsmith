"""Fifteen muzzle devices for the ridge_muzzle thread, modelled as solids (exterior shapes only).

Mount is the threaded rear face at x=0 and the device extends along +X. The bore runs through on the X axis.
Variant keys match data/parts/muzzle.json asset.variant, so the six existing devices are remade here and nine new
ones join them. Zones: metal (the finishable body) and steel_dark (collars, nuts, caps).
"""
import math
import sys
from build123d import (Pos, Rot, Axis, Plane, Polygon, Box, Cylinder, Compound, RegularPolygon, RectangleRounded,
                       Circle, extrude, revolve, fillet, Vector)
from common import export_zones, safe_fillet
from receiver import bx, cyl_x

BORE = 0.0062


def lathe(pts):
    """Revolve an (x, r) outline about the X axis."""
    return revolve(Polygon(*pts, align=None), Axis.X)


def bore(shape, r=BORE, x0=-0.01, x1=0.25):
    return shape - cyl_x(r, x0, x1)


def at(a_deg, shape):
    """Rotate a cutter (built at +Y) to angle a around the X axis (0 = top, 90 = +Z side)."""
    return Rot(a_deg, 0, 0) * shape


def ring_of(n, a0, make):
    return Compound(children=[at(a0 + 360.0 * i / n, make()) for i in range(n)])


def flats(shape, x0, x1, r):
    """Two wrench flats on the sides at radius r."""
    for s in (-1, 1):
        shape = shape - bx(x0, x1, -0.03, 0.03, s * r if s > 0 else -0.03, 0.03 if s > 0 else -r)
    return shape


def hexnut(x0, x1, r):
    n = Plane(origin=(x0, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0)) * RegularPolygon(r, 6)
    s = extrude(n, x1 - x0, dir=(1, 0, 0))
    s = safe_fillet(s, s.edges().filter_by(Axis.X, reverse=True), 0.0006)
    return s - cyl_x(0.0074, x0 - 0.001, x1 + 0.001)


def soften(s, r=0.0006):
    s2 = safe_fillet(s, s.edges().group_by(Axis.X)[-1], r)
    return s2 if s2.is_valid else s


# --------------------------------------------------------------------------------------------- designs
def flash():
    """Ember Prong: six open tines, wrench flats and a crowned tip."""
    m = lathe([(0, 0.0066), (0, 0.0118), (0.004, 0.0124), (0.012, 0.0124), (0.016, 0.0113), (0.061, 0.0113),
               (0.064, 0.0104), (0.064, 0.0066)])
    m = bore(m, 0.0074)
    m = m - ring_of(6, 30, lambda: Pos(0.044, 0.0108, 0) * Box(0.044, 0.008, 0.0032))
    m = flats(m, 0.003, 0.012, 0.0118)
    return {"metal": soften(m, 0.0005), "steel_dark": hexnut(-0.0035, -0.0008, 0.0132)}


def brake():
    """Port Brake: three chambers with wide side ports and top vents, toothed front face."""
    m = lathe([(0, 0.0066), (0, 0.0128), (0.003, 0.0134), (0.068, 0.0134), (0.072, 0.0122), (0.072, 0.0066)])
    m = bore(m, 0.0072)
    for k in range(3):
        cx = 0.026 + k * 0.0145
        m = m - Pos(cx, 0, 0) * extrude(Plane.XY * RectangleRounded(0.0078, 0.0150, 0.0024), 0.04, both=True)
        m = m - Pos(cx, 0.012, 0) * Rot(90, 0, 0) * Cylinder(0.0022, 0.012)
    m = m - ring_of(8, 0, lambda: Pos(0.0725, 0.0110, 0) * Box(0.004, 0.006, 0.0030))
    m = flats(m, 0.004, 0.013, 0.0126)
    return {"metal": soften(m), "steel_dark": hexnut(-0.0060, -0.0010, 0.0145)}


def can():
    """Hush Can: long round suppressor body with ring grooves, tapered nose and a vented end cap."""
    m = lathe([(0, 0.0058), (0, 0.0132), (0.018, 0.0132), (0.018, 0.0220), (0.021, 0.0228), (0.170, 0.0228),
               (0.176, 0.0215), (0.176, 0.0058)])
    m = bore(m, 0.0050)
    for i in range(9):
        x = 0.034 + i * 0.0145
        m = m - (cyl_x(0.0240, x, x + 0.0016) - cyl_x(0.0222, x - 0.001, x + 0.003))
    cap = lathe([(0.1755, 0.0050), (0.1755, 0.0200), (0.179, 0.0192), (0.181, 0.0170), (0.181, 0.0050)])
    cap = cap - ring_of(8, 22.5, lambda: Pos(0.180, 0.0125, 0) * Rot(0, 90, 0) * Cylinder(0.0014, 0.01))
    m = flats(m, 0.003, 0.015, 0.0126)
    return {"metal": soften(m, 0.0010), "steel_dark": cap}


def mz_kraken():
    """Kraken Tri-Port: fat compensator with three big side ports a side and a split top vent."""
    m = lathe([(0, 0.0066), (0, 0.0135), (0.004, 0.0142), (0.062, 0.0142), (0.067, 0.0126), (0.067, 0.0066)])
    m = bore(m, 0.0075)
    for k in range(3):
        cx = 0.022 + k * 0.016
        m = m - Pos(cx, -0.0010, 0) * extrude(Plane.XY * RectangleRounded(0.0105, 0.0175, 0.0045), 0.04, both=True)
    m = m - Pos(0.040, 0.012, 0) * extrude(Plane.XZ * RectangleRounded(0.040, 0.0030, 0.0014), 0.01, both=True)
    m = flats(m, 0.003, 0.012, 0.0132)
    return {"metal": soften(m, 0.0012), "steel_dark": hexnut(-0.0055, -0.0010, 0.0150)}


def mz_lantern():
    """Lantern Cage: open cage of four bars between a rear collar and a front ring."""
    rear = lathe([(0, 0.0066), (0, 0.0128), (0.013, 0.0128), (0.016, 0.0110), (0.016, 0.0066)])
    front = lathe([(0.054, 0.0090), (0.056, 0.0125), (0.066, 0.0125), (0.068, 0.0112), (0.068, 0.0090)])
    bars = ring_of(4, 45, lambda: Pos(0.035, 0.0108, 0) * Rot(0, 90, 0) * Cylinder(0.0024, 0.044))
    m = rear + front + bars
    m = bore(m, 0.0074)
    m = flats(m, 0.002, 0.011, 0.0122)
    return {"metal": m, "steel_dark": hexnut(-0.0040, -0.0008, 0.0135)}


def mz_hex():
    """Hexcell: hexagonal-section suppressor with pocketed flats and a round coupler."""
    pl = Plane(origin=(0.020, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))
    hx = extrude(pl * fillet(RegularPolygon(0.0232, 6).vertices(), 0.0030), 0.150, dir=(1, 0, 0))
    hx = safe_fillet(hx, hx.edges().group_by(Axis.X)[-1] + hx.edges().group_by(Axis.X)[0], 0.0022)
    for f in range(6):
        for i in range(6):
            x = 0.034 + i * 0.022
            hx = hx - at(f * 60, Pos(x, 0.0201 - 0.0006, 0) * Box(0.016, 0.004, 0.0090))
    coup = lathe([(0, 0.0058), (0, 0.0135), (0.022, 0.0135), (0.022, 0.0058)])
    m = bore(hx + coup, 0.0052)
    m = flats(m, 0.003, 0.016, 0.0128)
    cap = Pos(0.1705, 0, 0) * Rot(0, 90, 0) * Cylinder(0.0080, 0.002)
    return {"metal": m, "steel_dark": cap - cyl_x(0.0052, 0.16, 0.18)}


def mz_birdcage():
    """Wren Birdcage: five closed slots with a solid bottom so it doesn't kick up dust."""
    m = lathe([(0, 0.0066), (0, 0.0112), (0.004, 0.0118), (0.054, 0.0118), (0.058, 0.0106), (0.058, 0.0066)])
    m = bore(m, 0.0072)
    for a in (0, 60, -60, 120, -120):
        m = m - at(a, Pos(0.036, 0.0112, 0) * extrude(Plane.XZ * RectangleRounded(0.030, 0.0030, 0.0014), 0.006, both=True))
    m = flats(m, 0.003, 0.012, 0.0112)
    return {"metal": soften(m), "steel_dark": hexnut(-0.0035, -0.0008, 0.0130)}


def mz_tanker():
    """Tanker Brake: stout drum with four rings of round vents and a rounded nose."""
    m = lathe([(0, 0.0066), (0, 0.0140), (0.004, 0.0152), (0.046, 0.0152), (0.052, 0.0138), (0.055, 0.0110),
               (0.055, 0.0066)])
    m = bore(m, 0.0084)
    for k in range(4):
        x = 0.014 + k * 0.0095
        m = m - ring_of(10, 18 * (k % 2), lambda: Pos(x, 0.014, 0) * Rot(90, 0, 0) * Cylinder(0.0021, 0.012))
    m = flats(m, 0.001, 0.008, 0.0146) if False else m
    return {"metal": soften(m, 0.0010), "steel_dark": hexnut(-0.0050, -0.0008, 0.0150)}


def mz_bell():
    """Bellmouth: a flared cone that opens toward the front, with three bands at its neck."""
    outer = lathe([(0, 0.0066), (0, 0.0120), (0.014, 0.0120), (0.020, 0.0112), (0.068, 0.0180), (0.070, 0.0176),
                   (0.070, 0.0158), (0.020, 0.0086), (0.020, 0.0066)])
    m = bore(outer, 0.0072, x1=0.021)
    for i in range(3):
        x = 0.022 + i * 0.006
        m = m - (cyl_x(0.0200, x, x + 0.0012) - cyl_x(0.0110 + (x - 0.020) * 0.14, x - 0.001, x + 0.003))
    m = flats(m, 0.002, 0.012, 0.0115)
    return {"metal": m, "steel_dark": hexnut(-0.0040, -0.0008, 0.0132)}


def mz_vortex():
    """Vortex: slots cut at a twist all the way round so the tines look like they spiral."""
    m = lathe([(0, 0.0066), (0, 0.0118), (0.004, 0.0124), (0.060, 0.0124), (0.064, 0.0112), (0.064, 0.0066)])
    m = bore(m, 0.0074)
    m = m - ring_of(6, 0, lambda: Pos(0.040, 0.0118, 0) * Rot(0, 28, 0) * Box(0.034, 0.006, 0.0030))
    m = flats(m, 0.003, 0.012, 0.0118)
    return {"metal": soften(m), "steel_dark": hexnut(-0.0035, -0.0008, 0.0132)}


def mz_shark():
    """Sharktooth: four big pointed teeth on the crown and long side vents."""
    m = lathe([(0, 0.0066), (0, 0.0120), (0.004, 0.0126), (0.064, 0.0126), (0.064, 0.0066)])
    m = bore(m, 0.0076)
    m = m - ring_of(4, 45, lambda: Pos(0.066, 0.0110, 0) * Rot(0, 45, 0) * Box(0.0130, 0.010, 0.0130))
    m = m - ring_of(4, 0, lambda: Pos(0.032, 0.0122, 0) * extrude(Plane.XZ * RectangleRounded(0.026, 0.0028, 0.0013), 0.006, both=True))
    m = flats(m, 0.003, 0.012, 0.0120)
    return {"metal": soften(m, 0.0004), "steel_dark": hexnut(-0.0040, -0.0008, 0.0135)}


def mz_lineal():
    """Lineal: a smooth sleeve that throws blast forward, open-mouthed, on a knurled steel collar."""
    sleeve = lathe([(0.008, 0.0090), (0.008, 0.0160), (0.012, 0.0168), (0.060, 0.0168), (0.064, 0.0158),
                    (0.064, 0.0142), (0.016, 0.0142), (0.016, 0.0090)])
    sleeve = bore(sleeve, 0.0072)
    collar = lathe([(0, 0.0066), (0, 0.0142), (0.009, 0.0142), (0.009, 0.0066)])
    collar = collar - ring_of(24, 0, lambda: Pos(0.0045, 0.0142, 0) * Rot(0, 0, 0) * Box(0.010, 0.0010, 0.0012))
    return {"metal": soften(sleeve, 0.0008), "steel_dark": collar}


def mz_flatline():
    """Flatline: a flat-sided box brake with two big baffle windows a side and top vents."""
    body = bx(0.012, 0.064, -0.0118, 0.0118, -0.0185, 0.0185)
    body = safe_fillet(body, body.edges().filter_by(Axis.X), 0.0040)
    body = safe_fillet(body, body.edges(), 0.0012)
    coll = lathe([(0, 0.0066), (0, 0.0128), (0.014, 0.0128), (0.014, 0.0066)])
    m = bore(body + coll, 0.0074)
    for cx in (0.027, 0.048):
        m = m - Pos(cx, -0.0005, 0) * extrude(Plane.XY * RectangleRounded(0.0120, 0.0160, 0.0030), 0.04, both=True)
        m = m - Pos(cx, 0.010, 0) * Rot(90, 0, 0) * Cylinder(0.0024, 0.006)
    m = flats(m, 0.002, 0.012, 0.0122)
    return {"metal": m, "steel_dark": hexnut(-0.0050, -0.0008, 0.0140)}


def mz_radiator():
    """Radiator: a short suppressor body ringed with thin cooling fins."""
    core = lathe([(0, 0.0058), (0, 0.0132), (0.018, 0.0132), (0.018, 0.0200), (0.142, 0.0200), (0.148, 0.0185),
                  (0.148, 0.0058)])
    fins = Compound(children=[cyl_x(0.0250, 0.030 + i * 0.0080, 0.0318 + i * 0.0080) for i in range(14)])
    m = bore(core + fins, 0.0050)
    m = flats(m, 0.003, 0.015, 0.0126)
    cap = lathe([(0.1475, 0.0050), (0.1475, 0.0178), (0.151, 0.0170), (0.152, 0.0150), (0.152, 0.0050)])
    return {"metal": m, "steel_dark": cap}


def mz_wasp():
    """Wasp Compact: short tapered can with a fluted grip band and a toothed quick-detach collar."""
    body = lathe([(0.012, 0.0058), (0.012, 0.0205), (0.016, 0.0212), (0.118, 0.0185), (0.124, 0.0168),
                  (0.124, 0.0058)])
    body = body - ring_of(18, 0, lambda: Pos(0.040, 0.0212, 0) * Box(0.028, 0.0022, 0.0024))
    body = bore(body, 0.0050)
    collar = lathe([(0, 0.0066), (0, 0.0168), (0.014, 0.0168), (0.014, 0.0066)])
    collar = collar - ring_of(12, 0, lambda: Pos(0.0, 0.0168, 0) * Box(0.007, 0.0030, 0.0030))
    collar = bore(collar, 0.0070)
    return {"metal": soften(body, 0.0010), "steel_dark": collar}


DESIGNS = {f.__name__: f for f in [flash, brake, can, mz_kraken, mz_lantern, mz_hex, mz_birdcage, mz_tanker,
                                   mz_bell, mz_vortex, mz_shark, mz_lineal, mz_flatline, mz_radiator, mz_wasp]}

if __name__ == "__main__":
    for name in (sys.argv[1:] or DESIGNS):
        export_zones("muzzle_" + name, DESIGNS[name]())
