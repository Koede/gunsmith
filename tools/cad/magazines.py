"""Fifteen magazines for the ridge_well magwell, modelled as solids.

Mount is the mouth plane (y=0) at the magwell bottom. Every body keeps the same D x W box above the mouth (it sits in
the well up to y=0.062, steel feed lips on top); below the mouth each design is its own shape. Variant keys match
data/parts/magazines.json asset.variant: the five existing magazines are remade and ten new ones join them.
Followers, the top rounds and round counts stay in scripts/parts/magazine.gd (CAD table).
Zones: polymer / metal / alu / glass (body), steel_dark (lips, hardware), rubber, hole, mark_white.

Run: /tmp/cadenv/bin/python tools/cad/magazines.py [name ...]
"""
import math
import sys
from build123d import (Pos, Rot, Axis, Plane, Polygon, Box, Cylinder, Sphere, Compound, RegularPolygon, Torus,
                       RectangleRounded, Rectangle, Circle, Spline, Vector, Face, Wire, extrude, revolve, fillet,
                       offset, loft)
from common import export_zones, safe_fillet
from receiver import bx, cyl_x

D = 0.032       # fore-aft depth (X)
W = 0.0335      # lateral width (Z)
TOP = 0.062     # top of the body inside the well
R = 0.0042      # corner radius of the box section

PATH_30 = [(-0.001, TOP), (-0.001, 0.0), (0.004, -0.060), (0.017, -0.118), (0.036, -0.164)]


def ok(shape, name):
    if shape is None or not shape.is_valid or shape.volume <= 0:
        raise RuntimeError(f"{name}: invalid solid")
    return shape


def vbox(x0, x1, y0, y1, z0, z1, r=R):
    """Upright box with its four vertical edges rounded (the magazine section)."""
    b = bx(x0, x1, y0, y1, z0, z1)
    return safe_fillet(b, b.edges().filter_by(Axis.Y), r)


def section(w=W, d=D, r=R):
    return RectangleRounded(w, d, r)


class Path:
    """A smooth spine from the top of the body down; frame(t) has local x = world Z, local y = world -X (rear),
    local z = the tangent (pointing down the magazine)."""

    def __init__(self, pts):
        end = Vector(pts[-1][0] - pts[-2][0], pts[-1][1] - pts[-2][1], 0).normalized()
        self.sp = Spline(*[Vector(x, y, 0) for x, y in pts], tangents=[Vector(0, -1, 0), end])

    def frame(self, t):
        return Plane(origin=self.sp.position_at(t), x_dir=(0, 0, 1), z_dir=self.sp.tangent_at(t))

    def body(self, n=12, sec=lambda t: section(), t0=0.0, t1=1.0):
        faces = [self.frame(t0 + (t1 - t0) * i / (n - 1)) * sec(t0 + (t1 - t0) * i / (n - 1)) for i in range(n)]
        return loft(faces)


def lips():
    """Steel feed-lip collar around the top of the body, with two rolled lips over the top round."""
    c = vbox(-D / 2 - 0.0008, D / 2 + 0.0008, 0.050, TOP, -W / 2 - 0.0008, W / 2 + 0.0008, R + 0.0008)
    c = c - bx(-D / 2 + 0.0012, D / 2 - 0.0012, 0.049, TOP + 0.001, -W / 2 + 0.0012, W / 2 - 0.0012)
    for s in (-1, 1):
        c = c + Pos(0, TOP - 0.0006, s * 0.0118) * cyl_x(0.0024, -0.0155, 0.0070)
    c = c - bx(-0.002, 0.012, TOP - 0.004, TOP + 0.004, -0.0080, 0.0080)
    return c


def ribs_on(path, ts, length=0.62 * D, h=0.0022, t_=0.0013, shift=0.0):
    out = []
    for t in ts:
        f = path.frame(t)
        for s in (-1, 1):
            out.append(f * Pos(s * (W / 2), shift, 0) * Box(2 * t_, length, h))
    return out


def ribs_straight(ys, x0=-0.006, x1=0.014, w=W):
    return [bx(x0, x1, y - 0.0011, y + 0.0011, -w / 2 - 0.0012, w / 2 + 0.0012) for y in ys]


def witness_straight(ys, x=-D * 0.30):
    """Round witness holes on both sides (cutters) and dark floors for them."""
    cuts, floors = [], []
    for y in ys:
        for s in (-1, 1):
            cuts.append(Pos(x, y, s * W / 2) * Cylinder(0.0021, 0.0030))
            floors.append(Pos(x, y, s * (W / 2 - 0.0010)) * Cylinder(0.0021, 0.0004))
    return cuts, floors


def witness_path(path, ts, rear=0.30 * D):
    cuts, floors = [], []
    for t in ts:
        f = path.frame(t)
        for s in (-1, 1):
            cuts.append(f * Pos(s * W / 2, rear, 0) * Rot(0, 90, 0) * Cylinder(0.0021, 0.0030))
            floors.append(f * Pos(s * (W / 2 - 0.0010), rear, 0) * Rot(0, 90, 0) * Cylinder(0.0021, 0.0004))
    return cuts, floors


def ticks_path(path, ts, rear=0.30 * D, off=0.0055):
    out = []
    for i, t in enumerate(ts):
        f = path.frame(t)
        out.append(f * Pos(W / 2 + 0.0001, rear - off, 0) * Box(0.0004, 0.0036 if i % 2 == 0 else 0.0022, 0.0007))
    return out


def baseplate(path, grow=(0.003, 0.004), thick=0.006, tab=True):
    f = path.frame(1.0)
    p = f * Pos(0, 0, thick / 2 - 0.0008) * Box(W + grow[0], D + grow[1], thick)
    p = safe_fillet(p, p.edges(), 0.0016)
    if tab:
        t = f * Pos(0, -D * 0.36, thick + 0.004) * Box(W - 0.012, 0.007, 0.012)
        p = p + safe_fillet(t, t.edges(), 0.0025)
    return p


def body_cut(body, cutters, name):
    return ok(body - Compound(children=cutters), name) if cutters else body


# --------------------------------------------------------------------------------------------- designs
def m_20():
    """Kestrel 20: straight polymer box, ribs, witness holes, floorplate with a pull tab."""
    hd = 0.098
    body = vbox(-D / 2, D / 2, -hd, TOP, -W / 2, W / 2)
    cuts, floors = witness_straight([-0.012 - i * 0.014 for i in range(5)])
    body = body_cut(body, cuts, "m20 holes")
    body = body + Compound(children=ribs_straight([-0.020 - i * 0.0115 for i in range(6)], -0.004, 0.013))
    plate = vbox(-D / 2 - 0.002, D / 2 + 0.002, -hd - 0.006, -hd + 0.0004, -W / 2 - 0.0015, W / 2 + 0.0015, 0.005)
    plate = safe_fillet(plate, plate.edges().group_by(Axis.Y)[0], 0.0016)
    tab = vbox(0.008, 0.016, -hd - 0.018, -hd - 0.004, -W / 2 + 0.006, W / 2 - 0.006, 0.003)
    for i in range(4):
        plate = plate - bx(-0.012 + i * 0.006, -0.009 + i * 0.006, -hd - 0.0065, -hd - 0.0052, -0.020, 0.020)
    ticks = [bx(-D / 2 + 0.0035, -D / 2 + 0.0035 + (0.0036 if i % 2 == 0 else 0.0022), -0.0123 - i * 0.014,
                -0.0117 - i * 0.014, W / 2, W / 2 + 0.0003) for i in range(5)]
    return {"polymer": [body, plate + tab], "steel_dark": lips(), "hole": floors, "mark_white": ticks}


def m_30():
    """Kestrel 30: the classic curved box, ribbed sides, witness holes, raked floorplate."""
    p = Path(PATH_30)
    body = p.body()
    cuts, floors = witness_path(p, [0.36 + i * 0.08 for i in range(6)])
    body = body_cut(body, cuts, "m30 holes")
    body = body + Compound(children=ribs_on(p, [0.30 + i * 0.065 for i in range(9)], 0.012, shift=-0.004))
    return {"polymer": [ok(body, "m30"), baseplate(p)], "steel_dark": lips(), "hole": floors,
            "mark_white": ticks_path(p, [0.36 + i * 0.08 for i in range(6)])}


def m_drum():
    """Hopper 60: neck into a fat drum with a recessed ribbed face, hub window, rim screws and a winding key."""
    dy, cx, RD, T = -0.112, 0.002, 0.0678, 0.068
    neck = vbox(-D / 2, D / 2, -0.060, TOP, -W / 2, W / 2)
    drum = Pos(cx, dy, 0) * Cylinder(RD, T)
    drum = safe_fillet(drum, drum.edges(), 0.0070)
    for s in (-1, 1):
        ann = Pos(cx, dy, s * (T / 2)) * (Cylinder(0.0600, 0.0030) - Cylinder(0.0215, 0.0032))
        drum = drum - ann
    ribs = []
    for s in (-1, 1):
        for i in range(16):
            a = 360.0 * i / 16
            ribs.append(Pos(cx, dy, s * (T / 2 - 0.0012)) * Rot(0, 0, a) * Pos(0.041, 0, 0) * Box(0.037, 0.0034, 0.0024))
    drum = drum + Compound(children=ribs)
    # seam groove around the rim
    drum = drum - (Pos(cx, dy, 0) * (Cylinder(RD + 0.002, 0.0014) - Cylinder(RD - 0.0010, 0.0016)))
    body = ok(neck + drum, "drum")
    st, glass = [], []
    for s in (-1, 1):
        hub = Pos(cx, dy, s * (T / 2 - 0.0006)) * (Cylinder(0.0190, 0.0030) - Cylinder(0.0110, 0.0040))
        st.append(hub)
        glass.append(Pos(cx, dy, s * (T / 2 - 0.0012)) * Cylinder(0.0112, 0.0012))
        for i in range(6):
            a = math.radians(360.0 * (i + 0.5) / 6)
            st.append(Pos(cx + math.cos(a) * 0.0155, dy + math.sin(a) * 0.0155, s * (T / 2 + 0.0012)) *
                      Cylinder(0.0013, 0.0010))
    st.append(Pos(cx, dy, 0) * Cylinder(0.0058, T + 0.008))
    key = Pos(cx, dy - RD - 0.004, 0) * Box(0.012, 0.010, 0.010)
    st.append(safe_fillet(key, key.edges(), 0.0025))
    st.append(lips())
    return {"polymer": body, "steel_dark": st, "glass": glass}


def m_coffin():
    """Coffin 50: the body swells sideways below the well into a wide quad-stack coffin."""
    p = Path([(0.0, TOP), (0.0, 0.0), (0.002, -0.060), (0.006, -0.130)])

    def sec(t):
        sw = 0.5 - 0.5 * math.cos(math.pi * min(1.0, max(0.0, (t - 0.30) / 0.22)))
        return RectangleRounded(W * (1 + 0.62 * sw), D * (1 + 0.05 * sw), R + 0.003 * sw)

    body = p.body(16, sec)
    ribs = []
    for i in range(7):
        t = 0.60 + i * 0.05
        f = p.frame(t)
        for s in (-1, 1):
            ribs.append(f * Pos(s * (W * 0.81 + 0.0001), 0.0, 0) * Box(0.0026, 0.55 * D, 0.0022))
    body = ok(body + Compound(children=ribs), "coffin")
    f = p.frame(1.0)
    plate = f * Pos(0, 0, 0.0025) * Box(W * 1.62 + 0.004, D + 0.006, 0.007)
    plate = safe_fillet(plate, plate.edges(), 0.0022)
    pad = f * Pos(0, 0, 0.0063) * Box(W * 1.5, D - 0.004, 0.0012)
    return {"polymer": [body, plate], "rubber": pad, "steel_dark": lips()}


def m_clear():
    """Clear 30: smoked transparent shell over the round column, polymer spines and a polymer floorplate."""
    p = Path([(-0.001, TOP), (-0.001, 0.0), (0.004, -0.060), (0.017, -0.118), (0.030, -0.150)])
    outer = p.body(12)
    inner = p.body(12, lambda t: RectangleRounded(W - 0.0024, D - 0.0024, R - 0.0012), 0.0, 1.0)
    shell = ok(outer - inner, "clear shell")
    spines = []
    for e in (-1, 1):
        spines.append(p.body(12, lambda t, e=e: Pos(0, e * (D / 2 - 0.0012)) * RectangleRounded(W + 0.0008, 0.0034,
                                                                                                  0.0012)))
    f = p.frame(1.0)
    plate = f * Rot(0, 0, 0) * Pos(0, 0, 0.0020) * Box(W + 0.003, D + 0.004, 0.006)
    plate = safe_fillet(plate, plate.edges(), 0.0018)
    return {"glass": shell, "polymer": spines + [plate], "steel_dark": lips()}


def m_steel30():
    """Ironside 30: stamped steel curved box, a long pressed rib each side, spot-weld dimples, crimped floorplate."""
    p = Path([(-0.001, TOP), (-0.001, 0.0), (0.005, -0.058), (0.019, -0.114), (0.039, -0.158)])
    body = p.body()
    press = []
    for s in (-1, 1):
        press.append(p.body(10, lambda t, s=s: Pos(s * (W / 2), 0.0005) * RectangleRounded(0.0026, 0.012, 0.0012),
                            0.10, 0.90))
    body = ok(body + Compound(children=press), "steel press")
    dimples = []
    for i in range(10):
        f = p.frame(0.08 + i * 0.09)
        for e in (-1, 1):
            dimples.append(f * Pos(0.0063 * (1 if i % 2 else -1), e * (D / 2 + 0.0003), 0) * Sphere(0.0012))
    body = body_cut(body, dimples, "steel dimples")
    f = p.frame(1.0)
    plate = f * Pos(0, 0, 0.0012) * Box(W + 0.0026, D + 0.0026, 0.0024)
    lip = f * Pos(0, 0, -0.0010) * (Box(W + 0.0026, D + 0.0026, 0.0040) - Box(W - 0.0004, D - 0.0004, 0.0050))
    plate = safe_fillet(plate + lip, (plate + lip).edges().group_by(Axis.Y)[0], 0.0006)
    return {"metal": [body, plate], "steel_dark": lips()}


def m_waffle():
    """Grid 30: curved polymer body with a raised waffle grid down the sides and an over-insertion collar."""
    p = Path(PATH_30)
    body = p.body()
    squares = []
    for i in range(10):
        f = p.frame(0.36 + i * 0.058)
        for j in range(3):
            for s in (-1, 1):
                squares.append(f * Pos(s * (W / 2), -0.0095 + j * 0.0095, 0) * Box(0.0024, 0.0068, 0.0068))
    body = ok(body + Compound(children=squares), "waffle")
    collar = vbox(-D / 2 - 0.0016, D / 2 + 0.0016, -0.006, -0.0005, -W / 2 - 0.0016, W / 2 + 0.0016, R + 0.0016)
    collar = safe_fillet(collar, collar.edges().group_by(Axis.Y)[0], 0.0010)
    f = p.frame(1.0)
    plate = f * Pos(0, 0, 0.0025) * Box(W + 0.004, D + 0.008, 0.006)
    toe = f * Pos(0, -D / 2 - 0.004, 0.0025) * Rot(0, 0, 0) * Box(W - 0.004, 0.006, 0.010)
    plate = safe_fillet(plate + toe, (plate + toe).edges(), 0.0016)
    return {"polymer": [body, collar, plate], "steel_dark": lips()}


def m_stub10():
    """Slimline 10: stubby straight box with a big flared baseplate and a finger shelf."""
    hd = 0.040
    body = vbox(-D / 2, D / 2, -hd, TOP, -W / 2, W / 2)
    body = body + Compound(children=ribs_straight([-0.010, -0.020, -0.030], -0.010, 0.012))
    plate = vbox(-D / 2 - 0.004, D / 2 + 0.008, -hd - 0.012, -hd + 0.001, -W / 2 - 0.004, W / 2 + 0.004, 0.008)
    plate = safe_fillet(plate, plate.edges().group_by(Axis.Y)[0], 0.0035)
    shelf = Pos(D / 2 + 0.006, -hd - 0.004, 0) * Cylinder(0.0065, W + 0.002)
    plate = ok(plate + shelf, "stub plate")
    pad = bx(-D / 2 - 0.002, D / 2 + 0.006, -hd - 0.0128, -hd - 0.0118, -W / 2 - 0.002, W / 2 + 0.002)
    return {"polymer": [body, plate], "rubber": pad, "steel_dark": lips()}


def m_twin():
    """Jungle Pair 60: two curved 30s clamped side by side, the spare hung low beside the one in the well."""
    p = Path(PATH_30)
    a = p.body()
    off = Pos(0, -0.068, 0.042)
    b = off * p.body()
    clamps = []
    for y in (-0.050, -0.092):
        c = bx(-0.022, 0.030, y - 0.006, y + 0.006, -W / 2 - 0.004, 0.042 + W / 2 + 0.004)
        c = safe_fillet(c, c.edges(), 0.0020)
        clamps.append(c - a - b)
    st = [Pos(0.004, y, 0.021) * Rot(0, 0, 0) * Cylinder(0.0028, 0.0100) for y in (-0.050, -0.092)]
    st += [lips(), off * lips()]
    plates = [baseplate(p), off * baseplate(p)]
    return {"polymer": [ok(a, "twin a"), ok(b, "twin b")] + plates, "alu": clamps, "steel_dark": st}


def m_snail():
    """Snail 32: short neck into a side-hung drum (axis fore-aft), concentric face rings and a winding crank."""
    neck = vbox(-D / 2, D / 2, -0.052, TOP, -W / 2, W / 2)
    cy, cz, RD = -0.066, -0.028, 0.044
    drum = Pos(0.001, cy, cz) * Rot(0, 90, 0) * Cylinder(RD, 0.056)
    drum = safe_fillet(drum, drum.edges(), 0.0090)
    rings = [Pos(0.029, cy, cz) * Rot(0, 90, 0) * (Cylinder(r + 0.0012, 0.0016) - Cylinder(r, 0.0018))
             for r in (0.012, 0.020, 0.028)]
    body = ok(neck + drum + Compound(children=rings), "snail")
    arm = Pos(0.031, cy - 0.010, cz) * Box(0.003, 0.024, 0.006)
    knob = Pos(0.0365, cy - 0.020, cz) * Rot(0, 90, 0) * Cylinder(0.0035, 0.009)
    hub = Pos(0.030, cy, cz) * Rot(0, 90, 0) * Cylinder(0.0060, 0.004)
    return {"polymer": body, "steel_dark": [safe_fillet(arm, arm.edges(), 0.0010), knob, hub, lips()]}


def m_sleeve40():
    """Grip Sleeve 40: long curved 40 with a grooved rubber sleeve round its middle and a pull loop."""
    p = Path([(-0.001, TOP), (-0.001, 0.0), (0.005, -0.070), (0.022, -0.140), (0.046, -0.196)])
    body = p.body(14)
    sleeve = p.body(8, lambda t: RectangleRounded(W + 0.0036, D + 0.0036, R + 0.0018), 0.34, 0.62)
    grooves = []
    for i in range(9):
        t = 0.36 + i * 0.03
        f = p.frame(t)
        grooves.append(f * (Box(W + 0.008, D + 0.008, 0.0012) - Box(W + 0.0012, D + 0.0012, 0.0014)))
    sleeve = ok(sleeve - Compound(children=grooves), "sleeve grooves")
    f = p.frame(1.0)
    loop = f * Pos(0, 0, 0.016) * Rot(0, 90, 0) * Torus(0.0090, 0.0022)
    return {"polymer": [ok(body, "sleeve40"), baseplate(p, tab=False)], "rubber": [sleeve, loop],
            "steel_dark": lips()}


def m_saddle():
    """Saddlebag 100: central feed tower with two drums hung either side, domed faces and hub windows."""
    tower = vbox(-D / 2, D / 2, -0.090, TOP, -W / 2, W / 2)
    cx, cy, RD, T = 0.004, -0.106, 0.052, 0.036
    parts = [tower, Pos(cx, cy, 0) * Cylinder(0.026, 0.084)]
    st, glass = [], []
    for s in (-1, 1):
        dr = Pos(cx, cy, s * 0.040) * Cylinder(RD, T)
        dr = safe_fillet(dr, dr.edges(), 0.0090)
        ribs = [Pos(cx, cy, s * (0.040 + T / 2 - 0.0035)) * Rot(0, 0, 360.0 * i / 8) * Pos(0.034, 0, 0) *
                Box(0.026, 0.0034, 0.0030) for i in range(8)]
        parts += [dr] + ribs
        st.append(Pos(cx, cy, s * (0.040 + T / 2 - 0.0010)) * (Cylinder(0.0200, 0.0030) - Cylinder(0.0140, 0.0040)))
        glass.append(Pos(cx, cy, s * (0.040 + T / 2 - 0.0015)) * Cylinder(0.0142, 0.0012))
    body = parts[0]
    for q in parts[1:]:
        body = body + q
    st.append(lips())
    return {"polymer": ok(body, "saddle"), "steel_dark": st, "glass": glass}


def m_ladder():
    """Ladder 25: straight aluminium box with full-length window slots and a knurled flared baseplate."""
    hd = 0.110
    outer = vbox(-D / 2, D / 2, -hd, TOP, -W / 2, W / 2)
    inner = vbox(-D / 2 + 0.0012, D / 2 - 0.0012, -hd + 0.002, TOP - 0.002, -W / 2 + 0.0012, W / 2 - 0.0012, R - 0.0012)
    body = outer - inner
    slots = [Pos(x, -0.058, 0) * Box(0.0050, 0.076, W + 0.01) for x in (-0.0075, 0.0075)]
    slots = [safe_fillet(s, s.edges().filter_by(Axis.Z), 0.0024) for s in slots]
    body = body_cut(body, slots, "ladder slots")
    liner = vbox(-D / 2 + 0.0016, D / 2 - 0.0016, -hd + 0.003, -0.004, -W / 2 + 0.0016, W / 2 - 0.0016, 0.002)
    ticks = [bx(-0.0135, -0.0105 - (0.0012 if i % 2 else 0.0), -0.024 - i * 0.0105, -0.0234 - i * 0.0105,
                W / 2, W / 2 + 0.0003) for i in range(7)]
    plate = vbox(-D / 2 - 0.0035, D / 2 + 0.0035, -hd - 0.008, -hd + 0.0004, -W / 2 - 0.0030, W / 2 + 0.0030, 0.006)
    knurl = [bx(-D / 2 - 0.004, D / 2 + 0.004, -hd - 0.0062 + i * 0.0016, -hd - 0.0056 + i * 0.0016,
                -W / 2 - 0.0035, W / 2 + 0.0035) - vbox(-D / 2 - 0.0029, D / 2 + 0.0029, -hd - 0.01, -hd + 0.001,
                                                          -W / 2 - 0.0024, W / 2 + 0.0024, 0.0055) for i in range(3)]
    plate = body_cut(plate, knurl, "ladder knurl")
    return {"alu": [ok(body, "ladder"), plate], "hole": liner, "mark_white": ticks, "steel_dark": lips()}


def m_crescent():
    """Crescent 45: a deep banana curve with raised spines down the front and back and ribbed flanks."""
    p = Path([(-0.001, TOP), (-0.001, 0.0), (0.008, -0.055), (0.030, -0.108), (0.064, -0.150), (0.105, -0.176)])
    body = p.body(16)
    spines = [p.body(12, lambda t, e=e: Pos(0, e * (D / 2)) * RectangleRounded(0.010, 0.0030, 0.0012), 0.30, 0.98)
              for e in (-1, 1)]
    body = ok(body + Compound(children=spines + ribs_on(p, [0.32 + i * 0.055 for i in range(12)], 0.014)),
              "crescent")
    return {"polymer": [body, baseplate(p)], "steel_dark": lips()}


def m_facet():
    """Bulkhead 30: faceted, deep-chamfered section below the well, diagonal side plates and a wedge floorplate."""
    p = Path([(-0.001, TOP), (-0.001, 0.0), (0.003, -0.060), (0.012, -0.124)])

    def sec(t):
        k = min(1.0, max(0.0, (t - 0.30) / 0.18))
        c = 0.0012 + 0.0060 * k
        w, d = W + 0.003 * k, D + 0.002 * k
        return Polygon((-w / 2 + c, d / 2), (w / 2 - c, d / 2), (w / 2, d / 2 - c), (w / 2, -d / 2 + c),
                       (w / 2 - c, -d / 2), (-w / 2 + c, -d / 2), (-w / 2, -d / 2 + c), (-w / 2, d / 2 - c),
                       align=None)

    body = p.body(14, sec)
    plates = []
    for i in range(5):
        f = p.frame(0.50 + i * 0.09)
        for s in (-1, 1):
            plates.append(f * Pos(s * (W / 2 + 0.0016), 0.0, 0) * Rot(0, 90, 0) * Rot(0, 0, 32) *
                          Box(0.0150, 0.0040, 0.0020))
    body = ok(body + Compound(children=plates), "facet")
    f = p.frame(1.0)
    wedge = f * Pos(0, 0, 0.004) * Box(W + 0.006, D + 0.006, 0.008)
    wedge = wedge - f * Pos(0, -0.030, 0.012) * Rot(30, 0, 0) * Box(W + 0.02, 0.04, 0.012)
    wedge = safe_fillet(wedge, wedge.edges(), 0.0012)
    return {"polymer": [body, wedge], "steel_dark": lips()}


DESIGNS = [m_20, m_30, m_drum, m_coffin, m_clear, m_steel30, m_waffle, m_stub10, m_twin, m_snail, m_sleeve40,
           m_saddle, m_ladder, m_crescent, m_facet]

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
        export_zones(fn.__name__, zones, coarse=1.6)
