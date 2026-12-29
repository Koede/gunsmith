#!/usr/bin/env bash
# Build the Web (Godot 4.4, single-thread, Compatibility renderer) export and package it for a claude.ai artifact.
# Artifact files are size-capped and typed, so: engine wasm -> gzipped engine.bin.wasm (unpacked in the page),
# pck -> base64 text. Output: build/artifact/ (publish every file in it, as is, with index.html as the entry).
# Usage: GODOT=/path/to/godot tools/build_web.sh   (needs the 4.4.x web export templates installed)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
rm -rf build/web build/artifact && mkdir -p build/web build/artifact
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
# Fail early on GDScript parse errors (the exporter happily packs a broken script).
if "$GODOT" --headless --path . --check-only --script scripts/workbench.gd 2>&1 | grep -E "SCRIPT ERROR|Parse Error"; then
  echo "workbench.gd does not parse" >&2; exit 1
fi
"$GODOT" --headless --path . --export-release Web build/web/index.html
WASM_SIZE=$(stat -c %s build/web/index.wasm)
gzip -9 -c build/web/index.wasm > build/artifact/engine.bin.wasm
# the pck goes out as base64 text in pieces under the 32 MiB artifact file limit
base64 -w0 build/web/index.pck | split -b 24000000 -d -a 1 - build/artifact/pck.b64.
for f in build/artifact/pck.b64.?; do mv "$f" "$f.txt"; done
PCK_PARTS=$(ls build/artifact/pck.b64.*.txt | wc -l)
cp build/web/index.js build/web/index.png build/web/index.icon.png build/web/index.audio.worklet.js \
   build/web/index.audio.position.worklet.js build/artifact/
python3 - "$WASM_SIZE" "$PCK_PARTS" <<'PY'
import sys
size = sys.argv[1]
parts = int(sys.argv[2])
s = open('build/web/index.html').read()
patch = """<script>
// Artifact files are size-capped and typed: the engine wasm ships gzipped (engine.bin.wasm), the pck as base64 text.
(function(){const f=window.fetch.bind(window);window.fetch=function(u,o){
const url=(typeof u==='string'?u:u.url)||'';
if(/index\\.wasm(\\?.*)?$/.test(url)){return f('engine.bin.wasm').then(r=>{
const b=r.body.pipeThrough(new DecompressionStream('gzip'));
return new Response(b,{status:200,headers:{'Content-Type':'application/wasm','Content-Length':'%s'}});});}
if(/index\\.pck(\\?.*)?$/.test(url)){return Promise.all(Array.from({length:PARTS},(_,i)=>f('pck.b64.'+i+'.txt').then(r=>r.text()))).then(p=>p.join('')).then(t=>{
const bin=atob(t),n=bin.length,a=new Uint8Array(n);for(let i=0;i<n;i++)a[i]=bin.charCodeAt(i);
return new Response(a,{status:200,headers:{'Content-Type':'application/octet-stream','Content-Length':String(n)}});});}
return f(u,o);};})();
</script>
		<script src="index.js"></script>""".replace("PARTS", str(parts)) % size
s = s.replace('<script src="index.js"></script>', patch, 1)
meta = '<title>Gunsmith</title>\n\t\t<meta name="claude:search" content="Playable Godot 4 web build of Gunsmith, a 3D gun builder workbench. Pick receivers, barrels, stocks, optics and other fictional parts, swap them, view x-ray internals, explode view, save builds, then fire the gun on an indoor range with paper, plates and a moving target, recoil, reloads and jams. Resembles a weapon customization or gun builder sandbox.">'
s = s.replace('<title>Gunsmith</title>', meta, 1)
open('build/artifact/index.html', 'w').write(s)
PY
ls -la build/artifact
