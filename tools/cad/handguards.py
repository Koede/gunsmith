"""Fifteen handguards for the ridge_nut seat, modelled as solids.

Mount is the rear face at x=0 (barrel-nut seat) and the guard runs along +X around the barrel. Variant keys match
data/parts/handguards.json asset.variant: the five existing guards are remade here and ten new ones join them.
Railed guards keep their top rail flush with the receiver's (base y=0.0249, top y=0.0291). Anchors, lengths and
slots stay in scripts/parts/handguard.gd (CAD table). Zones: alu / metal / polymer / wood / carbon (body),
steel_dark (nuts, caps, bolts).

Run: /tmp/cadenv/bin/python tools/cad/handguards.py [name ...]
"""
import math
import sys
from build123d import (Pos, Rot, Axis, Plane, Polygon, Box, Cylinder, Sphere, Compound, RegularPolygon, Torus,
                       RectangleRounded, Rectangle, Circle, extrude, revolve, fillet, offset, Vector)
from common import export_zones, safe_fillet
from receiver import bx, cyl_x, rail

RAIL_Y = 0.0249          # rail base, flush with the receiver's top rail
RAIL_W = 0.0215


def PL(x):
    """Section plane at x: local (u, v) -> world (Z=-u, Y=v); extrude along +X."""
    return Plane(origin=(x, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))


def prism(face, x0, x1):
    return extrude(PL(x0) * face, x1 - x0, dir=(1, 0, 0))


def lathe(pts):
    return revolve(Polygon(*pts, align=None), Axis.X)


def radial(x, a, r, shape, z=0.0):
    """Place a cutter/boss built in XY (extruded along +Z) so it points outward at angle a (0 = top, 90 = +Z)."""
    return Pos(x, 0, 0) * Rot(a, 0, 0) * Pos(0, r, z) * Rot(-90, 0, 0) * shape


def slot(lx, w, depth=0.012):
    return extrude(RectangleRounded(lx, w, min(w, lx) * 0.49), depth)


def side_cut(face, depth=0.08):
    """A profile drawn in the XY plane, cut straight through the guard along Z (both sides at once)."""
    return extrude(Plane.XY * face, depth, both=True)


def ok(shape, name):
    if shape is None or not shape.is_valid or shape.volume <= 0:
        raise RuntimeError(f"{name}: invalid solid")
    return shape


def nut(r=0.0262, x1=0.0125, bore=0.0152):
    """Barrel-nut collar with three wrench grooves; the seat every guard shares."""
    n = cyl_x(r, 0.0, x1) - cyl_x(bore, -0.001, x1 + 0.001)
    n = safe_fillet(n, n.edges().group_by(Axis.X)[0], 0.0010)
    for i in range(3):
        x = 0.0025 + i * 0.0035
        n = n - (cyl_x(r + 0.0015, x, x + 0.0012) - cyl_x(r - 0.0007, x - 0.001, x + 0.0022))
    return n


def cap(x0, x1, r=0.0268, bore=0.0128):
    c = cyl_x(r, x0, x1) - cyl_x(bore, x0 - 0.001, x1 + 0.001)
    return safe_fillet(c, c.edges().group_by(Axis.X)[-1], min(0.0016, (x1 - x0) * 0.3))


def section_cap(face, x0, x1, bore=0.0128, grow=0.0004):
    c = prism(offset(face, grow), x0, x1) - cyl_x(bore, x0 - 0.001, x1 + 0.001)
    return safe_fillet(c, c.edges().group_by(Axis.X)[-1], 0.0012)


def top_rail(x0, x1, pad_from=0.0205, w=0.017):
    """Top rail on a saddle pad that reaches down into the body."""
    pad = bx(x0, x1, pad_from, RAIL_Y + 0.0002, -w / 2, w / 2)
    return pad + rail(x0, x1, RAIL_Y, RAIL_W)


def bottom_rail(x0, x1, y_face, pad=0.004):
    """Rail underneath; y_face is the (positive) distance from the axis to the guard's bottom surface."""
    p = bx(x0, x1, y_face - pad, y_face + 0.0002, -0.0085, 0.0085)
    return Rot(180, 0, 0) * (p + rail(x0, x1, y_face, RAIL_W))


def qd(x, a, r_surf):
    """QD sling cup: a round boss with a socket, pointing out at angle a."""
    boss = radial(x, a, r_surf - 0.004, extrude(Circle(0.0056), 0.0062))
    sock = radial(x, a, r_surf + 0.0005, extrude(Circle(0.0033), 0.004))
    return boss - sock


def hex_head(x, a, r, size=0.0021, h=0.0013):
    hd = radial(x, a, r, extrude(RegularPolygon(size, 6), h))
    sock = radial(x, a, r + h * 0.4, extrude(RegularPolygon(size * 0.45, 6), h))
    return hd - sock


def soften_mouths(body, r_face, x0, x1, rad=0.0005, tol=0.0012):
    edges = [e for e in body.edges() if abs(math.hypot(e.center().Y, e.center().Z) - r_face) < tol
             and x0 < e.center().X < x1]
    b2 = safe_fillet(body, edges, rad)
    return b2 if b2.is_valid else body


def octagon(apothem, r_corner=0.0028):
    o = RegularPolygon(apothem / math.cos(math.pi / 8), 8, rotation=22.5)
    return fillet(o.vertices(), r_corner)


# --------------------------------------------------------------------------------------------- designs
def hg_short():
    """Ridge Carbine Guard: two-piece round polymer shell with real vent slots over a steel heat shield."""
    L = 0.172
    shell = lathe([(0.014, 0.0196), (0.014, 0.0230), (0.017, 0.0242), (L - 0.014, 0.0242), (L - 0.010, 0.0230),
                   (L - 0.010, 0.0196)])
    cuts = []
    for a in (35.0, 145.0, -35.0, -145.0, 0.0):
        for i in range(8):
            if a == 0.0 and i % 2:
                continue
            cuts.append(radial(0.032 + i * 0.0155, a, 0.017, slot(0.0105, 0.0040)))
    shell = ok(shell - Compound(children=cuts), "short slots")
    # split seam where the two halves meet
    for s in (-1, 1):
        shell = shell - bx(0.016, L - 0.012, -0.0004, 0.0004, s * 0.0233 - 0.001, s * 0.0233 + 0.001)
    shell = soften_mouths(shell, 0.0242, 0.02, L - 0.02)
    shield = cyl_x(0.0182, 0.013, L - 0.009) - cyl_x(0.0170, 0.012, L - 0.008)
    delta = lathe([(0.0, 0.0155), (0.0, 0.0262), (0.003, 0.0268), (0.010, 0.0268), (0.014, 0.0250),
                   (0.0165, 0.0200), (0.0165, 0.0155)])
    for i in range(3):
        x = 0.0035 + i * 0.0025
        delta = delta - (cyl_x(0.030, x, x + 0.0010) - cyl_x(0.0260, x - 0.001, x + 0.002))
    front = lathe([(L - 0.0115, 0.0160), (L - 0.0115, 0.0236), (L - 0.002, 0.0236), (L, 0.0226), (L, 0.0160)])
    alu = [front, bottom_rail(L * 0.62 - 0.030, L * 0.62 + 0.030, 0.0240)]
    return {"polymer": shell, "steel_dark": [shield, delta], "alu": alu,
            "metal": [qd(0.024, 90.0, 0.0262), qd(0.024, -90.0, 0.0262)]}


def hg_mid():
    """Ridge Float 9: octagonal free-float tube, through-pockets on six flats, flush top rail."""
    L2, RO = 0.236, 0.0251
    X0, X1 = 0.006, 0.006 + L2
    body = prism(octagon(RO), X0, X1)
    body = safe_fillet(body, body.edges().group_by(Axis.X)[-1], 0.0016)
    body = body - cyl_x(0.0222, X0 - 0.001, X1 + 0.001)
    cutters = []
    for a in (-45.0, 45.0, -90.0, 90.0, 135.0, -135.0):
        for i in range(7):
            cutters.append(radial(0.036 + i * 0.027, a, RO - 0.006, slot(0.0205, 0.0042, 0.010)))
    body = ok(body - Compound(children=cutters), "mid pockets")
    body = soften_mouths(body, RO, 0.024, 0.21)
    body = body + rail(0.0, X1 + 0.006, RO - 0.0002, RAIL_W)
    body = body + Rot(180, 0, 0) * rail(0.115, 0.185, RO - 0.0002, RAIL_W)
    for s in (-1, 1):
        tab = bx(-0.008, 0.002, 0.0205, 0.0245, s * 0.0158 - 0.002, s * 0.0158 + 0.002)
        body = body + safe_fillet(tab, tab.edges(), 0.0007)
    st = [nut(), cap(X1 + 0.0005, X1 + 0.011)]
    st += [hex_head(0.008 + i * 0.012, 180.0, RO, 0.0019) for i in range(2)]
    return {"alu": ok(body, "mid"), "steel_dark": st, "metal": [qd(0.022, 90.0, RO), qd(0.022, -90.0, RO)]}


def hg_long():
    """Ridge Quad 14: square tube with big corner chamfers, four full rails, vents and bolts in the chamfers."""
    L = 0.346
    s, c = 0.0250, 0.0115
    sec = Polygon((s - c, s), (s, s - c), (s, -(s - c)), (s - c, -s), (-(s - c), -s), (-s, -(s - c)), (-s, s - c),
                  (-(s - c), s), align=None)
    sec = fillet(sec.vertices(), 0.0015)
    X0, X1 = 0.006, 0.006 + L
    body = prism(sec, X0, X1) - cyl_x(0.0205, X0 - 0.001, X1 + 0.001)
    d = (2 * s - c) / math.sqrt(2)
    cuts = [radial(0.040 + i * 0.033, a, d - 0.006, slot(0.0140, 0.0045, 0.010))
            for a in (45.0, 135.0, -45.0, -135.0) for i in range(9)]
    body = ok(body - Compound(children=cuts), "quad vents")
    body = body + rail(0.0, X1 + 0.006, s - 0.0002, RAIL_W)
    body = body + Rot(180, 0, 0) * rail(0.030, L - 0.020, s - 0.0002, RAIL_W)
    body = body + Rot(90, 0, 0) * rail(0.050, L - 0.030, s - 0.0002, RAIL_W)
    body = body + Rot(-90, 0, 0) * rail(0.050, L - 0.030, s - 0.0002, RAIL_W)
    st = [nut(), cap(X1 + 0.0005, X1 + 0.011, 0.0262)]
    for x in (0.020, X1 - 0.010):
        st += [hex_head(x, a, d, 0.0020) for a in (45.0, 135.0, -45.0, -135.0)]
    return {"alu": ok(body, "quad"), "steel_dark": st}


def hg_walnut():
    """Walnut Classic: turned walnut forend with finger grooves, vent holes, steel bands and a sling swivel."""
    L = 0.180
    wood = lathe([(0.0045, 0.0162), (0.0045, 0.0200), (0.010, 0.0225), (L - 0.016, 0.0225), (L - 0.006, 0.0200),
                  (L - 0.006, 0.0162)])
    grooves = []
    for s in (-1, 1):
        g = cyl_x(0.0034, 0.058, 0.128)
        g = g + Pos(0.058, 0, 0) * Sphere(0.0034) + Pos(0.128, 0, 0) * Sphere(0.0034)
        grooves.append(Pos(0, -0.0035, s * 0.0250) * g)
    wood = ok(wood - Compound(children=grooves), "walnut grooves")
    holes = [radial(0.066 + i * 0.016, a, 0.016, extrude(Circle(0.0024), 0.012))
             for a in (-17.0, 17.0) for i in range(6)]
    wood = ok(wood - Compound(children=holes), "walnut vents")
    for s in (-1, 1):
        z0, z1 = sorted((s * 0.0218, s * 0.0238))
        wood = wood - bx(0.012, L - 0.012, -0.0003, 0.0003, z0, z1)
    liner = cyl_x(0.0178, 0.006, L - 0.008) - cyl_x(0.0168, 0.005, L - 0.007)
    st = [cyl_x(0.0258, 0.0, 0.0050) - cyl_x(0.0152, -0.001, 0.006),
          cyl_x(0.0236, 0.040, 0.050) - cyl_x(0.0220, 0.039, 0.051),
          cap(L - 0.0125, L, 0.0236, 0.0150), liner]
    st.append(Pos(0.045, -0.0236, 0) * Rot(90, 0, 0) * extrude(Circle(0.0019), 0.0008) -
              Pos(0.045, -0.0244, 0) * Box(0.0040, 0.0008, 0.0005))
    stud = Pos(L * 0.6, -0.0255, 0) * Rot(90, 0, 0) * extrude(Circle(0.0034), 0.0060)
    loop = Pos(L * 0.6, -0.0370, 0) * Torus(0.0062, 0.0011)
    st += [stud, loop]
    return {"wood": wood, "steel_dark": st}


def hg_hive():
    """Hive 10: octagonal tube with honeycomb through-cells in clusters on seven flats."""
    L, RO = 0.250, 0.0250
    X0, X1 = 0.006, 0.006 + L
    body = prism(octagon(RO), X0, X1) - cyl_x(0.0215, X0 - 0.001, X1 + 0.001)
    R = 0.0040
    cells = []
    for face in (-90.0, -45.0, 45.0, 90.0, 135.0, -135.0, 180.0):
        for k in range(5):
            for i in range(6):
                x = 0.030 + k * 0.044 + i * 1.5 * R
                z = (R * math.sqrt(3) / 2) * (1 if i % 2 else -1)
                cells.append(radial(x, face, RO - 0.006, extrude(RegularPolygon(0.0033, 6), 0.010), z))
    body = ok(body - Compound(children=cells), "hive cells")
    body = body + rail(0.0, X1 + 0.006, RO - 0.0002, RAIL_W)
    body = body + Rot(180, 0, 0) * rail(0.120, 0.190, RO - 0.0002, RAIL_W)
    c = cap(X1 + 0.0005, X1 + 0.011, 0.0273)
    bolts = [Pos(X1 + 0.011, 0, 0) * Rot(a, 0, 0) * Pos(0, 0.0205, 0) * Rot(0, 90, 0) * extrude(Circle(0.0017), 0.0012)
             for a in range(30, 360, 60)]
    return {"alu": ok(body, "hive"), "steel_dark": [nut(), c] + bolts}


def hg_slick():
    """Slickside 12: smooth round tube, slots only up front, chamfered nose and an integral hand stop."""
    L = 0.305
    body = lathe([(0.012, 0.0205), (0.012, 0.0240), (L - 0.018, 0.0240), (L, 0.0218), (L, 0.0205)])
    cuts = [radial(0.105 + i * 0.045, a, 0.018, slot(0.032, 0.0072)) for a in (90.0, -90.0, 180.0) for i in range(4)]
    body = ok(body - Compound(children=cuts), "slick slots")
    body = soften_mouths(body, 0.0240, 0.08, L - 0.02)
    stop = Polygon((0.246, -0.020), (0.260, -0.0315), (0.269, -0.0315), (0.275, -0.020), align=None)
    stop = extrude(Plane.XY * fillet(stop.vertices(), 0.0022), 0.0055, both=True)
    body = body + stop
    body = body + top_rail(0.0, L, 0.0205)
    return {"alu": ok(body, "slick"), "steel_dark": [nut()],
            "metal": [qd(0.028, 90.0, 0.0240), qd(0.028, -90.0, 0.0240)]}


def hg_delta():
    """Delta Truss: triangular hollow guard, apex down, with alternating triangle windows like a bridge truss."""
    L = 0.260
    X0, X1 = 0.006, 0.006 + L
    sec = Polygon((-0.032, 0.025), (0.032, 0.025), (0.0, -0.042), align=None)
    sec = fillet(sec.vertices(), 0.0060)
    inner = offset(sec, -0.0026)
    body = prism(sec, X0, X1) - prism(inner, X0 - 0.001, X1 + 0.001)
    # outward normal of the right lower face, and its distance from the axis
    n = Vector(0.067, -0.032, 0).normalized()
    a_face = math.degrees(math.atan2(n.X, n.Y))
    d = abs(0.032 * -0.042) / math.hypot(0.032, 0.067)
    cuts = []
    h, w = 0.0125, 0.013
    for side in (1, -1):
        for i in range(13):
            x = 0.036 + i * 0.016
            up = (i % 2 == 0)
            pts = [(x - w, -h), (x + w, -h), (x, h)] if up else [(x - w, h), (x + w, h), (x, -h)]
            tri = fillet(Polygon(*pts, align=None).vertices(), 0.0015)
            cuts.append(Rot(side * a_face, 0, 0) * Pos(0, d - 0.002, 0.0045) * Rot(-90, 0, 0) *
                        extrude(tri, 0.007, both=True))
    body = ok(body - Compound(children=cuts), "delta truss")
    body = body + top_rail(0.0, X1 + 0.006, 0.0215)
    front = section_cap(sec, X1, X1 + 0.009)
    return {"alu": ok(body, "delta"), "steel_dark": [nut(), front]}


def hg_weave():
    """Weave Carbon 11: carbon-fibre tube between machined aluminium collars, bonded top rail."""
    L = 0.285
    tube = cyl_x(0.0235, 0.022, L - 0.016) - cyl_x(0.0210, 0.021, L - 0.015)
    rear = cyl_x(0.0268, 0.0, 0.026) - cyl_x(0.0152, -0.001, 0.027)
    rear = safe_fillet(rear, rear.edges().group_by(Axis.X)[-1], 0.0012)
    for i in range(3):
        x = 0.0025 + i * 0.0035
        rear = rear - (cyl_x(0.030, x, x + 0.0012) - cyl_x(0.0260, x - 0.001, x + 0.0022))
    rear = rear - bx(0.012, 0.027, -0.030, -0.018, -0.0006, 0.0006)            # pinch slot underneath
    front = lathe([(L - 0.018, 0.0200), (L - 0.018, 0.0256), (L - 0.003, 0.0256), (L, 0.0240), (L, 0.0200)])
    band = cyl_x(0.0250, L * 0.62 - 0.032, L * 0.62 + 0.032) - cyl_x(0.0234, L * 0.62 - 0.033, L * 0.62 + 0.033)
    alu = [rear, front, band, top_rail(0.0, L, 0.0215), bottom_rail(L * 0.62 - 0.030, L * 0.62 + 0.030, 0.0249)]
    st = [Pos(0.0195, -0.0225, s * 0.0090) * Rot(90, 0, 0) * extrude(Circle(0.0020), 0.0030) for s in (-1, 1)]
    return {"carbon": tube, "alu": alu, "steel_dark": st}


def hg_ribcage():
    """Ribcage: open frame of rings tied by a rail spine and three rod spars; the barrel shows through."""
    L = 0.240
    parts = []
    for i in range(9):
        x = 0.014 + i * 0.0283
        r = cyl_x(0.0255, x, x + 0.0045) - cyl_x(0.0200, x - 0.001, x + 0.0055)
        parts.append(safe_fillet(r, r.edges(), 0.0007))
    frame = parts[0]
    for p in parts[1:]:
        frame = frame + p
    for a in (120.0, -120.0, 180.0):
        rod = Rot(a, 0, 0) * Pos(0, 0.0228, 0) * cyl_x(0.0030, 0.012, L + 0.010)
        frame = frame + rod
    frame = frame + top_rail(0.012, L + 0.018, 0.0225, 0.012)
    frame = ok(frame, "ribcage")
    return {"metal": frame, "steel_dark": [nut(), cap(L + 0.016, L + 0.024, 0.0262, 0.0150)]}


def hg_shroud():
    """Dragoon Shroud: perforated steel cooling jacket with a tapered nose and a grooved rear collar."""
    L = 0.220
    jacket = lathe([(0.014, 0.0222), (0.014, 0.0245), (L - 0.036, 0.0245), (L - 0.010, 0.0190), (L, 0.0190),
                    (L, 0.0158), (L - 0.010, 0.0158), (L - 0.036, 0.0222)])
    holes = []
    for i in range(14):
        x = 0.030 + i * 0.0105
        for k in range(9):
            a = k * 40.0 + (20.0 if i % 2 else 0.0)
            holes.append(radial(x, a, 0.019, extrude(Circle(0.0029), 0.010)))
    jacket = ok(jacket - Compound(children=holes), "shroud holes")
    jacket = soften_mouths(jacket, 0.0245, 0.02, 0.18, 0.0004)
    collar = lathe([(0.0, 0.0152), (0.0, 0.0258), (0.002, 0.0266), (0.014, 0.0266), (0.017, 0.0250),
                    (0.017, 0.0152)])
    for i in range(5):
        x = 0.0035 + i * 0.0022
        collar = collar - (cyl_x(0.030, x, x + 0.0009) - cyl_x(0.0258, x - 0.001, x + 0.002))
    return {"metal": jacket, "steel_dark": collar}


def hg_keel():
    """Keel Wedge: tall teardrop section, flat-sided, with raked parallelogram lightening slots."""
    L = 0.270
    X0, X1 = 0.006, 0.006 + L
    sec = Polygon((-0.026, 0.025), (0.026, 0.025), (0.026, 0.002), (0.009, -0.034), (-0.009, -0.034), (-0.026, 0.002),
                  align=None)
    sec = fillet(sec.vertices(), 0.0040)
    body = prism(sec, X0, X1) - prism(offset(sec, -0.0028), X0 - 0.001, X1 + 0.001)
    cuts = []
    for i in range(10):
        x = 0.040 + i * 0.022
        par = Polygon((x - 0.0050 - 0.0046, 0.0045), (x + 0.0050 - 0.0046, 0.0045), (x + 0.0050 + 0.0046, 0.0205),
                      (x - 0.0050 + 0.0046, 0.0205), align=None)
        cuts.append(side_cut(fillet(par.vertices(), 0.0014)))
    body = ok(body - Compound(children=cuts), "keel slots")
    # a row of small drain holes along the keel's lower flanks
    holes = [Pos(0, 0, 0) * radial(0.050 + i * 0.022, a, 0.010, extrude(Circle(0.0022), 0.020))
             for a in (152.0, -152.0) for i in range(9)]
    body = ok(body - Compound(children=holes), "keel holes")
    body = body + top_rail(0.0, X1 + 0.006, 0.0215)
    return {"alu": ok(body, "keel"), "steel_dark": [nut(), section_cap(sec, X1, X1 + 0.009)]}


def hg_cooler():
    """Cooler Fin: slim tube carrying a stack of turned cooling fins, front and rear collars."""
    L = 0.210
    core = cyl_x(0.0185, 0.014, L) - cyl_x(0.0165, 0.013, L + 0.001)
    fins = []
    for i in range(22):
        x = 0.024 + i * 0.0080
        f = cyl_x(0.0262, x, x + 0.0024) - cyl_x(0.0180, x - 0.001, x + 0.0034)
        fins.append(f)
    body = core
    for f in fins:
        body = body + f
    body = soften_mouths(body, 0.0262, 0.02, 0.2, 0.0006, 0.0006)
    front = lathe([(L - 0.016, 0.0165), (L - 0.016, 0.0222), (L - 0.002, 0.0222), (L, 0.0212), (L, 0.0165)])
    body = ok(body + front, "cooler")
    return {"metal": body, "steel_dark": [nut()]}


def hg_sled():
    """Ribbed Sled: chunky moulded forend, rounded-box section, wrap-around finger ribs and a flared hand stop."""
    L = 0.200
    X0, X1 = 0.014, 0.014 + L - 0.010
    sec = Pos(0, -0.005) * RectangleRounded(0.050, 0.054, 0.012)
    body = prism(sec, X0, X1) - prism(offset(sec, -0.0030), X0 - 0.001, X1 + 0.001)
    body = safe_fillet(body, body.edges().group_by(Axis.X)[-1], 0.0016)
    grooves = []
    for i in range(12):
        x = 0.040 + i * 0.0085
        ring = prism(offset(sec, 0.002), x, x + 0.0026) - prism(offset(sec, -0.0011), x - 0.001, x + 0.0036)
        grooves.append(ring)
    body = ok(body - Compound(children=grooves), "sled ribs")
    lip = prism(offset(sec, 0.0045), X1 - 0.020, X1 - 0.010) - prism(offset(sec, -0.0010), X1 - 0.021, X1 - 0.009)
    lip = lip - bx(X1 - 0.03, X1, 0.008, 0.05, -0.05, 0.05)
    lip = safe_fillet(lip, lip.edges(), 0.0012)
    body = ok(body + lip, "sled lip")
    return {"polymer": body, "steel_dark": [nut()]}


def hg_lattice():
    """Diamond Spar: two flat side plates cut into a diamond-and-triangle lattice, rails top and bottom."""
    L = 0.290
    X0, X1 = 0.012, 0.012 + L - 0.012
    frame = bx(X0, X1, -0.0251, 0.0251, -0.0255, 0.0255) - bx(X0 - 0.001, X1 + 0.001, -0.0215, 0.0215, -0.0215, 0.0215)
    frame = safe_fillet(frame, frame.edges().filter_by(Axis.X).filter_by_position(Axis.Y, 0.024, 0.03), 0.0025)
    cuts = []
    hx, hy = 0.0080, 0.0145
    for i in range(11):
        x = 0.040 + i * 0.022
        dia = Polygon((x - hx, 0), (x, hy), (x + hx, 0), (x, -hy), align=None)
        cuts.append(side_cut(fillet(dia.vertices(), 0.0012)))
        if i < 10:
            xm = x + 0.011
            for s in (1, -1):
                tri = Polygon((xm - 0.008, s * 0.0165), (xm + 0.008, s * 0.0165), (xm, s * 0.0020), align=None)
                cuts.append(side_cut(fillet(tri.vertices(), 0.0012)))
    frame = ok(frame - Compound(children=cuts), "lattice")
    frame = frame + rail(0.0, X1 + 0.006, RAIL_Y, RAIL_W)
    frame = frame + Rot(180, 0, 0) * rail(0.030, L - 0.020, 0.0249, RAIL_W)
    front = bx(X1, X1 + 0.008, -0.0255, 0.0255, -0.0259, 0.0259) - cyl_x(0.0128, X1 - 0.001, X1 + 0.009)
    front = safe_fillet(front, front.edges().filter_by(Axis.X), 0.0030)
    return {"alu": ok(frame, "lattice"), "steel_dark": [nut(), front]}


def hg_slab():
    """Monolith Slab: squared, deep-chamfered box section with long side windows and drilled chamfers."""
    L = 0.320
    X0, X1 = 0.006, 0.006 + L
    w, top, bot, c = 0.026, 0.0250, -0.0285, 0.008
    sec = Polygon((-w + c, top), (w - c, top), (w, top - c), (w, bot + c), (w - c, bot), (-w + c, bot), (-w, bot + c),
                  (-w, top - c), align=None)
    sec = fillet(sec.vertices(), 0.0012)
    body = prism(sec, X0, X1) - prism(offset(sec, -0.0030), X0 - 0.001, X1 + 0.001)
    cuts = [side_cut(Pos(xc, -0.003) * RectangleRounded(0.080, 0.012, 0.0055)) for xc in (0.065, 0.160, 0.255)]
    body = ok(body - Compound(children=cuts), "slab windows")
    # recessed panel frames around the windows (shallow steps on the side faces)
    steps = []
    for xc in (0.065, 0.160, 0.255):
        for s in (1, -1):
            steps.append(Pos(0, 0, s * w) * extrude(Plane.XY * (Pos(xc, -0.003) * RectangleRounded(0.088, 0.020, 0.008)),
                                                    0.0016, both=True))
    body = ok(body - Compound(children=steps), "slab steps")
    holes = [radial(0.030 + i * 0.026, s * 135.0, 0.020, extrude(Circle(0.0021), 0.020))
             for s in (1, -1) for i in range(11)]
    body = ok(body - Compound(children=holes), "slab holes")
    body = body + rail(0.0, X1 + 0.006, RAIL_Y, RAIL_W)
    body = body + bottom_rail(L * 0.62 - 0.040, L * 0.62 + 0.040, 0.0285, 0.003)
    return {"alu": ok(body, "slab"), "steel_dark": [nut(), section_cap(sec, X1, X1 + 0.008)]}


DESIGNS = [hg_short, hg_mid, hg_long, hg_walnut, hg_hive, hg_slick, hg_delta, hg_weave, hg_ribcage, hg_shroud,
           hg_keel, hg_cooler, hg_sled, hg_lattice, hg_slab]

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
        export_zones(fn.__name__, zones, coarse=2.2)
