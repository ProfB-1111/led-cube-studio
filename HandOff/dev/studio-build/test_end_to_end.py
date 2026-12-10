"""End-to-end browser test of LED Cube Studio V3 with a fake cube on a fake Web Serial port.
The fake cube runs Player V2 at 115200 8N1 and, after A5 'B' 'I' 'S' 'P' (or a simulated
power cycle), a fake STC12 bootloader replaying stcgal's real STC12C5A60S2 trace.
The gallery server is faked by overriding fetch."""
import json, sys, subprocess
from playwright.sync_api import sync_playwright

import os
HERE = os.path.dirname(os.path.abspath(__file__))
URL = "file://" + os.path.join(HERE, "out", "admin.html")   # run build.py first
TRACE = open(os.path.join(HERE, "..", "flasher-tests", "trace.json")).read()

FAKE = r"""
(() => {
const TRACE = __TRACE__;
const F = window.__fake = { opens: [], packets: [], errors: [], mode: "player", log: [], flash: new Uint8Array(65536).fill(255),
  respDelay: 110, bootReady: false, resets: 0, frames: 0 };
let ctrl = null, port;
const frame = p => { const a = [0x46, 0xb9, 0x68, (p.length + 6) >> 8, (p.length + 6) & 255, ...p];
  let s = 0; for (let i = 2; i < a.length; i++) s += a[i]; return [...a, (s >> 8) & 255, s & 255, 0x16]; };
let mcuRx = { baud: 115200, parity: "none" }, resp = null, blk = 0, rx = [];
function send(bytes, baud, parity, delay) {
  setTimeout(() => {
    if (!port.isOpen || !ctrl) return;
    if (port.opts.baudRate !== baud || (port.opts.parity || "none") !== parity) { ctrl.enqueue(new Uint8Array([0, 255, 19])); return; }
    ctrl.enqueue(new Uint8Array(bytes));
  }, delay);
}
function enterBoot() {      // reset into the bootloader: listens for 0x7F at 2400 8E1 for a while
  F.mode = "boot"; F.resets++; mcuRx = { baud: 2400, parity: "even" }; resp = TRACE.map(r => r.slice()); blk = 0; rx = [];
  F.log.push("reset->boot");
  setTimeout(() => { if (F.mode === "boot") { F.mode = "player"; mcuRx = { baud: 115200, parity: "none" }; F.log.push("boot timeout->player"); } }, 400);
}
F.powerCycle = enterBoot;
function playerWrite(d) {
  for (let i = 0; i < d.length; i++) {
    if (d[i] === 0xA5 && d[i + 1] === 0x50) send([...new TextEncoder().encode(`CUBE-PLAYER V2 frames=${F.frames}\r\n`)], 115200, "none", 5);
    if (d[i] === 0xA5 && d[i + 1] === 0x42 && d[i + 2] === 0x49 && d[i + 3] === 0x53 && d[i + 4] === 0x50) { F.log.push("boot cmd"); setTimeout(enterBoot, 500); }
  }
}
function bootWrite(d) {
  const txMs = d.length * 11 * 1000 / mcuRx.baud;
  if (F.mode === "boot") {
    if (d.length === 1 && d[0] === 0x7f) { F.mode = "bsl"; F.log.push("sync"); send(frame(resp.shift()), 2400, "even", txMs + 15); }
    return;
  }
  rx.push(...d);
  while (rx.length >= 5) {
    const n = ((rx[3] << 8) | rx[4]) + 2;
    if (rx.length < n) return;
    const pkt = rx.splice(0, n);
    F.packets.push({ baud: port.opts.baudRate, bytes: pkt });
    const cmd = pkt[5];
    if (cmd === 0x82) { F.mode = "player"; mcuRx = { baud: 115200, parity: "none" };
      F.frames = (F.flash[0x2000] === 0x43 && F.flash[0x2001] === 0x55) ? F.flash[0x2005] | (F.flash[0x2006] << 8) : 0;
      F.log.push("run user code"); continue; }
    let r;
    if (cmd === 0x00 && pkt.length > 100) {
      const addr = (pkt[8] << 8) | pkt[9]; for (let k = 0; k < 128; k++) F.flash[addr + k] = pkt[12 + k];
      r = blk < 4 ? resp.shift() : [0, 0]; blk++;
    } else r = resp.shift();
    if (cmd === 0x8f && pkt.length < 20 && F.packets.length > 1) send(frame(r), 115200, "even", txMs + F.respDelay);
    else if (cmd === 0x8e) { mcuRx = { baud: 115200, parity: "even" }; send(frame(r), 115200, "even", txMs + F.respDelay); }
    else send(frame(r), mcuRx.baud, mcuRx.parity, txMs + 5);
  }
}
port = {
  isOpen: false, opts: null, readable: null, writable: null,
  getInfo: () => ({ usbVendorId: 0x1a86, usbProductId: 0x7523 }),
  forget: async () => {},
  async open(opts) {
    if (this.isOpen) throw new DOMException("The port is already open.", "InvalidStateError");
    this.isOpen = true; this.opts = opts; F.opens.push(`${opts.baudRate}/${opts.parity || "none"}`);
    this.readable = new ReadableStream({ start(c) { ctrl = c; }, cancel() { ctrl = null; } });
    this.writable = new WritableStream({ write(chunk) {
      const d = Array.from(chunk), o = port.opts, par = o.parity || "none";
      if (o.baudRate !== mcuRx.baud || par !== mcuRx.parity) { if (F.mode !== "player") F.errors.push(`rate ${o.baudRate}/${par} vs ${mcuRx.baud}/${mcuRx.parity}`); return; }
      if (F.mode === "player") playerWrite(d); else bootWrite(d);
    }});
  },
  async close() {
    if (this.readable.locked || this.writable.locked) throw new TypeError("Cannot close a locked stream");
    this.isOpen = false; ctrl = null;
  }
};
let granted = [];
Object.defineProperty(navigator, "serial", { value: {
  requestPort: async () => { granted = [port]; return port; }, getPorts: async () => granted, addEventListener: () => {} } });

/* fake gallery server */
const G = window.__gal = { items: [], data: {}, posts: [] };
const realFetch = window.fetch;
window.fetch = async (url, opt) => {
  url = String(url);
  if (!url.startsWith("https://script.google.com/")) return realFetch(url, opt);
  const res = o => new Response(JSON.stringify(o), { status: 200 });
  if (opt && opt.method === "POST") {
    const q = JSON.parse(opt.body); G.posts.push(q.action);
    if (q.action === "upload") {
      const id = "id" + (G.items.length + 1);
      G.items.unshift({ id, created: new Date().toISOString(), title: q.title, author: q.author, frames: q.frames.length,
        ms: q.frames.reduce((a, f) => a + f.d, 0), likes: 0, plays: 0, thumb: q.thumb });
      G.data[id] = q.frames; G.lastThumbLen = q.thumb.length; return res({ ok: true, id });
    }
    const it = G.items.find(x => x.id === q.id);
    if (q.action === "like") return res({ ok: true, likes: ++it.likes });
    if (q.action === "play") return res({ ok: true, plays: ++it.plays });
  }
  const p = new URL(url).searchParams;
  if (p.get("action") === "list") return res({ ok: true, items: G.items });
  if (p.get("action") === "get") return res({ ok: true, item: G.items.find(x => x.id === p.get("id")), frames: G.data[p.get("id")] });
  return res({ ok: false, error: "?" });
};
localStorage.setItem("ledcube.galleryUrl", "https://script.google.com/macros/s/TEST/exec");
})();
""".replace("__TRACE__", TRACE)

errors = []
out = {}
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1500, "height": 950})
    pg.add_init_script(FAKE)
    pg.on("console", lambda m: m.type == "error" and errors.append(m.text))
    pg.on("pageerror", lambda e: errors.append(str(e)))
    pg.goto(URL)
    pg.wait_for_timeout(400)
    tab = lambda t: pg.click(f'.tabs button[data-tab="{t}"]')

    # --- connect, then flash the current project with auto boot ---
    tab("cube")
    pg.click("#btnAddPort"); pg.wait_for_timeout(100)
    pg.click("#btnConnect2"); pg.wait_for_timeout(300)
    out["conn"] = pg.inner_text("#connText")
    pg.evaluate("insertFrames(FX[0].gen ? FX[0].gen(FX[0].defaults||{}) : [], 'x')") if False else None
    # give the project some content: fill frame 0, add a shifted copy
    pg.click('#tab-draw button[data-op="fill"]', force=True) if False else pg.evaluate("editFrame(v => { for (let i = 0; i < 512; i += 3) v[i] = 1; })")
    pg.evaluate("$('btnDup').click(); $('btnDup').click();")
    out["frames"] = pg.evaluate("frames.length")
    hexText = pg.evaluate("buildHex(true)")
    open(os.path.join(HERE, "v3_proj.hex"), "w").write(hexText)
    pg.click("#btnFlash")
    pg.wait_for_function("document.getElementById('flashMsg').className === 'ok' || document.getElementById('flashMsg').className === 'err'", timeout=30000)
    pg.wait_for_timeout(900)
    out["flash1_msg"] = pg.inner_text("#flashMsg")
    out["flash1_conn"] = pg.inner_text("#connText")
    out["flash1_log"] = pg.evaluate("__fake.log")
    out["flash1_errors"] = pg.evaluate("__fake.errors")
    out["opens"] = pg.evaluate("__fake.opens")
    pkts = pg.evaluate("__fake.packets")
    json.dump(pkts, open(os.path.join(HERE, "v3_browser_packets.json"), "w"))
    pg.screenshot(path=os.path.join(HERE, "shot_v3_cube.png"))

    # --- old firmware path: no auto boot, user power-cycles after the prompt ---
    pg.evaluate("__fake.packets = []; __fake.log = []; serial.player = 'V1'")
    pg.click("#btnFlashFw")
    pg.wait_for_timeout(600)
    out["fw_prompt"] = pg.inner_text("#flashMsg")
    pg.evaluate("__fake.powerCycle()")
    pg.wait_for_function("['ok','err'].includes(document.getElementById('flashMsg').className)", timeout=30000)
    pg.wait_for_timeout(900)
    out["flash2_msg"] = pg.inner_text("#flashMsg")
    out["flash2_conn"] = pg.inner_text("#connText")

    # --- cancel while waiting ---
    pg.evaluate("serial.player = 'V1'")
    pg.click("#btnFlash"); pg.wait_for_timeout(500); pg.click("#btnFlashCancel")
    pg.wait_for_function("document.getElementById('flashMsg').className === 'err'", timeout=5000)
    pg.wait_for_timeout(600)
    out["cancel_msg"] = pg.inner_text("#flashMsg"); out["cancel_conn"] = pg.inner_text("#connText")

    # --- gallery: share, list, like, preview, remix, flash from gallery ---
    tab("gallery"); pg.wait_for_timeout(200)
    out["gal_empty"] = pg.inner_text("#galStatus")
    pg.fill("#galTitle", "Dots <b>test</b>"); pg.fill("#galAuthor", "Evan")
    pg.click("#btnShare"); pg.wait_for_timeout(400)
    out["share"] = pg.inner_text("#shareInfo")
    out["thumb_len"] = pg.evaluate("__gal.lastThumbLen")
    out["gal_after"] = pg.inner_text("#galStatus")
    out["card_title_html"] = pg.inner_html(".gcard .gt")
    pg.click('.gcard button[data-a="like"]'); pg.wait_for_timeout(200)
    pg.click('.gcard button[data-a="like"]'); pg.wait_for_timeout(200)
    out["likes"] = pg.evaluate("__gal.items[0].likes")
    pg.click('.gcard button[data-a="preview"]'); pg.wait_for_timeout(300)
    out["preview_playing"] = pg.evaluate("playing && preview && preview.length")
    out["plays"] = pg.evaluate("__gal.items[0].plays")
    pg.screenshot(path=os.path.join(HERE, "shot_v3_gallery.png"))
    pg.keyboard.press("Space")
    pg.evaluate("editFrame(v => v.fill(0))")
    pg.click('.gcard button[data-a="remix"]'); pg.wait_for_timeout(200)
    out["remix"] = pg.evaluate("[frames.length, frames[0].v.reduce((a,b)=>a+b,0), $('projName').value]")
    pg.keyboard.press("Control+z"); pg.wait_for_timeout(100)
    out["undo"] = pg.evaluate("frames[0].v.reduce((a,b)=>a+b,0)")
    pg.evaluate("__fake.packets = []; __fake.log = []")
    pg.click('.gcard button[data-a="flash"]')
    pg.wait_for_function("['ok','err'].includes(document.getElementById('flashMsg').className)", timeout=30000)
    pg.wait_for_timeout(900)
    out["gal_flash"] = pg.inner_text("#flashMsg"); out["gal_flash_conn"] = pg.inner_text("#connText")
    tab("help"); pg.wait_for_timeout(100)
    pg.screenshot(path=os.path.join(HERE, "shot_v3_help.png"))
    b.close()

out["console_errors"] = errors
print(json.dumps(out, indent=1))
