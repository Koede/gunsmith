"""Ridge R1 / R1S receivers as machined solids. Same outline, slots and anchors as scripts/parts/receiver.gd."""
import sys
from build123d import (Box, Cylinder, Pos, Rot, Axis, Plane, Polyline, Spline, Sketch, Polygon, make_face,
                       extrude, sweep, RectangleRounded, Rectangle, GeomType, Location, Vector, fillet, chamfer)
from common import export_zones, safe_fillet


def bx(x0, x1, y0, y1, z0, z1):
    return Pos((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * Box(x1 - x0, y1 - y0, z1 - z0)


def cyl_x(r, x0, x1, y=0.0, z=0.0):
    return Pos((x0 + x1) / 2, y, z) * Rot(0, 90, 0) * Cylinder(r, x1 - x0)


def cyl_z(r, z0, z1, x, y):
    return Pos(x, y, (z0 + z1) / 2) * Cylinder(r, z1 - z0)


def cyl_y(r, y0, y1, x, z=0.0):
    return Pos(x, (y0 + y1) / 2, z) * Rot(90, 0, 0) * Cylinder(r, y1 - y0)


def rounded_slot_z(x0, x1, y0, y1, z0, z1, r):
    """Rounded-rectangle prism through Z (ports, windows, pockets)."""
    sk = Pos((x0 + x1) / 2, (y0 + y1) / 2) * RectangleRounded(x1 - x0, y1 - y0, r)
    return Pos(0, 0, z0) * extrude(sk, z1 - z0)


def edges_near(shape, x0, x1, y0, y1, z0, z1):
    out = []
    for e in shape.edges():
        c = e.center()
        if x0 <= c.X <= x1 and y0 <= c.Y <= y1 and z0 <= c.Z <= z1:
            out.append(e)
    return out


def rail(x0, x1, y, w, h=0.0042, pitch=0.010, slot=0.0052):
    """Accessory rail: dovetail cross-section extruded along X, recoil slots cut across it, all edges softened."""
    hw = w / 2
    pts = [(-hw + 0.0016, 0), (hw - 0.0016, 0), (hw - 0.0016, 0.0010), (hw, 0.0026), (hw - 0.0016, h),
           (-hw + 0.0016, h), (-hw, 0.0026), (-hw + 0.0016, 0.0010)]
    pl = Plane(origin=(x0, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))
    body = extrude(pl * Polygon(*pts, align=None), x1 - x0, dir=(1, 0, 0))
    body = Pos(0, y, 0) * body
    n = int((x1 - x0) / pitch)
    start = x0 + (x1 - x0 - n * pitch) / 2 + (pitch - slot) / 2
    for i in range(n):
        sx = start + i * pitch
        body = body - bx(sx, sx + slot, y + h - 0.0030, y + h + 0.001, -hw - 0.001, hw + 0.001)
    body = safe_fillet(body, body.edges().filter_by(Axis.Z), 0.00035)
    return body


def build(slim: bool):
    W = 0.036 if slim else 0.040
    hw = W / 2
    x_rear, x_front = -0.205, 0.005
    y_top, y_bot = 0.0255, -0.0235
    px0, px1, py0, py1 = -0.160, -0.108, -0.002, 0.0150

    # ---------------------------------------------------------------- upper
    # forged cross-section: vertical walls up to the port line, then a canted roof that narrows into the rail
    yb = 0.0165
    sec = [(-hw, y_bot + 0.0003), (hw, y_bot + 0.0003), (hw, yb), (hw - 0.0034, y_top), (-hw + 0.0034, y_top), (-hw, yb)]
    pl = Plane(origin=(x_rear, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))
    up = extrude(pl * Polygon(*sec, align=None), x_front - x_rear, dir=(1, 0, 0))
    up = safe_fillet(up, [e for e in up.edges().filter_by(Axis.X) if e.center().Y > 0], 0.0030)
    up = safe_fillet(up, [e for e in up.edges().filter_by(Axis.X) if e.center().Y < 0], 0.0014)
    # nose taper: the front 22 mm of the roof slopes down into the barrel collar
    nose = Plane(origin=(0, 0, -hw - 0.002), x_dir=(1, 0, 0), z_dir=(0, 0, 1)) * Polygon(
        (x_front - 0.024, y_top + 0.004), (x_front + 0.002, y_top - 0.0045), (x_front + 0.002, y_top + 0.004), align=None)
    up = up - extrude(nose, W + 0.004, dir=(0, 0, 1))
    up = safe_fillet(up, up.edges().filter_by(Axis.Z).group_by(Axis.Y)[-1], 0.0012)
    # hollow bore for the bolt carrier and the barrel extension
    up = up - bx(x_rear + 0.006, x_front - 0.004, y_bot + 0.0042, y_top - 0.0042, -hw + 0.0042, hw - 0.0042)
    up = up - cyl_x(0.0122, x_front - 0.006, x_front + 0.001)
    up = up - cyl_x(0.0135, x_rear - 0.001, x_rear + 0.007)
    # ejection port: a real window with rounded corners, edges broken
    up = up - rounded_slot_z(px0, px1, py0, py1, hw - 0.006, hw + 0.001, 0.0022)
    up = safe_fillet(up, edges_near(up, px0 - 0.001, px1 + 0.001, py0 - 0.001, py1 + 0.001, hw - 0.0005, hw + 0.0005), 0.0005)
    # long machined relief forward of the port: a shallow dished pocket on each side, floor radiused into the wall
    for sgn in (-1, 1):
        z0 = hw - 0.0010 if sgn > 0 else -hw - 0.001
        up = up - rounded_slot_z(-0.098, -0.020, 0.0005, 0.0115, z0, z0 + 0.0020, 0.0052)
    # rear relief behind the deflector
    for sgn in (-1, 1):
        z0 = hw - 0.0008 if sgn > 0 else -hw - 0.001
        up = up - rounded_slot_z(-0.199, -0.186, -0.016, 0.010, z0, z0 + 0.0018, 0.0045)
    # brass deflector and forward-assist housing grow out of the side wall
    defl = bx(-0.180, -0.164, -0.002, 0.014, hw - 0.002, hw + 0.0032)
    defl = safe_fillet(defl, defl.edges(), 0.0012)
    fa = cyl_z(0.0068, hw - 0.003, hw + 0.0072, -0.136, -0.0105)
    fa = safe_fillet(fa, fa.edges().group_by(Axis.Z)[-1], 0.0012)
    up = up + defl + fa
    # front collar (barrel nut seat) and rear shoulder
    collar = cyl_x(0.0182, x_front - 0.001, x_front + 0.0085)
    collar = safe_fillet(collar, collar.edges().group_by(Axis.X)[-1], 0.0012)
    up = up + collar
    up = up - cyl_x(0.0118, x_front - 0.002, x_front + 0.0095)
    # top rail, continuous with the handguard rail
    up = up + rail(x_rear + 0.002, x_front + 0.006, y_top - 0.0002, 0.0200 if slim else 0.0215)

    # ---------------------------------------------------------------- lower
    lp = [(-0.205, -0.0235), (0.040, -0.0235), (0.040, -0.050), (0.012, -0.052), (0.012, -0.108), (-0.038, -0.108),
          (-0.038, -0.044), (-0.083, -0.044), (-0.083, -0.058), (-0.115, -0.058), (-0.150, -0.050), (-0.205, -0.046)]
    lo = Pos(0, 0, -hw) * extrude(Polygon(*lp, align=None), W, dir=(0, 0, 1))
    # profile corners: generous radii on inside corners (forged look), smaller on outside corners
    inner = [(0.012, -0.052), (-0.038, -0.044), (-0.083, -0.044)]
    zed = lo.edges().filter_by(Axis.Z)
    def near(e, pts, tol=1.5e-3):
        c = e.center()
        return any(abs(c.X - px) < tol and abs(c.Y - py) < tol for px, py in pts)
    lo = safe_fillet(lo, [e for e in zed if near(e, inner)], 0.0055)
    lo = safe_fillet(lo, [e for e in lo.edges().filter_by(Axis.Z) if not near(e, inner, 6e-3)], 0.0026)
    lo = safe_fillet(lo, [e for e in lo.edges() if abs(abs(e.center().Z) - hw) < 1e-4 and e.center().Y < -0.0245], 0.0024)
    # plan view: the rear narrows toward the buffer boss, the nose narrows into the pivot lug
    plan = [(-0.212, -hw * 0.78), (-0.160, -hw), (0.020, -hw), (0.046, -hw * 0.80),
            (0.046, hw * 0.80), (0.020, hw), (-0.160, hw), (-0.212, hw * 0.78)]
    ppl = Plane(origin=(0, -0.13, 0), x_dir=(1, 0, 0), z_dir=(0, -1, 0))
    lo = lo & extrude(ppl * Polygon(*plan, align=None), 0.14, dir=(0, 1, 0))
    # cross-section: the magwell walls draw in toward the mouth, the rear belly is rounded underneath
    msec = [(-hw, 0.0), (hw, 0.0), (hw, -0.060), (hw - 0.0024, -0.104), (hw - 0.0024, -0.120),
            (-hw + 0.0024, -0.120), (-hw + 0.0024, -0.104), (-hw, -0.060)]
    mpl = Plane(origin=(-0.25, 0, 0), x_dir=(0, 0, -1), z_dir=(1, 0, 0))
    lo = lo & extrude(mpl * Polygon(*msec, align=None), 0.32, dir=(1, 0, 0))
    lo = safe_fillet(lo, [e for e in lo.edges() if e.geom_type == GeomType.LINE and abs(e.center().Y + 0.060) < 2e-3
                          and abs(abs(e.center().Z) - hw) < 1e-3], 0.006)
    # magwell side panels: shallow recessed flats with radiused floors (the serial plate sits in the left one)
    for sgn in (-1, 1):
        z0 = hw - 0.0007 if sgn > 0 else -hw - 0.001
        lo = lo - rounded_slot_z(-0.031, 0.007, -0.101, -0.060, z0, z0 + 0.0017, 0.004)
    # front pivot lug: a rounded boss hanging under the front of the lower
    lug = Pos(0.026, -0.0455, 0) * Cylinder(0.0085, W * 0.62)
    lo = lo + safe_fillet(lug, lug.edges(), 0.0016)
    # sloped grip boss behind the trigger guard and the rear takedown lug
    boss2 = Pos(-0.122, -0.052, 0) * Rot(0, 0, -18) * Box(0.040, 0.012, W * 0.86)
    lo = lo + safe_fillet(boss2, boss2.edges(), 0.0025)
    # magwell: real cavity with a flared mouth
    lo = lo - bx(-0.0345, 0.0105, -0.112, -0.034, -hw + 0.0035, hw - 0.0035)
    # flared magwell mouth: an outer lip band, then break the opening edge
    flare = bx(-0.0395, 0.0145, -0.1085, -0.1015, -hw - 0.0012, hw + 0.0012)
    flare = safe_fillet(flare, flare.edges(), 0.0014)
    lo = lo + flare - bx(-0.0345, 0.0105, -0.112, -0.080, -hw + 0.0035, hw - 0.0035)
    mouth = edges_near(lo, -0.040, 0.016, -0.1090, -0.1080, -hw, hw)
    lo = safe_fillet(lo, mouth, 0.0012)
    # trigger slot, pin holes, mag-release fence ring
    lo = lo - bx(-0.079, -0.049, -0.060, -0.026, -0.0042, 0.0042)
    for (x, y, r) in [(0.0315, -0.0375, 0.0028), (-0.1915, -0.0365, 0.0028), (-0.066, -0.032, 0.0023), (-0.1, -0.0315, 0.0023)]:
        lo = lo - cyl_z(r, -hw - 0.001, hw + 0.001, x, y)
    fence = cyl_z(0.0082, hw - 0.001, hw + 0.0022, -0.030, -0.0545) - cyl_z(0.0058, hw - 0.002, hw + 0.003, -0.030, -0.0545)
    fence = fence - bx(-0.040, -0.020, -0.050, -0.040, hw - 0.002, hw + 0.004)
    fence = safe_fillet(fence, fence.edges().group_by(Axis.Z)[-1], 0.0007)
    lo = lo + fence
    # trigger guard: a swept strap with rounded section, blended into the lower
    gpath = Spline((-0.0365, -0.060, 0), (-0.0435, -0.082, 0), (-0.066, -0.0925, 0), (-0.088, -0.0885, 0), (-0.098, -0.072, 0), (-0.101, -0.0525, 0))
    prof = Plane(origin=gpath @ 0, z_dir=gpath % 0) * RectangleRounded(0.0045, 0.0118, 0.0018)
    guard = sweep(prof, path=gpath)
    fused = lo + guard
    lo = fused if fused.volume > lo.volume * 0.9 else lo  # never let a failed boolean eat the lower
    if slim:
        for i in range(5):
            cx = -0.185 + i * 0.0155
            for s in (-1, 1):
                z0 = hw - 0.0012 if s > 0 else -hw - 0.0002
                lo = lo - rounded_slot_z(cx - 0.005, cx + 0.005, -0.037, -0.032, z0, z0 + 0.0014, 0.0018)
        for s in (-1, 1):
            z0 = hw - 0.0014 if s > 0 else -hw - 0.0002
            lo = lo - rounded_slot_z(-0.023, -0.003, -0.092, -0.072, z0, z0 + 0.0016, 0.004)
    # buffer-tube boss
    boss = cyl_x(0.0188, x_rear - 0.012, x_rear + 0.002)
    boss = safe_fillet(boss, boss.edges().group_by(Axis.X)[0], 0.0014)
    lo = lo + boss
    lo = lo - cyl_x(0.0158, x_rear - 0.013, x_rear + 0.003)

    # ---------------------------------------------------------------- steel hardware
    steel = []
    for (x, y, r, ln) in [(0.0315, -0.0375, 0.0027, W + 0.0012), (-0.1915, -0.0365, 0.0027, W + 0.0012),
                          (-0.066, -0.032, 0.0022, W + 0.0004), (-0.1, -0.0315, 0.0022, W + 0.0004)]:
        p = cyl_z(r, -ln / 2, ln / 2, x, y)
        p = safe_fillet(p, p.edges(), r * 0.25)
        steel.append(p)
        for s in (-1, 1):
            head = cyl_z(r * 1.4, s * ln / 2 - 0.0006, s * ln / 2 + 0.0006, x, y)
            steel.append(safe_fillet(head, head.edges(), r * 0.3))
    plunger = cyl_z(0.0042, hw + 0.004, hw + 0.0115, -0.136, -0.0105)
    plunger = safe_fillet(plunger, plunger.edges().group_by(Axis.Z)[-1], 0.0015)
    for i in range(10):
        a = i * 36
        plunger = plunger - (Pos(-0.136, -0.0105, hw + 0.010) * Rot(0, 0, a) * Pos(0.0043, 0, 0) * Box(0.0010, 0.0008, 0.004))
    steel.append(plunger)
    rel = cyl_z(0.0046, hw - 0.0005, hw + 0.0032, -0.030, -0.0545)
    steel.append(safe_fillet(rel, rel.edges().group_by(Axis.Z)[-1], 0.0012))
    sel = cyl_z(0.0072, -hw - 0.0014, -hw + 0.0002, -0.0845, -0.0345)
    sel = safe_fillet(sel, sel.edges().group_by(Axis.Z)[0], 0.0005)
    sel = sel - bx(-0.0845 - 0.0062, -0.0845 + 0.0062, -0.0352, -0.0338, -hw - 0.002, -hw - 0.0009)
    steel.append(sel)
    catch = bx(-0.050, -0.032, -0.030, -0.021, -hw - 0.0024, -hw + 0.0002)
    catch = safe_fillet(catch, catch.edges(), 0.0007)
    for i in range(4):
        catch = catch - bx(-0.0485 + i * 0.004, -0.0475 + i * 0.004, -0.0218, -0.0205, -hw - 0.003, -hw + 0.001)
    steel.append(catch)
    ring = cyl_x(0.0158, x_rear - 0.016, x_rear - 0.012) - cyl_x(0.0136, x_rear - 0.017, x_rear - 0.011)
    steel.append(ring)

    # ---------------------------------------------------------------- dust cover (moving group)
    dc = rounded_slot_z(px0 + 0.0015, px1 - 0.0015, py0 - 0.0012, py1 + 0.0012, hw - 0.0002, hw + 0.0014, 0.0016)
    dc = safe_fillet(dc, dc.edges().group_by(Axis.Z)[-1], 0.0005)
    dc = dc - bx((px0 + px1) / 2 - 0.004, (px0 + px1) / 2 + 0.004, py1 - 0.004, py1 - 0.0015, hw + 0.0008, hw + 0.002)
    rod = Pos((px0 + px1) / 2, py0 - 0.001, hw + 0.0006) * Rot(0, 90, 0) * Cylinder(0.0012, px1 - px0 + 0.006)

    return {"alu": [up, lo], "steel_dark": steel, "dust_cover__alu": dc, "dust_cover__steel_dark": rod}


if __name__ == "__main__":
    which = sys.argv[1:] or ["r1", "r1s"]
    if "r1" in which:
        export_zones("rx_ridge_r1", build(False))
    if "r1s" in which:
        export_zones("rx_ridge_r1s", build(True))
