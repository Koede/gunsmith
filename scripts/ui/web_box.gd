class_name WebBox
extends RefCounted
## A box of the web page itself, over the game, to show or take a line of text. A browser gives a game its clipboard only
## sometimes, and never lets a page in a frame open its own prompt; in a box of the page, copy and paste always work.

const MAKE := """
(function(title, text, act, done, first){
	var old = document.getElementById('gs-box'); if (old) old.remove();
	var b = document.createElement('div'); b.id = 'gs-box';
	b.style.cssText = 'position:fixed;inset:0;z-index:50;display:flex;align-items:center;justify-content:center;background:rgba(5,7,10,.72);font:16px system-ui,sans-serif;color:#eef2f7';
	var c = document.createElement('div');
	c.style.cssText = 'width:min(92vw,460px);background:#1b1f27;border:1px solid #3a4250;border-radius:12px;padding:16px;box-sizing:border-box';
	var h = document.createElement('div'); h.textContent = title; h.style.cssText = 'margin-bottom:10px;line-height:1.35';
	var t = document.createElement('textarea'); t.value = text || first; t.readOnly = text !== ''; t.setAttribute('aria-label', title);
	t.style.cssText = 'width:100%;height:' + (first ? '48px' : '120px') + ';box-sizing:border-box;background:#0f1218;color:#eef2f7;border:1px solid #3a4250;border-radius:8px;padding:8px;font:16px ui-monospace,monospace;resize:none;user-select:text;-webkit-user-select:text';
	var r = document.createElement('div'); r.style.cssText = 'display:flex;gap:8px;margin-top:12px';
	function btn(label, main, fn){ var x = document.createElement('button'); x.textContent = label;
		x.style.cssText = 'flex:1;min-height:44px;border:0;border-radius:8px;font:inherit;color:#eef2f7;background:' + (main ? '#2a7f9e' : '#2b313c'); x.onclick = fn; r.appendChild(x); return x; }
	function end(v){ b.remove(); var k = document.querySelector('canvas'); if (k) k.focus(); done(v); }
	var go = btn(act, true, function(){
		if (text === '') { end(t.value); return; }
		t.focus(); t.select(); t.setSelectionRange(0, t.value.length);
		var ok = false; try { ok = document.execCommand('copy'); } catch (e) {}
		if (!ok && navigator.clipboard) navigator.clipboard.writeText(text).then(function(){ go.textContent = 'Copied'; }, function(){ go.textContent = 'Hold the text to copy it'; });
		else go.textContent = ok ? 'Copied' : 'Hold the text to copy it';
	});
	btn('Close', false, function(){ end(''); });
	['keydown','keyup','keypress','touchstart','touchmove','touchend','mousedown','mouseup','wheel','paste'].forEach(function(e){ b.addEventListener(e, function(ev){ ev.stopPropagation(); }); });
	c.appendChild(h); c.appendChild(t); c.appendChild(r); b.appendChild(c); document.body.appendChild(b);
	t.focus(); if (text !== '' || first) t.select();
})
"""

static var _done                          # kept, or the browser's side of it is collected

## Show `text` to be copied, or with an empty text ask for some, with `first` already written there. `then` gets what was typed, or "" when the box was closed.
static func open(title: String, text: String, button: String, then: Callable, first := "") -> bool:
	if not OS.has_feature("web"):
		return false
	_done = JavaScriptBridge.create_callback(func(args): then.call(str(args[0]) if args.size() > 0 and args[0] != null else ""))
	var win = JavaScriptBridge.get_interface("window")
	if win == null:
		return false
	JavaScriptBridge.eval("window.gsBox = " + MAKE.strip_edges(), true)
	win.gsBox(title, text, button, _done, first)
	return true
