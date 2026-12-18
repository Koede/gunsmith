"""Shared helpers for CAD-modelled parts (build123d / OpenCascade).

Parts are modelled as real solids in the game's axes (+X muzzle, +Y up, Z lateral, metres): boolean cuts make real
holes and pockets, and fillets/chamfers blend every join, so nothing reads as blocks pushed together. Each material
zone (and each moving group) is exported as its own binary glTF per LOD into assets/cad/<part_id>/, and the Godot
builders pull those meshes in through ModelBuilder.add_cad(). Anchors and animation stay in the GDScript builders.

Run: /path/to/python tools/cad/<part>.py   (needs `pip install build123d`)
"""
from pathlib import Path
from build123d import Location, Unit, export_gltf, Compound, scale

ROOT = Path(__file__).resolve().parents[2]

# linear / angular deflection per LOD (metres, radians)
LODS = [(0.00012, 0.22), (0.0004, 0.45), (0.0012, 0.9)]


def bake(shape):
    """Apply a shape's placement to its geometry so the glTF writer emits plain meshes with identity nodes."""
    from OCP.BRepBuilderAPI import BRepBuilderAPI_Transform
    from OCP.TopLoc import TopLoc_Location
    from build123d import Shape
    w = shape.wrapped
    t = w.Location().Transformation()
    base = w.Located(TopLoc_Location())
    return Shape.cast(BRepBuilderAPI_Transform(base, t, True).Shape())


def export_zones(part_id: str, zones: dict, coarse: float = 1.0) -> None:
    """zones: {"<group>__<zone>" or "<zone>": Shape or [Shape, ...]} -> assets/cad/<part_id>/<key>_lod<i>.glb

    coarse > 1 loosens tessellation for long parts with many small features (handguards), which otherwise
    mesh every hole and fillet as finely as a trigger."""
    out = ROOT / "assets" / "cad" / part_id
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.glb"):
        old.unlink()
    for key, shapes in zones.items():
        if not isinstance(shapes, (list, tuple)):
            shapes = [shapes]
        shapes = [bake(sh) for sh in shapes]
        comp = Compound(children=list(shapes))
        # export_gltf turns OCC's Z-up into glTF Y-up by rotating -90 deg about X; we model Y-up already, so pre-rotate.
        comp = comp.moved(Location((0, 0, 0), (1, 0, 0), 90))
        # OpenCascade meshes curved faces badly at metre scale (tori explode into tens of thousands of triangles),
        # so tessellate a millimetre copy and let the writer convert back to metres.
        comp = scale(comp, 1000.0)
        for i, (lin, ang) in enumerate(LODS):
            tmp = out / f"_{key}_lod{i}.tmp.glb"
            export_gltf(comp, str(tmp), unit=Unit.MM, binary=True,
                        linear_deflection=lin * 1000.0 * coarse, angular_deflection=min(ang * coarse, 1.2))
            merge_glb(tmp, out / f"{key}_lod{i}.glb")
            tmp.unlink()
    print("exported", part_id, sorted(zones))


def safe_fillet(shape, edges, r):
    """Fillet if OpenCascade can, otherwise return the shape unchanged (keeps the pipeline running)."""
    from build123d import fillet
    if not edges:
        return shape
    for rr in (r, r * 0.7, r * 0.45):
        try:
            return fillet(edges, rr)
        except Exception:  # noqa: BLE001
            continue
    print("  fillet skipped:", r)
    return shape


# ---------------------------------------------------------------------------------------------------------------
# OpenCascade writes one glTF primitive per B-rep face, which is more surfaces than a Godot mesh may hold. Merge
# everything into one mesh with one primitive (positions, normals, uint32 indices), node transforms baked in.

import json
import struct
import numpy as np

_CT = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def _read_glb(path):
    b = Path(path).read_bytes()
    jl = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack("<I", b[off:off + 4])[0]
    binc = b[off + 8: off + 8 + bl]
    return j, binc


def _acc(j, binc, i):
    a = j["accessors"][i]
    bv = j["bufferViews"][a["bufferView"]]
    dt = _CT[a["componentType"]]
    n = _NC[a["type"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    arr = np.frombuffer(binc, dtype=dt, count=a["count"] * n, offset=start)
    return arr.reshape(a["count"], n) if n > 1 else arr


def _node_mat(nd):
    if "matrix" in nd:
        return np.array(nd["matrix"], dtype=np.float64).reshape(4, 4).T
    m = np.eye(4)
    if "scale" in nd:
        m = np.diag(list(nd["scale"]) + [1.0]) @ m
    if "rotation" in nd:
        x, y, z, w = nd["rotation"]
        r = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                      [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                      [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])
        rm = np.eye(4)
        rm[:3, :3] = r
        m = rm @ m
    if "translation" in nd:
        t = np.eye(4)
        t[:3, 3] = nd["translation"]
        m = t @ m
    return m


def merge_glb(src, dst):
    j, binc = _read_glb(src)
    P, N, I = [], [], []
    count = 0

    def walk(ni, parent):
        nonlocal count
        nd = j["nodes"][ni]
        m = parent @ _node_mat(nd)
        if "mesh" in nd:
            nm = np.linalg.inv(m[:3, :3]).T
            for prim in j["meshes"][nd["mesh"]]["primitives"]:
                p = _acc(j, binc, prim["attributes"]["POSITION"]).astype(np.float64)
                ix = _acc(j, binc, prim["indices"]).astype(np.uint32) if "indices" in prim else np.arange(len(p), dtype=np.uint32)
                if prim.get("mode", 4) != 4 or len(ix) < 3 or len(ix) % 3:
                    print("  skipped a non-triangle primitive")
                    continue
                if "NORMAL" in prim["attributes"]:
                    n = _acc(j, binc, prim["attributes"]["NORMAL"]).astype(np.float64)
                else:  # some faces come without normals: accumulate area-weighted face normals per vertex
                    n = np.zeros_like(p)
                    tri = ix.reshape(-1, 3)
                    fn = np.cross(p[tri[:, 1]] - p[tri[:, 0]], p[tri[:, 2]] - p[tri[:, 0]])
                    for k in range(3):
                        np.add.at(n, tri[:, k], fn)
                    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
                p = (m[:3, :3] @ p.T).T + m[:3, 3]
                n = (nm @ n.T).T
                n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
                if np.linalg.det(m[:3, :3]) < 0:
                    ix = ix.reshape(-1, 3)[:, ::-1].reshape(-1)
                P.append(p); N.append(n); I.append(ix + count)
                count += len(p)
        for c in nd.get("children", []):
            walk(c, m)

    for root in j["scenes"][j.get("scene", 0)]["nodes"]:
        walk(root, np.eye(4))
    P = np.concatenate(P).astype(np.float32)
    N = np.concatenate(N).astype(np.float32)
    I = np.concatenate(I).astype(np.uint32)
    pb, nb, ib = P.tobytes(), N.tobytes(), I.tobytes()
    body = pb + nb + ib
    gj = {"asset": {"version": "2.0", "generator": "gunsmith tools/cad"}, "scene": 0,
          "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": Path(dst).stem}],
          "meshes": [{"primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1}, "indices": 2}]}],
          "buffers": [{"byteLength": len(body)}],
          "bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": len(pb), "target": 34962},
                          {"buffer": 0, "byteOffset": len(pb), "byteLength": len(nb), "target": 34962},
                          {"buffer": 0, "byteOffset": len(pb) + len(nb), "byteLength": len(ib), "target": 34963}],
          "accessors": [{"bufferView": 0, "componentType": 5126, "count": len(P), "type": "VEC3",
                         "min": P.min(0).tolist(), "max": P.max(0).tolist()},
                        {"bufferView": 1, "componentType": 5126, "count": len(N), "type": "VEC3"},
                        {"bufferView": 2, "componentType": 5125, "count": len(I), "type": "SCALAR"}]}
    js = json.dumps(gj, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    body += b"\0" * ((4 - len(body) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(body)
    out = struct.pack("<III", 0x46546C67, 2, total) + struct.pack("<II", len(js), 0x4E4F534A) + js + \
        struct.pack("<II", len(body), 0x004E4942) + body
    Path(dst).write_bytes(out)
