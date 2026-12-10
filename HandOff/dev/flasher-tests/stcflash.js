/* =====================================================================
 *  STC12 flasher for LED Cube Studio (port of stcgal's "stc12" protocol)
 *  stcgal: https://github.com/grigorig/stcgal (MIT), Stc12BaseProtocol
 *
 *  link interface (Web Serial in the app, a fake MCU in the tests):
 *    reopen(baud, parity)   close + open the port with new settings
 *    write(u8)              send bytes (resolves when handed to the OS)
 *    available()            bytes waiting in the receive buffer
 *    read(n, timeoutMs)     Uint8Array(n), throws "timeout"
 *    clear()                drop received bytes
 *    sleep(ms)
 * ===================================================================== */
const STC = (() => {
  const HANDSHAKE_BAUD = 2400, TRANSFER_BAUD = 115200;
  const BLOCK = 128, ERASE_COUNTDOWN = 0x0d;
  const MODEL = { name: "STC12C5A60S2", magic: 0xd17e, code: 61440 };

  class FramingError extends Error {}
  class ProtocolError extends Error {}

  /* ---- Intel HEX -> flash image. As stcgal: gaps are 0x00, the tail is padded
   *      with 0xFF to a 512-byte boundary. ---- */
  function hexToImage(text) {
    const mem = new Map(); let base = 0, top = 0;
    for (const raw of text.split(/\r?\n/)) {
      const l = raw.trim(); if (!l) continue;
      if (l[0] !== ":") throw new Error("not an Intel HEX file");
      const b = l.slice(1).match(/../g).map(h => parseInt(h, 16));
      if ((b.reduce((a, c) => a + c, 0) & 0xff) !== 0) throw new Error("HEX checksum error");
      const n = b[0], addr = (b[1] << 8) | b[2], type = b[3];
      if (type === 0) for (let i = 0; i < n; i++) { mem.set(base + addr + i, b[4 + i]); top = Math.max(top, base + addr + i + 1); }
      else if (type === 1) break;
      else if (type === 2) base = ((b[4] << 8) | b[5]) << 4;
      else if (type === 4) base = ((b[4] << 8) | b[5]) << 16;
    }
    if (top > MODEL.code) throw new Error(`image is ${top} bytes, more than the ${MODEL.code}-byte code flash`);
    const len = Math.ceil(top / 512) * 512;
    const img = new Uint8Array(len).fill(0xff);
    img.fill(0x00, 0, top);
    for (const [a, v] of mem) img[a] = v;
    return img;
  }

  /* ---- packets ---- */
  const be16 = v => [(v >> 8) & 0xff, v & 0xff];
  function buildPacket(payload) {
    const p = [0x46, 0xb9, 0x6a, ...be16(payload.length + 6), ...payload];
    let s = 0; for (let i = 2; i < p.length; i++) s += p[i];
    return Uint8Array.from([...p, ...be16(s & 0xffff), 0x16]);
  }

  class Session {
    constructor(link, log = () => {}, progress = () => {}) {
      this.link = link; this.log = log; this.progress = progress;
      this.cancelled = false;
    }
    cancel() { this.cancelled = true; }
    check() { if (this.cancelled) throw new Error("cancelled"); }

    async writePacket(payload) { await this.link.write(buildPacket(payload)); }

    async readPacket(timeout = 15000) {
      const L = this.link;
      let first = (await L.read(1, timeout))[0], head;
      if (first === 0x68) head = [0x46, 0xb9, 0x68];   // some BSLs skip the frame start
      else {
        if (first !== 0x46) throw new FramingError("frame start");
        const b = (await L.read(2, 1000));
        if (b[0] !== 0xb9) throw new FramingError("frame start");
        if (b[1] !== 0x68) throw new FramingError("direction");
        head = [0x46, 0xb9, 0x68];
      }
      const lb = await L.read(2, 1000);
      const len = (lb[0] << 8) | lb[1];
      if (len < 6 || len > 1024) throw new FramingError("length");
      const rest = await L.read(len - 3, 2000);
      const pkt = [...head, ...lb, ...rest];
      if (pkt[pkt.length - 1] !== 0x16) throw new FramingError("frame end");
      let s = 0; for (let i = 2; i < pkt.length - 3; i++) s += pkt[i];
      const cs = (pkt[pkt.length - 3] << 8) | pkt[pkt.length - 2];
      if ((s & 0xffff) !== cs) throw new FramingError("checksum");
      return pkt.slice(5, pkt.length - 3);              // payload
    }

    /* send 0x7F every 30 ms until the bootloader answers with its status packet */
    async sync(timeoutMs = 60000) {
      const L = this.link, t0 = Date.now();
      await L.reopen(HANDSHAKE_BAUD, "even");
      L.clear();
      for (;;) {
        this.check();
        if (Date.now() - t0 > timeoutMs) throw new Error("no answer from the bootloader");
        await L.write(Uint8Array.of(0x7f));
        await L.sleep(30);
        if (!L.available()) continue;
        try {
          let st = await this.readPacket(500);
          if (st[0] === 0x80) {                         // needs a re-ack
            await L.write(Uint8Array.of(0x46, 0xb9, 0x6a, 0x00, 0x07, 0x80, 0x00, 0xf1, 0x16));
            do { await L.write(Uint8Array.of(0x7f)); await L.sleep(30); } while (!L.available());
            st = await this.readPacket(500);
          }
          if (st.length < 29) throw new ProtocolError("status packet too short");
          return st;
        } catch (e) {
          if (e instanceof FramingError || e.message === "timeout") { L.clear(); continue; }
          throw e;
        }
      }
    }

    parseStatus(st) {
      let fc = 0;
      for (let i = 0; i < 8; i++) fc += (st[1 + 2 * i] << 8) | st[2 + 2 * i];
      fc /= 8;
      this.clockHz = (HANDSHAKE_BAUD * fc * 12) / 7;
      this.magic = (st[20] << 8) | st[21];
      this.bsl = `${st[17] >> 4}.${st[17] & 15}${String.fromCharCode(st[18])}`;
      this.msr = [st[23], st[24], st[25], st[27]];
      if (this.magic !== MODEL.magic)
        throw new ProtocolError(`chip ID ${this.magic.toString(16).toUpperCase()} is not an ${MODEL.name}`);
    }

    iapWait(hz) {
      if (hz < 1e6) return 0x87; if (hz < 2e6) return 0x86; if (hz < 3e6) return 0x85;
      if (hz < 6e6) return 0x84; if (hz < 12e6) return 0x83; if (hz < 20e6) return 0x82;
      if (hz < 24e6) return 0x81; return 0x80;
    }

    async handshake() {
      const L = this.link;
      const brt = 256 - Math.round(this.clockHz / (TRANSFER_BAUD * 16));
      if (brt <= 1 || brt > 255) throw new ProtocolError("115200 baud cannot be set at this clock");
      const brtCsum = (2 * (256 - brt)) & 0xff, iap = this.iapWait(this.clockHz), delay = 0x80;

      await this.writePacket([0x50, 0x00, 0x00, 0x36, 0x01, ...be16(this.magic)]);
      let r = await this.readPacket();
      if (r[0] !== 0x8f) throw new ProtocolError("handshake: bad answer");

      // Web Serial can only change the baud rate by closing and reopening the port,
      // and bytes arriving while it is closed are lost. So: send at 2400, wait until
      // the packet has left the adapter, reopen at 115200 at once (stcgal waits 100 ms
      // before switching, so the chip answers later than that).
      // test the new rate: send at 2400, answer comes at 115200 (retried: the chip
      // falls back to 2400 after a test)
      let pkt = [0x8f, 0xc0, brt, 0x3f, brtCsum, delay, iap], ok = false;
      for (const margin of [25, 60, 10]) {
        await this.writePacket(pkt);
        await this.drain(pkt.length + 8, margin);
        await L.reopen(TRANSFER_BAUD, "even");
        try { r = await this.readPacket(1500); ok = r[0] === 0x8f; } catch (e) { if (e.message !== "timeout" && !(e instanceof FramingError)) throw e; }
        await L.reopen(HANDSHAKE_BAUD, "even");
        if (ok) break;
        this.log("baud test answer missed, retrying");
        await L.sleep(300); L.clear();
      }
      if (!ok) throw new ProtocolError("could not switch to 115200 baud");

      // switch for good. If this answer is lost the chip is still at 115200, and the
      // erase answer below confirms it.
      pkt = [0x8e, 0xc0, brt, 0x3f, brtCsum, delay];
      await this.writePacket(pkt);
      await this.drain(pkt.length + 8, 25);
      await L.reopen(TRANSFER_BAUD, "even");
      try {
        r = await this.readPacket(1500);
        if (r[0] !== 0x84) throw new ProtocolError("baud switch: bad answer");
      } catch (e) {
        if (e.message !== "timeout" && !(e instanceof FramingError)) throw e;
        this.log("baud switch answer missed, continuing");
        L.clear();
      }
    }

    /* wait until n bytes at 2400 baud have left the adapter, plus a margin */
    async drain(n, margin) { await this.link.sleep(Math.ceil(n * 11 * 1000 / HANDSHAKE_BAUD) + margin); }

    async erase(len) {
      const blks = Math.floor((len + 511) / 512) * 2, size = Math.floor((MODEL.code + 511) / 512) * 2;
      const p = [0x84, 0xff, 0x00, blks & 0xff, 0x00, 0x00, size & 0xff, ...new Array(12).fill(0)];
      for (let i = 0x80; i > ERASE_COUNTDOWN; i--) p.push(i);
      await this.writePacket(p);
      const r = await this.readPacket(20000);
      if (r[0] !== 0x00) throw new ProtocolError("erase: bad answer");
    }

    async program(img) {
      for (let i = 0; i < img.length; i += BLOCK) {
        this.check();
        const p = [0, 0, 0, ...be16(i), ...be16(BLOCK)];
        for (let k = 0; k < BLOCK; k++) p.push(i + k < img.length ? img[i + k] : 0);
        await this.writePacket(p);
        const r = await this.readPacket();
        if (r[0] !== 0x00) throw new ProtocolError(`write at 0x${i.toString(16)}: bad answer`);
        this.progress((i + BLOCK) / img.length);
      }
      await this.writePacket([0x69, 0x00, 0x00, 0x36, 0x01, ...be16(this.magic)]);
      const r = await this.readPacket();
      if (r[0] !== 0x8d) throw new ProtocolError("finish: bad answer");
    }

    async options() {      // writes the chip's own option bytes back unchanged (as stcgal does)
      const m = this.msr, hz = Math.trunc(this.clockHz);
      await this.writePacket([0x8d, m[0], m[1], m[2], m[3], 0xff, 0xff, 0xff, 0xff, m[3],
        0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, (hz >>> 24) & 0xff, (hz >>> 16) & 0xff, (hz >>> 8) & 0xff, hz & 0xff]);
      const r = await this.readPacket();
      if (r[0] !== 0x50) throw new ProtocolError("options: bad answer");
    }

    async resetMcu() { await this.writePacket([0x82]); await this.link.sleep(50); }

    /* the whole flow; call after the MCU has been sent to its bootloader or while waiting for a power cycle */
    async flash(img, steps = () => {}) {
      steps("waiting");
      const st = await this.sync();
      this.parseStatus(st);
      steps("found", `${MODEL.name}, ${(this.clockHz / 1e6).toFixed(3)} MHz, BSL ${this.bsl}`);
      await this.handshake();
      steps("erasing");
      await this.erase(img.length);
      steps("writing");
      await this.program(img);
      await this.options();
      await this.resetMcu();
      steps("done");
    }
  }

  return { Session, hexToImage, buildPacket, HANDSHAKE_BAUD, TRANSFER_BAUD, MODEL };
})();
if (typeof module !== "undefined") module.exports = STC;
