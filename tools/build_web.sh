#!/usr/bin/env bash
# Build the Web (Godot 4.4, single-thread, Compatibility renderer) export and package it for a claude.ai artifact.
# Artifact files are size-capped and typed, so: engine wasm -> gzipped engine.bin.wasm (unpacked in the page),
# pck -> gzipped pack.N.bin.wasm. Output: build/artifact/ (publish every file in it, as is, with index.html as the entry).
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
# the pck goes out gzipped too, in pieces under the 32 MiB artifact file limit; .wasm is a type the host serves as it is
gzip -9 -c build/web/index.pck | split -b 30000000 -d -a 1 - build/artifact/pack.
for f in build/artifact/pack.?; do mv "$f" "$f.bin.wasm"; done
PCK_SIZE=$(stat -c %s build/web/index.pck)
PCK_PARTS=$(ls build/artifact/pack.*.bin.wasm | wc -l)
cp build/web/index.js build/web/index.png build/web/index.icon.png build/web/index.audio.worklet.js \
   build/web/index.audio.position.worklet.js build/artifact/
python3 - "$WASM_SIZE" "$PCK_PARTS" "$PCK_SIZE" <<'PY'
import sys
size = sys.argv[1]
parts, pck = sys.argv[2], sys.argv[3]
s = open('build/web/index.html').read()
patch = """<script>
// Artifact files are size-capped and typed: the engine and the game's files ship gzipped and are unpacked on the way in.
(function(){const f=window.fetch.bind(window);
const send=(body,type,size)=>new Response(body.pipeThrough(new DecompressionStream('gzip')),{status:200,headers:{'Content-Type':type,'Content-Length':size}});
const get=u=>f(u).then(r=>{if(!r.ok)throw new Error(u+' '+r.status);return r;});
window.fetch=function(u,o){const url=(typeof u==='string'?u:u.url)||'';
if(/index\\.wasm(\\?.*)?$/.test(url))return get('engine.bin.wasm').then(r=>send(r.body,'application/wasm','WASM'));
if(/index\\.pck(\\?.*)?$/.test(url)){const all=Array.from({length:PARTS},(_,i)=>get('pack.'+i+'.bin.wasm'));
let i=0,rd=null;const joined=new ReadableStream({async pull(c){for(;;){if(!rd){if(i>=all.length){c.close();return;}rd=(await all[i++]).body.getReader();}
const x=await rd.read();if(x.done){rd=null;continue;}c.enqueue(x.value);return;}}});
return all[0].then(()=>send(joined,'application/octet-stream','PCK'));}
return f(u,o);};
// a phone short of memory takes the picture away: say so instead of a black page
addEventListener('DOMContentLoaded',()=>{const k=document.querySelector('canvas');if(!k)return;k.addEventListener('webglcontextlost',()=>{
const d=document.createElement('button');d.textContent='The picture was lost. Tap to load the game again; saved builds are kept where the browser keeps them.';
d.style.cssText='position:fixed;inset:0;z-index:60;border:0;padding:24px;background:#12151b;color:#eef2f7;font:18px system-ui,sans-serif';d.onclick=()=>location.reload();document.body.appendChild(d);});});
})();
</script>
		<script src="index.js"></script>""".replace("PARTS", parts).replace("'WASM'", "'%s'" % size).replace("'PCK'", "'%s'" % pck)
s = s.replace('<script src="index.js"></script>', patch, 1)
meta = '<title>Gunsmith</title>\n\t\t<meta name="claude:search" content="Playable Godot 4 web build of Gunsmith, a 3D gun builder workbench. Pick receivers, barrels, stocks, optics and other fictional parts, swap them, view x-ray internals, explode view, save builds, then fire the gun on an indoor range with paper, plates and a moving target, recoil, reloads and jams. Resembles a weapon customization or gun builder sandbox.">'
s = s.replace('<title>Gunsmith</title>', meta, 1)
open('build/artifact/index.html', 'w').write(s)
PY
ls -la build/artifact
