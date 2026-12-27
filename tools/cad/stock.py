"""Ridge Slide collapsible stock shell (the sliding group of scripts/parts/stock.gd st_collapse) as a lofted solid.

The shell is lofted through rounded cross-sections that deepen into a toe toward the butt, bored for the receiver
extension tube, with side flutes, a fused cheek riser, a ridged rubber buttpad and a steel adjustment latch.
The tube itself stays procedural (it is a plain tube).
"""
import math
from build123d import Box, Cylinder, Pos, Rot, Axis, Spline, Wire, Face, loft, extrude, Vector
from common import export_zones, safe_fillet
from receiver import bx, cyl_x, rounded_slot_z

X0, X1 = -0.090, -0.268   # shell front and butt face
N = 14


def dims(t):
    top = 0.0228 + 0.0016 * t
    bot = -(0.0238 + 0.0250 * t ** 1.35)
    hw = 0.0228 - 0.0024 * t
    return top, bot, hw


def section(x, grow=0.0, npts=32):
    t = (X0 - x) / (X0 - X1)
    top, bot, hw = dims(t)
    cy, hh = (top + bot) / 2, (top - bot) / 2 + grow
    hw += grow
    pts = []
    for i in range(npts):
        a = 2 * math.pi * i / npts
        c, s = math.cos(a), math.sin(a)
        e = 2.0 / 3.6 if s < 0 else 2.0 / 3.0  # boxier toe, rounder top
        pts.append(Vector(x, cy + hh * math.copysign(abs(s) ** e, s), hw * math.copysign(abs(c) ** e, c)))
    return Face(Wire([Spline(*pts, periodic=True)]))


def shell_body(grow=0.0, xa=X0, xb=X1, n=N):
    return loft([section(xa + (xb - xa) * i / n, grow) for i in range(n + 1)], ruled=False)


def build():
    sh = shell_body()
    # bore for the tube first (fillets near the loft seam leave the later cut with an invalid solid); the cylinder
    # seam is turned away from the loft seam for the same reason
    sh = sh - Pos((-0.245 + X0 + 0.002) / 2, 0, 0) * Rot(13, 0, 0) * Rot(0, 90, 0) * Cylinder(0.0201, X0 + 0.247)
    # cheek riser: a raised, rounded comb fused onto the top
    riser = bx(-0.232, -0.140, 0.016, 0.0335, -0.0135, 0.0135)
    riser = safe_fillet(riser, riser.edges().filter_by(Axis.X), 0.0058)
    riser = safe_fillet(riser, riser.edges(), 0.0030)
    sh = sh + riser
    # soften the nose (outer loop only) and the bore mouth
    front = sh.edges().group_by(Axis.X)[-1]
    outer = [e for e in front if (e.center().Y ** 2 + e.center().Z ** 2) ** 0.5 > 0.0205]
    inner = [e for e in front if e not in outer]
    sh2 = safe_fillet(sh, outer, 0.0030)
    sh = sh2 if sh2.is_valid else sh
    sh2 = safe_fillet(sh, inner, 0.0008)
    sh = sh2 if sh2.is_valid else sh
    assert sh.is_valid, "bore"
    sh = sh - bx(-0.118, -0.098, -0.034, -0.016, -0.0062, 0.0062)
    # side flutes: long shallow pockets that lighten the shell and give the thumb a rest
    for s in (-1, 1):
        for (xa, xb, ya, yb) in [(-0.232, -0.128, -0.006, 0.010), (-0.250, -0.175, -0.030, -0.014)]:
            z0 = 0.0209 if s > 0 else -0.0209 - 0.0054  # stays 0.8 mm clear of the tube bore
            sh = sh - rounded_slot_z(xa, xb, ya, yb, z0, z0 + 0.0054, 0.0055)
    assert sh.is_valid, 'flutes'
    # sling slot through the toe
    sh = sh - rounded_slot_z(-0.258, -0.236, -0.046, -0.038, -0.03, 0.03, 0.003)

    # rubber: buttpad (the end section grown and pushed rearward) with horizontal ridges, and the riser's top pad
    end = section(X1, 0.0009)
    pad = Pos(-0.0115, 0, 0) * extrude(end, 0.0115, dir=(1, 0, 0))
    pad = safe_fillet(pad, pad.edges().group_by(Axis.X)[0], 0.0030)
    top, bot, _ = dims(1.0)
    for i in range(9):
        y = bot + 0.006 + i * (top - bot - 0.012) / 8
        pad = pad - bx(X1 - 0.0125, X1 - 0.0102, y - 0.0009, y + 0.0009, -0.03, 0.03)
    cheek = rounded_slot_z(-0.224, -0.148, -0.0105, 0.0105, 0, 0.0016, 0.006)
    cheek = Pos(0, 0.0332, 0) * Rot(-90, 0, 0) * cheek
    cheek = safe_fillet(cheek, cheek.edges(), 0.0006)

    # steel latch lever and its pin, plus QD sling sockets on both sides
    latch = bx(-0.117, -0.099, -0.031, -0.0245, -0.0055, 0.0055)
    latch = safe_fillet(latch, latch.edges(), 0.0014)
    for i in range(4):
        latch = latch - bx(-0.115 + i * 0.0042, -0.1138 + i * 0.0042, -0.0322, -0.0298, -0.007, 0.007)
    pin = Pos(-0.101, -0.0215, 0) * Cylinder(0.0016, 0.0145)
    steel = [latch, pin]
    for s in (-1, 1):
        cup = Pos(-0.205, -0.024, s * (dims(0.64)[2] + 0.0003)) * Cylinder(0.0058, 0.0016)
        cup = safe_fillet(cup, cup.edges(), 0.0005)
        steel.append(cup - Pos(-0.205, -0.024, s * (dims(0.64)[2] + 0.0012)) * Cylinder(0.0032, 0.002))
    return {"slider__polymer": sh, "slider__rubber": [pad, cheek], "slider__steel_dark": steel}


if __name__ == "__main__":
    export_zones("st_ridge_slide", build())
