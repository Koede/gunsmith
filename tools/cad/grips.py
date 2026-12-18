"""Fifteen pistol grips, sculpted as lofted solids (same mount as scripts/parts/grip.gd: the top seat at y=0, the grip
hanging down and raking rearward).

Each grip is a loft of rounded cross-sections laid perpendicular to its own spine. A design picks the spine, the
distances from the spine to the front strap and the backstrap, the half-width, how boxy the section is, and then
adds its own features (finger grooves, checkering, wraps, fins, pockets, windows). Variant keys match
data/parts/grips.json asset.variant. Zones: polymer / wood / alu / rubber (body), steel_dark, brass.

Run: /tmp/cadenv/bin/python tools/cad/grips.py [name ...]
"""
import math
import sys
from build123d import (Box, Cylinder, Sphere, Torus, Pos, Rot, Axis, Plane, Spline, Wire, Face, Polygon, Compound,
                       RegularPolygon, RectangleRounded, loft, extrude, fillet, Vector)
from common import export_zones, safe_fillet
from receiver import bx, cyl_z
import grip as classic


def ok(shape, name):
    if shape is None or not shape.is_valid or shape.volume <= 0:
        raise RuntimeError(f"{name}: invalid solid")
    return shape


def tang():
    t = bx(-0.0185, 0.0175, -0.008, 0.0, -0.017, 0.017)
    return safe_fillet(t, t.edges(), 0.0022)


def side_cut(face, depth=0.06):
    return extrude(Plane.XY * face, depth, both=True)


class Grip:
    def __init__(self, pts, front, back, hw, e=2.0 / 3.2, n=24):
        self.sp = Spline(*[Vector(x, y, 0) for x, y in pts])
        self.front, self.back, self.hw, self.e, self.n = front, back, hw, e, n

    def at(self, t):
        o = self.sp.position_at(t)
        d = self.sp.tangent_at(t).normalized()
        return o, d, Vector(-d.Y, d.X, 0)   # n points forward (+X side)

    def section(self, t, grow=0.0, npts=28):
        o, d, n = self.at(t)
        pts = []
        for i in range(npts):
            a = 2 * math.pi * i / npts
            c, s = math.cos(a), math.sin(a)
            fr = c >= 0
            u = (self.front(t) if fr else self.back(t)) + grow
            v = self.hw(t, fr) + grow
            uu = u * math.copysign(abs(c) ** self.e, c)
            vv = v * math.copysign(abs(s) ** self.e, s)
            pts.append(o + n * uu + Vector(0, 0, vv))
        return Face(Wire([Spline(*pts, periodic=True)]))

    def body(self, grow=0.0, t0=0.0, t1=1.0, n=None):
        n = n or self.n
        return loft([self.section(t0 + (t1 - t0) * i / n, grow) for i in range(n + 1)], ruled=False)

    def plane(self, t):
        o, d, n = self.at(t)
        return Plane(origin=o, x_dir=n, z_dir=d)

    def finish(self, g, heel=0.0035):
        g = safe_fillet(g, g.edges().group_by(Axis.Y)[0], heel)
        g = g + tang()
        o, d, n = self.at(1.0)
        well = Pos(o.X, o.Y - 0.001, 0) * Rot(90, 0, 0) * Cylinder(0.0036, 0.012)
        return g - well

    def grooves(self, g, ts, depth=0.0009, thick=0.0016):
        """Ring grooves all round, perpendicular to the spine (a slab minus the body shrunk by depth)."""
        inner = self.body(-depth)
        slabs = [self.plane(t) * Box(0.09, 0.09, thick) for t in ts]
        return g - (Compound(children=slabs) - inner)

    def back_serrations(self, g, ts, w=0.0016):
        cuts = []
        for t in ts:
            o, d, n = self.at(t)
            p = o - n * (self.back(t) + 0.0002)
            ang = math.degrees(math.atan2(d.Y, d.X)) + 90
            cuts.append(Pos(p.X, p.Y, 0) * Rot(0, 0, ang) * Box(w, 0.0011, 0.040))
        return g - Compound(children=cuts)

    def window(self, t0, t1, inset_f=0.004, inset_b=0.004, r=0.005):
        """A side window (XY polygon, extruded through Z) following the spine between t0 and t1."""
        pts = []
        for i in range(7):
            t = t0 + (t1 - t0) * i / 6
            o, d, n = self.at(t)
            pts.append(o + n * (self.front(t) - inset_f))
        for i in range(7):
            t = t1 - (t1 - t0) * i / 6
            o, d, n = self.at(t)
            pts.append(o - n * (self.back(t) - inset_b))
        f = Face(Wire([Spline(*pts, periodic=True)]))
        return f

    def checkering(self, g, t0, t1, depth=0.0005, pitch=0.0024, side_z=None):
        """Crossed fine grooves on both side panels between t0 and t1."""
        win = side_cut(self.window(t0, t1, 0.006, 0.005))
        o0, _, _ = self.at(t0)
        o1, _, _ = self.at(t1)
        cx, cy = (o0.X + o1.X) / 2, (o0.Y + o1.Y) / 2
        lines = []
        for k in range(-22, 23):
            for a in (32.0, -32.0):
                lines.append(Pos(cx, cy, 0) * Rot(0, 0, a) * Pos(k * pitch, 0, 0) * Box(0.0006, 0.16, 0.08))
        grid = (Compound(children=lines) & win) - self.body(-depth)
        return g - grid


def rubber_panels(G, g, t0, t1, rake, cx, cy, w=0.027, h=0.072):
    skin = G.body(0.0007, t0, t1, 12)
    out = []
    for s in (-1, 1):
        win = Pos(cx, cy, s * 0.02) * Rot(0, 0, rake) * Box(w, h, 0.02)
        win = safe_fillet(win, win.edges().filter_by(Axis.Z), 0.006)
        out.append((skin & win) - g)
    return out


def screw_heads(z=0.0168):
    out = []
    for s in (-1, 1):
        b = cyl_z(0.0026, s * z - 0.0007, s * z + 0.0007, -0.004, -0.004)
        out.append(safe_fillet(b, b.edges(), 0.0003))
    return out


def sinbump(t, a, b):
    return math.sin(math.pi * min(1.0, max(0.0, (t - a) / (b - a))))


def fingers(t, amp, t0=0.10, t1=0.84, k=3):
    if t0 < t < t1:
        return amp * math.sin(math.pi * (t - t0) / (t1 - t0) * k) ** 2
    return 0.0


# --------------------------------------------------------------------------------------------- designs
def g_classic():
    """Ridge Classic: the original sculpted grip (tools/cad/grip.py)."""
    return classic.build()


def g_slim():
    """Ridge Slim Angle: steep rake, slim and tapering, flat ribbed backstrap."""
    G = Grip([(0.0, -0.006), (-0.026, -0.060), (-0.052, -0.112)],
             lambda t: 0.0168 - 0.0010 * t, lambda t: 0.0136 - 0.0006 * t,
             lambda t, f: 0.0140 * (1 - 0.12 * t), e=0.55)
    g = G.finish(G.body())
    g = G.back_serrations(g, [0.12 + i * 0.07 for i in range(11)])
    return {"polymer": ok(g, "slim"), "steel_dark": screw_heads()}


def g_palm():
    """Ridge Palm-Swell: tall, big swell both sides, full rubber overmould, flared palm shelf."""
    G = Grip([(0.0, -0.006), (-0.012, -0.064), (-0.024, -0.122)],
             lambda t: 0.0195 + 0.0012 * t, lambda t: 0.0160 + 0.0040 * sinbump(t, 0.0, 0.9),
             lambda t, f: 0.0150 + 0.0034 * sinbump(t, 0.0, 1.1) + (0.0030 * (t - 0.9) / 0.1 if t > 0.9 else 0))
    g = G.finish(G.body(), 0.0045)
    panels = rubber_panels(G, g, 0.14, 0.88, -11, -0.0155, -0.066, 0.034, 0.090)
    return {"polymer": ok(g, "palm"), "rubber": panels, "steel_dark": screw_heads()}


def g_walnut():
    """Old Grove Target: walnut, deep finger grooves, a thumb-rest shelf on the left and fine checkering."""
    G = Grip([(0.0, -0.006), (-0.016, -0.064), (-0.030, -0.120)],
             lambda t: 0.0200 - fingers(t, 0.0040), lambda t: 0.0158 + 0.0022 * sinbump(t, 0, 0.8),
             lambda t, f: 0.0152 + 0.0012 * math.sin(math.pi * t) + (0.0016 if not f else 0) * sinbump(t, 0, 0.9))
    g = G.finish(G.body())
    o, d, n = G.at(0.30)
    shelf = Pos(o.X - 0.004, o.Y, -0.0185) * Rot(0, 0, -14) * Box(0.030, 0.006, 0.014)
    shelf = safe_fillet(shelf, shelf.edges(), 0.0026)
    g = ok(g + shelf, "walnut shelf")
    g = G.checkering(g, 0.42, 0.86)
    esc = [Pos(-0.020, -0.080, s * 0.0168) * Cylinder(0.0034, 0.0008) for s in (-1, 1)]
    return {"wood": ok(g, "walnut"), "brass": esc, "steel_dark": screw_heads()}


def g_lattice():
    """Lattice Skeleton: slim frame with big triangular windows straight through the sides."""
    G = Grip([(0.0, -0.006), (-0.020, -0.060), (-0.040, -0.114)],
             lambda t: 0.0175, lambda t: 0.0145, lambda t, f: 0.0128, e=0.6)
    g = G.finish(G.body())
    cuts = []
    for i in range(5):
        t = 0.16 + i * 0.15
        o, d, n = G.at(t)
        up = i % 2 == 0
        a, b = 0.0115, 0.0105
        tip = o + d * (-a if up else a)
        base1 = o + d * (a if up else -a) + n * b
        base2 = o + d * (a if up else -a) - n * (b * 0.85)
        tri = Polygon((tip.X, tip.Y), (base1.X, base1.Y), (base2.X, base2.Y), align=None)
        cuts.append(side_cut(fillet(tri.vertices(), 0.0018)))
    g = ok(g - Compound(children=cuts), "lattice")
    return {"polymer": g, "steel_dark": screw_heads(0.0130)}


def g_vertical():
    """Upright 90: near-vertical round grip ringed with grooves, on a hex base cap."""
    G = Grip([(0.0, -0.006), (-0.003, -0.058), (-0.006, -0.108)],
             lambda t: 0.0170, lambda t: 0.0160, lambda t, f: 0.0150, e=1.0)
    g = G.finish(G.body(), 0.002)
    g = G.grooves(g, [0.22 + i * 0.075 for i in range(9)], 0.0010, 0.0022)
    o, d, n = G.at(1.0)
    cap = Plane(origin=(o.X, o.Y - 0.004, 0), z_dir=(0, -1, 0)) * extrude(RegularPolygon(0.0185, 6), 0.006)
    cap = safe_fillet(cap, cap.edges(), 0.0012)
    return {"polymer": [ok(g, "vertical"), cap], "steel_dark": screw_heads(0.0152)}


def g_beaver():
    """Beavertail Pro: long beavertail over the web of the hand, flared base, checkered sides."""
    G = Grip([(0.0, -0.006), (-0.016, -0.062), (-0.032, -0.118)],
             lambda t: 0.0190 - fingers(t, 0.0018, 0.12, 0.80, 2), lambda t: 0.0152 + 0.0016 * sinbump(t, 0, 0.7),
             lambda t, f: 0.0148 + 0.0012 * math.sin(math.pi * t) + (0.0024 * (t - 0.9) / 0.1 if t > 0.9 else 0))
    g = G.finish(G.body())
    tail = Polygon((-0.016, -0.001), (-0.040, -0.003), (-0.046, -0.008), (-0.040, -0.014), (-0.018, -0.018), align=None)
    tail = extrude(Plane.XY * fillet(tail.vertices(), 0.0030), 0.0125, both=True)
    tail = safe_fillet(tail, tail.edges().filter_by(Axis.Z, reverse=True), 0.0030)
    g = ok(g + tail, "beaver tail")
    panels = rubber_panels(G, g, 0.20, 0.88, -16, -0.0200, -0.070, 0.026, 0.074)
    return {"polymer": ok(g, "beaver"), "rubber": panels, "steel_dark": screw_heads()}


def g_hook():
    """Hook Shelf: finger hook under the guard, front-strap grooves and a hinged storage trapdoor in the base."""
    G = Grip([(0.0, -0.006), (-0.014, -0.062), (-0.028, -0.116)],
             lambda t: 0.0185, lambda t: 0.0155, lambda t, f: 0.0150 + 0.0008 * math.sin(math.pi * t))
    g = G.finish(G.body())
    o, d, n = G.at(0.07)
    hook = Pos(o.X + 0.022, o.Y - 0.001, 0) * Rot(0, 0, -16) * Box(0.012, 0.007, 0.022)
    g = ok(g + safe_fillet(hook, hook.edges(), 0.0028), "hook")
    cuts = []
    for i in range(6):
        t = 0.24 + i * 0.10
        o, d, n = G.at(t)
        p = o + n * (G.front(t) + 0.0004)
        cuts.append(Pos(p.X, p.Y, 0) * Rot(0, 0, -16) * Box(0.0030, 0.0018, 0.040))
    g = ok(g - Compound(children=cuts), "hook grooves")
    o, d, n = G.at(1.0)
    door = Pos(o.X, o.Y - 0.0035, 0) * Rot(0, 0, -15) * Box(0.034, 0.0030, 0.028)
    door = safe_fillet(door, door.edges(), 0.0010)
    pin = Pos(o.X - 0.0175, o.Y - 0.001, 0) * Cylinder(0.0012, 0.030)
    return {"polymer": [g, door], "steel_dark": screw_heads() + [pin]}


def g_wrap():
    """Cord Wrap: slim round core wound with a cord wrap between polymer end caps."""
    G = Grip([(0.0, -0.006), (-0.016, -0.062), (-0.032, -0.116)],
             lambda t: 0.0145, lambda t: 0.0138, lambda t, f: 0.0132, e=1.0)
    g = G.finish(G.body(), 0.002)
    wraps = []
    for i in range(17):
        t = 0.10 + i * 0.048
        pl = G.plane(t)
        wraps.append(pl * Rot(10 if i % 2 else -10, 0, 0) * Torus(0.0141, 0.0018))
    o, d, n = G.at(1.0)
    cap = G.body(0.0016, 0.93, 1.0, 4)
    collar = G.body(0.0014, 0.02, 0.08, 4)
    return {"polymer": [g, cap, collar], "rubber": wraps, "steel_dark": screw_heads(0.0150)}


def g_block():
    """Monolith Block: squared-off section, straight sides, deep grooves across the front strap."""
    G = Grip([(0.0, -0.006), (-0.016, -0.062), (-0.032, -0.116)],
             lambda t: 0.0185, lambda t: 0.0155, lambda t, f: 0.0145, e=0.22)
    g = G.finish(G.body(), 0.002)
    cuts = []
    for i in range(5):
        t = 0.22 + i * 0.13
        o, d, n = G.at(t)
        p = o + n * (G.front(t) + 0.0006)
        cuts.append(Pos(p.X, p.Y, 0) * Rot(0, 0, -16) * Box(0.0050, 0.0032, 0.040))
    g = ok(g - Compound(children=cuts), "block grooves")
    return {"polymer": g, "steel_dark": screw_heads(0.0150)}


def g_billet():
    """Billet Frame: machined aluminium grip with three milled pockets each side."""
    G = Grip([(0.0, -0.006), (-0.016, -0.062), (-0.032, -0.118)],
             lambda t: 0.0185 - fingers(t, 0.0016), lambda t: 0.0150 + 0.0014 * sinbump(t, 0, 0.8),
             lambda t, f: 0.0146 + 0.0008 * math.sin(math.pi * t), e=0.5)
    g = G.finish(G.body())
    pockets = []
    for i in range(3):
        t = 0.24 + i * 0.22
        o, d, n = G.at(t)
        for s in (-1, 1):
            pockets.append(Pos(o.X + 0.0015, o.Y, s * (G.hw(t, True) + 0.004)) * Rot(0, 0, -16) *
                           extrude(RectangleRounded(0.022, 0.017, 0.004), 0.0055, both=True))
    g = ok(g - Compound(children=pockets), "billet pockets")
    return {"alu": g, "steel_dark": screw_heads(0.0150)}


def g_fin():
    """Shark Fin: swept-back grip with a fin ridge down the backstrap and a forward pinky hook at the base."""
    G = Grip([(0.0, -0.006), (-0.022, -0.060), (-0.040, -0.112)],
             lambda t: 0.0180, lambda t: 0.0140, lambda t, f: 0.0140 + 0.0010 * math.sin(math.pi * t))
    g = G.finish(G.body())
    pts = []
    for i in range(9):
        t = 0.05 + i * 0.105
        o, d, n = G.at(t)
        pts.append(o - n * (G.back(t) + 0.0040 * math.sin(math.pi * (0.15 + 0.85 * t))))
    for i in range(9):
        t = 0.89 - i * 0.105
        o, d, n = G.at(t)
        pts.append(o - n * (G.back(t) - 0.0040))
    fin = extrude(Plane.XY * Face(Wire([Spline(*pts, periodic=True)])), 0.0030, both=True)
    fin = safe_fillet(fin, fin.edges(), 0.0020)
    o, d, n = G.at(0.96)
    hook = Pos(o.X + 0.022, o.Y + 0.002, 0) * Rot(0, 0, 24) * Box(0.014, 0.008, 0.024)
    hook = safe_fillet(hook, hook.edges(), 0.0032)
    g = ok(g + fin + hook, "fin")
    return {"polymer": g, "steel_dark": screw_heads()}


def g_soft():
    """Soft Shell: fat, fully rubber-moulded grip ringed with deep ridges, polymer collar and base cap."""
    G = Grip([(0.0, -0.006), (-0.014, -0.062), (-0.028, -0.118)],
             lambda t: 0.0198, lambda t: 0.0172 + 0.0012 * sinbump(t, 0, 0.9),
             lambda t, f: 0.0160 + 0.0010 * math.sin(math.pi * t), e=0.8)
    g = G.finish(G.body(), 0.004)
    g = G.grooves(g, [0.14 + i * 0.062 for i in range(13)], 0.0014, 0.0024)
    collar = G.body(0.0006, 0.0, 0.07, 3)
    cap = G.body(0.0008, 0.95, 1.0, 3)
    return {"rubber": ok(g, "soft"), "polymer": [collar, cap], "steel_dark": screw_heads(0.0170)}


def g_bird():
    """Birdshead: an old-style curved wood grip that curls back into a round pommel, brass escutcheons."""
    G = Grip([(0.0, -0.006), (-0.010, -0.050), (-0.022, -0.090), (-0.046, -0.112)],
             lambda t: 0.0180 + 0.0030 * sinbump(t, 0.78, 1.25),
             lambda t: 0.0150 + 0.0038 * sinbump(t, 0.70, 1.30),
             lambda t, f: 0.0140 + 0.0016 * math.sin(math.pi * t), e=1.0)
    g = G.finish(G.body(), 0.002)
    esc = [Pos(-0.016, -0.060, s * 0.0150) * Cylinder(0.0036, 0.0010) for s in (-1, 1)]
    return {"wood": ok(g, "bird"), "brass": esc, "steel_dark": screw_heads(0.0158)}


def g_flute():
    """Flute Line: straight raked grip with long flutes running down both sides."""
    G = Grip([(0.0, -0.006), (-0.017, -0.062), (-0.034, -0.118)],
             lambda t: 0.0185, lambda t: 0.0155, lambda t, f: 0.0150, e=0.6)
    g = G.finish(G.body())
    o0, d, n = G.at(0.14)
    o1, _, _ = G.at(0.86)
    L = (o1 - o0).length
    ang = math.degrees(math.atan2(d.Y, d.X))
    cuts = []
    for k in (-0.0105, -0.0035, 0.0035, 0.0105):
        for s in (-1, 1):
            c = (o0 + o1) * 0.5 + n * k
            cap = Cylinder(0.0017, L) + Pos(0, 0, L / 2) * Sphere(0.0017) + Pos(0, 0, -L / 2) * Sphere(0.0017)
            cuts.append(Pos(c.X, c.Y, s * (0.0150 + 0.0009)) * Rot(0, 0, ang) * Rot(0, 90, 0) * cap)
    g = ok(g - Compound(children=cuts), "flutes")
    return {"polymer": g, "steel_dark": screw_heads()}


DESIGNS = [g_classic, g_slim, g_palm, g_walnut, g_lattice, g_vertical, g_beaver, g_hook, g_wrap, g_block, g_billet,
           g_fin, g_soft, g_bird, g_flute]

if __name__ == "__main__":
    want = sys.argv[1:]
    for fn in DESIGNS:
        if want and fn.__name__ not in want:
            continue
        try:
            zones = fn()
        except Exception as ex:  # keep going so one bad design doesn't stop the batch
            print("FAILED", fn.__name__, ex)
            continue
        for k, v in zones.items():
            for sh in (v if isinstance(v, list) else [v]):
                if not sh.is_valid:
                    print("WARN invalid", fn.__name__, k)
        export_zones(fn.__name__, zones, coarse=3.0 if fn.__name__ == "g_wrap" else 1.3)
