// Node test: run the JS flasher against a timing-aware fake STC12 bootloader,
// replaying the real STC12C5A60S2 trace from stcgal's test suite, then compare
// every host packet with what real stcgal sends (ref_*.json).
const STC = require("./stcflash.js");
const fs = require("fs");
const trace = JSON.parse(fs.readFileSync(require("path").join(__dirname, "trace.json"), "utf8"));   // stcgal test trace, STC12C5A60S2
const [hexPath, refPath, respDelay = "110", reopenMs = "30", dropSwitch = "0"] = process.argv.slice(2);

function frame(p) {
  const a = [0x46, 0xb9, 0x68, (p.length + 6) >> 8, (p.length + 6) & 255, ...p];
  let s = 0; for (let i = 2; i < a.length; i++) s += a[i];
  return [...a, (s >> 8) & 255, s & 255, 0x16];
}
const sleep = ms => new Promise(r => setTimeout(r, ms));

class FakeLink {
  constructor() {
    this.buf = []; this.open = false; this.baud = 0; this.parity = null;
    this.mcuBaud = 2400; this.synced = false; this.rx = []; this.resp = trace.slice(); this.blk = 0;
    this.log = []; this.errors = []; this.reopens = [];
  }
  async reopen(baud, parity) {
    this.open = false; this.buf = [];
    await sleep(+reopenMs);
    this.baud = baud; this.parity = parity; this.open = true; this.reopens.push(baud);
  }
  available() { return this.buf.length; }
  clear() { this.buf = []; }
  sleep(ms) { return sleep(ms); }
  async read(n, timeout) {
    const t0 = Date.now();
    while (this.buf.length < n) { if (Date.now() - t0 > timeout) throw new Error("timeout"); await sleep(2); }
    return Uint8Array.from(this.buf.splice(0, n));
  }
  mcuSend(bytes, baud, delay) {
    setTimeout(() => {
      if (!this.open) return;                                   // lost while the port is closed
      if (this.baud !== baud) { this.buf.push(0x00, 0xff, 0x13); return; }   // wrong rate: garbage
      this.buf.push(...bytes);
    }, delay);
  }
  async write(u8) {
    if (!this.open) throw new Error("write while closed");
    const data = Array.from(u8);
    if (this.parity !== "even") this.errors.push("parity " + this.parity);
    if (this.baud !== this.mcuBaud) { this.errors.push(`host ${this.baud} vs mcu ${this.mcuBaud} on ${data.slice(0, 6)}`); return; }
    const txMs = data.length * 11 * 1000 / this.baud;
    if (!this.synced) {
      if (data.length === 1 && data[0] === 0x7f) { this.synced = true; this.mcuSend(frame(this.resp.shift()), 2400, txMs + 15); }
      return;
    }
    this.rx.push(...data);
    while (this.rx.length >= 5) {
      const n = ((this.rx[3] << 8) | this.rx[4]) + 2;
      if (this.rx.length < n) return;
      const pkt = this.rx.splice(0, n);
      this.log.push({ baud: this.baud, bytes: pkt });
      const cmd = pkt[5];
      if (cmd === 0x82) continue;
      let r;
      if (cmd === 0x00 && pkt.length > 100) { r = this.blk < 4 ? this.resp.shift() : [0, 0]; this.blk++; }
      else r = this.resp.shift();
      if (cmd === 0x8f && pkt.length < 20 && this.log.length > 1) {   // baud test
        this.mcuSend(frame(r), 115200, txMs + +respDelay);           // answers at 115200, stays at 2400
      } else if (cmd === 0x8e) {
        this.mcuBaud = 115200;
        if (dropSwitch !== "1") this.mcuSend(frame(r), 115200, txMs + +respDelay);
      } else this.mcuSend(frame(r), this.mcuBaud, txMs + 5);
    }
  }
}

(async () => {
  const link = new FakeLink();
  const img = STC.hexToImage(fs.readFileSync(hexPath, "utf8"));
  const msgs = [];
  const s = new STC.Session(link, m => msgs.push(m), () => {});
  const t0 = Date.now();
  let err = null;
  try { await s.flash(img, (k, d) => msgs.push(k + (d ? ": " + d : ""))); } catch (e) { err = e; }
  const ref = JSON.parse(fs.readFileSync(refPath, "utf8"));
  // the retry path may resend the test packet; compare against the de-duplicated list
  const mine = link.log.filter((e, i, a) => !(i > 0 && JSON.stringify(e.bytes) === JSON.stringify(a[i - 1].bytes)));
  let same = mine.length === ref.length;
  for (let i = 0; same && i < ref.length; i++) {
    if (JSON.stringify(mine[i].bytes) !== JSON.stringify(ref[i].bytes)) { same = false; console.log("DIFF at", i, mine[i].bytes.slice(0, 12), ref[i].bytes.slice(0, 12)); }
    if (mine[i].baud !== ref[i].baud) { same = false; console.log("BAUD DIFF at", i, mine[i].baud, ref[i].baud); }
  }
  console.log(JSON.stringify({ error: err && err.message, image: img.length, packets: link.log.length, ref: ref.length,
    identical_to_stcgal: same, link_errors: link.errors.slice(0, 3), ms: Date.now() - t0, msgs }));
})();
