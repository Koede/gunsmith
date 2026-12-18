"""Fifteen distinct triggers for the Ridge fire-control slot, modelled as solids.

Each trigger pivots on its pin at the origin (the GDScript builder animates the whole "trigger" group about Z).
The blade hangs below the pin and bows toward +X (the muzzle); the finger rests on its rear (-X) face, where
shoes, pads and serrations go; it must stay inside the receiver's
trigger guard: local x between -0.030 and +0.022, y above about -0.050. Thickness runs along Z.

These are game props: only the visible blade/shoe shape differs between them.
"""
import math
import sys
from build123d import (Circle, loft, Pos, Rot, Axis, Plane, Polygon, Spline, Cylinder, Sphere, Box, Compound, RectangleRounded,
                       extrude, sweep, fillet, offset, Vector, GeomType)
from common import export_zones, safe_fillet
from receiver import bx, cyl_z

T = 0.0044  # blade thickness (Z)


def plate(pts, thick=T, r2d=0.0012, r3d=0.0010, z=0.0):
    """Polygon (XY) with rounded corners, extruded through Z and edge-rounded."""
    f = Polygon(*pts, align=None)
    try:
        f = fillet(f.vertices(), r2d)
    except Exception:  # noqa: BLE001
        pass
    s = Pos(0, 0, z - thick / 2) * extrude(f, thick, dir=(0, 0, 1))
    return safe_fillet(s, s.edges().filter_by(Axis.Z, reverse=True), r3d)


def curve_pts(c, w0, w1, n=14, face_bias=0.0):
    """Outline around a centreline spline c (list of XY), width tapering w0 -> w1. face_bias pushes width forward."""
    sp = Spline(*[Vector(x, y, 0) for x, y in c])
    front, back = [], []
    for i in range(n + 1):
        t = i / n
        p = sp @ t
        d = sp % t
        nrm = Vector(-d.Y, d.X, 0)
        if nrm.X < 0:
            nrm = -nrm
        w = w0 + (w1 - w0) * t
        front.append((p.X + nrm.X * w * (0.5 + face_bias), p.Y + nrm.Y * w * (0.5 + face_bias)))
        back.append((p.X - nrm.X * w * (0.5 - face_bias), p.Y - nrm.Y * w * (0.5 - face_bias)))
    return front + back[::-1]


def hub():
    """Shared top: pivot boss and the short upper tail, plus the steel pin."""
    disk = Pos(0.0004, 0, -T / 2 - 0.0004) * extrude(Circle(0.0058), T + 0.0008, dir=(0, 0, 1))
    disk = safe_fillet(disk, disk.edges(), 0.0010)
    top = disk + plate([(-0.0040, -0.0020), (0.0060, -0.0020), (0.0066, -0.0080), (-0.0008, -0.0080)],
                                         thick=T + 0.0003, r2d=0.0008)
    boss = cyl_z(0.0046, -T / 2 - 0.0003, T / 2 + 0.0003, 0, 0)
    body = top + safe_fillet(boss, boss.edges(), 0.0006)
    body = body - cyl_z(0.0024, -0.004, 0.004, 0, 0)
    pin = cyl_z(0.0023, -0.0036, 0.0036, 0, 0)
    pin = safe_fillet(pin, pin.edges(), 0.0005)
    return body, pin


def shoe_sweep(c, wz, depth, r=0.0010):
    """A shoe pad swept along the face curve c: wz wide (Z), depth thick (into the blade)."""
    path = Spline(*[Vector(x, y, 0) for x, y in c])
    prof = Plane(origin=path @ 0, z_dir=path % 0) * RectangleRounded(depth, wz, r)
    return sweep(prof, path=path)


def grooves(shape, x0, x1, y0, y1, n, gap=0.0007):
    for i in range(n):
        y = y0 + (y1 - y0) * (i + 0.5) / n
        shape = shape - bx(x0, x1, y - gap / 2, y + gap / 2, -0.01, 0.01)
    return shape


# --------------------------------------------------------------------------------------------- designs
CURVE = [(0.0040, -0.0050), (0.0085, -0.0150), (0.0115, -0.0260), (0.0105, -0.0365)]


def rear_edge(c, w0, w1, t0=0.22, t1=0.97, n=8, out=0.0):
    """Points along the rear (finger) edge of a curved blade, pushed out by `out`."""
    sp = Spline(*[Vector(x, y, 0) for x, y in c])
    pts = []
    for i in range(n + 1):
        t = t0 + (t1 - t0) * i / n
        p, d = sp @ t, sp % t
        nrm = Vector(-d.Y, d.X, 0)
        if nrm.X > 0:
            nrm = -nrm
        w = (w0 + (w1 - w0) * t) / 2 + out
        pts.append((p.X + nrm.X * w, p.Y + nrm.Y * w))
    return pts


def rear_grooves(shape, edge, n, gap=0.0007, depth=0.0010):
    """Grooves across the rear face, each cut `depth` into the blade at the local edge position."""
    sp = Spline(*[Vector(x, y, 0) for x, y in edge])
    for i in range(n):
        q = sp @ ((i + 0.5) / n)
        shape = shape - bx(q.X - 0.006, q.X + depth, q.Y - gap / 2, q.Y + gap / 2, -0.01, 0.01)
    return shape


FLAT_BLADE = [(0.0000, -0.0060), (0.0085, -0.0060), (0.0108, -0.0200), (0.0100, -0.0385), (0.0000, -0.0385)]


def flat_shoe(x=-0.0010, w=0.0030, h=0.0240, wz=0.0092, ang=0.0, r=0.0010, y=-0.0255):
    sh = Pos(x, y, 0) * Rot(0, 0, ang) * Box(w, h, wz)
    return safe_fillet(sh, sh.edges(), r)


def trg_std():
    """Ridge Curved: the standard smooth curved blade with a polished, rounded finger shoe."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0090, 0.0060), r2d=0.0018)
    face = shoe_sweep(rear_edge(CURVE, 0.0090, 0.0060), 0.0068, 0.0026)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin, face]}


def trg_flat():
    """Ridge Flat Shoe: straight blade with a flat aluminium shoe."""
    b, pin = hub()
    blade = plate(FLAT_BLADE)
    return {"trigger__steel_dark": [b + blade], "trigger__alu": [flat_shoe(ang=4)], "trigger__steel_bright": [pin]}


def trg_hook():
    """Talon Hook: curved blade whose tip curls forward into a finger-stop hook."""
    b, pin = hub()
    blade = plate([(0.0005, -0.0060), (0.0085, -0.0060), (0.0108, -0.0160), (0.0112, -0.0280), (0.0130, -0.0345),
                   (0.0180, -0.0350), (0.0200, -0.0378), (0.0170, -0.0405), (0.0100, -0.0405), (0.0050, -0.0370),
                   (0.0030, -0.0280), (0.0000, -0.0170)], r2d=0.0014)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_wide():
    """Saddle Wide: broad saddle-shaped shoe much wider than the blade, cupped across the finger face."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0080, 0.0055))
    edge = rear_edge(CURVE, 0.0080, 0.0055, 0.15, 0.98)
    face = shoe_sweep(edge, 0.0110, 0.0034, 0.0014)
    cup = Pos(edge[4][0] - 0.0100, edge[4][1], 0) * Rot(90, 0, 0) * Cylinder(0.0086, 0.040)
    face = face - cup
    return {"trigger__steel_dark": [b + blade], "trigger__alu": [face], "trigger__steel_bright": [pin]}


def trg_skel():
    """Lattice Skeleton: wide flat blade with two lightening windows cut through it."""
    b, pin = hub()
    blade = plate([(-0.0010, -0.0060), (0.0098, -0.0060), (0.0118, -0.0390), (-0.0010, -0.0400)], thick=0.0050)
    for (y0, y1) in [(-0.0175, -0.0105), (-0.0330, -0.0215)]:
        blade = blade - Pos(0.0050, (y0 + y1) / 2, -0.004) * extrude(RectangleRounded(0.0050, y1 - y0, 0.0018), 0.008)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_serr():
    """Grater Serrated: curved blade with a row of crisp grooves across the finger face."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0095, 0.0065), r2d=0.0018)
    blade = rear_grooves(blade, rear_edge(CURVE, 0.0095, 0.0065, 0.25, 0.95), 8)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_tab():
    """Latchface: flat shoe with a centre slot and a hinged inner tab standing proud of the face."""
    b, pin = hub()
    blade = plate(FLAT_BLADE)
    shoe = flat_shoe(x=-0.0012, w=0.0028, wz=0.0094)
    shoe = shoe - Pos(-0.0022, -0.0255, 0) * Box(0.0030, 0.0180, 0.0026)
    tab = Pos(-0.0028, -0.0255, 0) * Rot(0, 0, 6) * Box(0.0024, 0.0160, 0.0020)
    tab = safe_fillet(tab, tab.edges(), 0.0005)
    return {"trigger__steel_dark": [b + blade, shoe], "trigger__steel_bright": [pin, tab]}


def trg_bow():
    """Longbow: long, deeply swept banana blade that reaches low in the guard."""
    b, pin = hub()
    c = [(0.0030, -0.0050), (0.0100, -0.0170), (0.0150, -0.0310), (0.0130, -0.0440)]
    blade = plate(curve_pts(c, 0.0075, 0.0045, n=18), r2d=0.0014)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_toe():
    """Drop Toe: straight blade that flares forward into a wide toe at the bottom."""
    b, pin = hub()
    blade = plate([(0.0000, -0.0060), (0.0090, -0.0060), (0.0100, -0.0280), (0.0175, -0.0370), (0.0160, -0.0420),
                   (0.0020, -0.0410), (-0.0008, -0.0250)], r2d=0.0020)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_adj():
    """Tuner Adjustable: flat aluminium shoe on a slotted carrier, with two exposed set screws."""
    b, pin = hub()
    blade = plate(FLAT_BLADE)
    blade = blade - Pos(0.0055, -0.0250, -0.004) * extrude(RectangleRounded(0.0022, 0.0120, 0.00105), 0.008)
    shoe = flat_shoe(x=-0.0014, w=0.0034, h=0.0240, wz=0.0100, r=0.0012, y=-0.0250)
    screws = []
    for y in (-0.0200, -0.0300):
        sc = Pos(0.0055, y, T / 2 + 0.0004) * Cylinder(0.0016, 0.0014)
        sc = sc - Pos(0.0055, y, T / 2 + 0.0010) * Rot(0, 0, 30) * Cylinder(0.0008, 0.0012)
        screws.append(sc)
    return {"trigger__steel_dark": [b + blade] + screws, "trigger__alu": [shoe], "trigger__steel_bright": [pin]}


def trg_wedge():
    """Wedge Comp: straight blade whose finger face widens from a thin top to a broad wedge at the bottom."""
    b, pin = hub()
    blade = plate(FLAT_BLADE)
    top = Plane(origin=(-0.0008, -0.0075, 0), x_dir=(1, 0, 0), z_dir=(0, -1, 0)) * RectangleRounded(0.0030, 0.0050, 0.0012)
    bot = Plane(origin=(-0.0014, -0.0390, 0), x_dir=(1, 0, 0), z_dir=(0, -1, 0)) * RectangleRounded(0.0034, 0.0112, 0.0014)
    wedge = loft([top, bot])
    wedge = safe_fillet(wedge, wedge.edges(), 0.0007)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin, wedge]}


def trg_flute():
    """Channel Fluted: curved blade with a milled flute running down each side and along the finger face."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0100, 0.0070), r2d=0.0018)
    edge = rear_edge(CURVE, 0.0100, 0.0070, 0.18, 0.92, n=12, out=-0.0006)
    path = Spline(*[Vector(x, y, 0) for x, y in edge])
    blade = blade - sweep(Plane(origin=path @ 0, z_dir=path % 0) * Circle(0.0012), path=path)
    mid = rear_edge(CURVE, 0.0100, 0.0070, 0.22, 0.88, n=10, out=-0.0046)
    for z in (-T / 2, T / 2):
        mp = Spline(*[Vector(x, y, z) for x, y in mid])
        cut = blade - sweep(Plane(origin=mp @ 0, z_dir=mp % 0) * Circle(0.0009), path=mp)
        blade = cut if cut.is_valid else blade
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


def trg_pad():
    """Grippad: steel blade with a soft ribbed rubber pad moulded over the finger face."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0085, 0.0060))
    edge = rear_edge(CURVE, 0.0085, 0.0060, 0.2, 0.92)
    pad = shoe_sweep(edge, 0.0076, 0.0034, 0.0015)
    pad = rear_grooves(pad, rear_edge(CURVE, 0.0085, 0.0060, 0.28, 0.86, out=0.0017), 5, 0.0006, 0.0006)
    return {"trigger__steel_dark": [b + blade], "trigger__rubber": [pad], "trigger__steel_bright": [pin]}


def trg_gilt():
    """Gilt Match: slim curved blade with a thin, polished gold-tone shoe."""
    b, pin = hub()
    blade = plate(curve_pts(CURVE, 0.0070, 0.0050), thick=0.0036)
    face = shoe_sweep(rear_edge(CURVE, 0.0070, 0.0050, 0.2, 0.97), 0.0060, 0.0018, 0.0007)
    return {"trigger__steel_dark": [b + blade], "trigger__brass": [face], "trigger__steel_bright": [pin]}


def trg_step():
    """Twostep: flat finger face with a ledge halfway down, so the finger feels a step."""
    b, pin = hub()
    blade = plate([(0.0000, -0.0060), (0.0090, -0.0060), (0.0105, -0.0390), (-0.0034, -0.0390), (-0.0034, -0.0232),
                   (-0.0002, -0.0212)], r2d=0.0007)
    return {"trigger__steel_dark": [b + blade], "trigger__steel_bright": [pin]}


DESIGNS = {f.__name__: f for f in [trg_std, trg_flat, trg_hook, trg_wide, trg_skel, trg_serr, trg_tab, trg_bow,
                                   trg_toe, trg_adj, trg_wedge, trg_flute, trg_pad, trg_gilt, trg_step]}

if __name__ == "__main__":
    for name in (sys.argv[1:] or DESIGNS):
        export_zones(name, DESIGNS[name]())
