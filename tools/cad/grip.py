"""Ridge Classic pistol grip as a lofted, sculpted solid (same mount and rake as scripts/parts/grip.gd g_classic).

The body is lofted through ~30 teardrop cross-sections laid perpendicular to a raked spine: the front edge carries
three finger grooves, the back half swells into the palm, and the base flares into a heel. A thin overmould skin
(the same loft grown by 0.7 mm, clipped to a side panel) becomes the rubber grip panels.
"""
import math
import sys
from build123d import (Box, Cylinder, Pos, Rot, Axis, Plane, Spline, Polyline, Wire, Face, Solid, loft, extrude,
                       make_face, RectangleRounded, Vector, Location)
from common import export_zones, safe_fillet
from receiver import bx, cyl_z, edges_near, rounded_slot_z

TOP = Vector(0.0, -0.006, 0.0)       # spine start, just under the tang plate
BOT = Vector(-0.034, -0.118, 0.0)    # spine end at the heel
N = 30


def spine(t):
    # slight forward bow in the middle so the backstrap reads as a curve, not a straight rake
    p = TOP + (BOT - TOP) * t
    bow = 0.0035 * math.sin(math.pi * t)
    d = (BOT - TOP).normalized()
    n = Vector(-d.Y, d.X, 0)  # forward normal (points to the +X, muzzle side of the spine)
    return p + n * bow, d, n


def front_len(t):
    """Distance from spine to the front strap: three finger grooves between t=0.14 and 0.80."""
    base = 0.0190 + 0.0010 * t
    if 0.10 < t < 0.84:
        s = (t - 0.10) / 0.74
        base -= 0.0026 * math.sin(math.pi * s * 3.0) ** 2
    return base


def back_len(t):
    """Spine to backstrap: palm swell peaking a third of the way down, beavertail at the top."""
    return 0.0150 + 0.0018 * math.sin(math.pi * min(1.0, t * 1.5)) + (0.0030 if t > 0.94 else 0.0) * (t - 0.94) / 0.06


def half_width(t, front):
    w = 0.0148 + 0.0010 * math.sin(math.pi * t)
    if not front:
        w += 0.0012 * math.sin(math.pi * min(1.0, t * 1.3))  # palm swell is on the back half
    if t > 0.93:
        w += 0.0016 * (t - 0.93) / 0.07  # heel flare
    return w


def section(t, grow=0.0, npts=28):
    o, d, n = spine(t)
    pts = []
    for i in range(npts):
        a = 2 * math.pi * i / npts
        c, s = math.cos(a), math.sin(a)
        fr = c >= 0
        u = (front_len(t) if fr else back_len(t)) + grow
        v = half_width(t, fr) + grow
        e = 2.0 / 3.2  # superellipse exponent: rounded-box section
        uu = u * math.copysign(abs(c) ** e, c)
        vv = v * math.copysign(abs(s) ** e, s)
        pts.append(o + n * uu + Vector(0, 0, vv))
    return Face(Wire([Spline(*pts, periodic=True)]))


def body(grow=0.0, t0=0.0, t1=1.0):
    secs = []
    for i in range(N + 1):
        t = t0 + (t1 - t0) * i / N
        secs.append(section(t, grow))
    return loft(secs, ruled=False)


def build():
    g = body()
    g = safe_fillet(g, g.edges().group_by(Axis.Y)[0], 0.0035)  # rounded heel
    # tang plate that seats against the receiver, blended into the top of the grip
    tang = bx(-0.0185, 0.0175, -0.008, 0.0, -0.017, 0.017)
    tang = safe_fillet(tang, tang.edges(), 0.0022)
    g = g + tang
    # screw well in the heel
    g = g - (Pos(BOT.X + 0.0005, BOT.Y - 0.002, 0) * Rot(90, 0, 0) * Pos(0, 0, 0) * Cylinder(0.0036, 0.010))

    # rubber overmould panels: the loft grown by 0.7 mm, clipped to a raked side window on each side
    skin = body(0.0007, 0.18, 0.86)
    rub = []
    for s in (-1, 1):
        win = Pos(-0.0175, -0.068, s * 0.02) * Rot(0, 0, -17) * Box(0.027, 0.072, 0.02)
        win = safe_fillet(win, win.edges().filter_by(Axis.Z), 0.006)
        panel = (skin & win) - g
        rub.append(panel)
    # backstrap serrations: shallow horizontal grooves cut across the back
    for i in range(9):
        t = 0.30 + i * 0.05
        o, d, n = spine(t)
        p = o - n * (back_len(t) + 0.0002)
        g = g - (Pos(p.X, p.Y, 0) * Rot(0, 0, -16) * Box(0.0016, 0.0011, 0.040))
    steel = []
    for s in (-1, 1):
        b = cyl_z(0.0026, s * 0.0168 - 0.0007, s * 0.0168 + 0.0007, -0.004, -0.004)
        steel.append(safe_fillet(b, b.edges(), 0.0003))
    return {"polymer": g, "rubber": rub, "steel_dark": steel}


if __name__ == "__main__":
    export_zones("g_classic", build())  # grips.py exports all fifteen
