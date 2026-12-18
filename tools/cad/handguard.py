"""Ridge Float 9 free-float handguard (scripts/parts/handguard.gd hg_mid) as a machined solid.

An octagonal aluminium tube with radiused corners and a round bore, real through-pockets on six flats (you can see
the barrel through them), a top rail continuous with the receiver's, a short bottom rail section, a grooved barrel
nut collar and a steel end cap. Bolts, QD sockets, index marks and anchors stay in the GDScript builder.
"""
import math
from build123d import (Pos, Rot, Axis, Plane, RegularPolygon, Circle, Compound, extrude, fillet, Cylinder,
                       RectangleRounded, Vector)
from common import export_zones, safe_fillet
from receiver import bx, cyl_x, rail

L2 = 0.236
RO = 0.0251                         # apothem (centre to flat)
X0, X1 = 0.006, 0.006 + L2


def build():
    pl = Plane(origin=(X0, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))
    octa = RegularPolygon(RO / math.cos(math.pi / 8), 8, rotation=22.5)
    octa = fillet(octa.vertices(), 0.0028)
    body = extrude(pl * octa, L2, dir=(1, 0, 0))
    body = safe_fillet(body, body.edges().group_by(Axis.X)[-1], 0.0016)
    body = body - cyl_x(0.0222, X0 - 0.001, X1 + 0.001)
    # through-pockets: 7 per flat on the side, lower-side and upper-side flats
    cutters = []
    for a in (-45.0, 45.0, -90.0, 90.0, 135.0, -135.0):
        for i in range(7):
            x = 0.036 + i * 0.027
            slot = Pos(x, 0, 0) * Rot(a, 0, 0) * Pos(0, RO - 0.006, 0) * Rot(-90, 0, 0) * extrude(
                RectangleRounded(0.0205, 0.0042, 0.0020), 0.010)
            cutters.append(slot)
    body = body - Compound(children=cutters)
    # pocket mouths broken so they catch a highlight
    mouths = [e for e in body.edges() if abs(math.hypot(e.center().Y, e.center().Z) - RO) < 0.0012
              and 0.024 < e.center().X < 0.21]
    b2 = safe_fillet(body, mouths, 0.0005)
    body = b2 if b2.is_valid else body
    # rails: top runs the full length (flush with the receiver rail), a short section underneath
    body = body + rail(0.0, X1 + 0.006, RO - 0.0002, 0.0215)
    body = body + Rot(180, 0, 0) * rail(0.115, 0.185, RO - 0.0002, 0.0215)
    # barrel-nut collar with wrench grooves, and anti-rotation tabs that key into the receiver
    nut = cyl_x(0.0262, 0.0, 0.0125) - cyl_x(0.0150, -0.001, 0.014)
    nut = safe_fillet(nut, nut.edges().group_by(Axis.X)[0], 0.0010)
    for i in range(3):
        x = 0.0025 + i * 0.0035
        nut = nut - (cyl_x(0.0275, x, x + 0.0012) - cyl_x(0.0255, x - 0.001, x + 0.0022))
    body = body + nut
    for s in (-1, 1):
        tab = bx(-0.008, 0.002, 0.0205, 0.0245, s * 0.0158 - 0.002, s * 0.0158 + 0.002)
        body = body + safe_fillet(tab, tab.edges(), 0.0007)
    # steel end cap with a bevelled face
    cap = cyl_x(0.0268, X1 + 0.0005, X1 + 0.011) - cyl_x(0.0128, X1, X1 + 0.012)
    cap = safe_fillet(cap, cap.edges().group_by(Axis.X)[-1], 0.0016)
    return {"alu": body, "steel_dark": cap}


if __name__ == "__main__":
    export_zones("hg_ridge_float9", build())
