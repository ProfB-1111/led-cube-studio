# LED Cube project: hand-off briefing

**For the person:** give this file to your AI assistant first (paste it or attach it), then give it
the repository (clone or download `github.com/ProfB-1111/led-cube-studio`, or attach the files it
asks for). Ask it to read this whole briefing before doing anything. Everything below is written
for the AI.

**For the AI:** you are taking over an ongoing hardware + software project from a previous
assistant. This briefing is the distilled record of that work: the system as built, the decisions
made and why, the owner's working preferences, the open items, and the traps already found.
Trust it over guesses, but check the files: they are the source of truth. When something here
and a file disagree, the file wins; say so.

---

## 1. The project in one paragraph

An 8×8×8 blue LED cube built from a kit (STC12C5A60S2 controller board), modified to drive a
common-cathode cube, running custom firmware (**Player V2**). A single-file browser app,
**Cube Studio**, designs animations, streams them live over Web Serial, and flashes them to the
cube in one click. It is hosted on GitHub Pages with a shared **gallery** (Google Sheet + Apps
Script backend), a student **start page** (target of a printed QR sign) and a password-protected
**admin page**. Everything physical (build jigs, cube base, controller enclosure, QR sign) is
OpenSCAD. The owner teaches electrical engineering at the University of Utah Asia Campus (Korea)
and plans to hand the cube to students, possibly use it as a display for an **FPGA class**, and
later move it to an **ESP32** controller on a **custom PCB**.

## 2. How the owner likes to work (follow these)

- **Every delivered file has a version in its name:** `Name_V1.ext`, `Name_V2.ext`… whole numbers
  only, underscores, never overwrite a delivered version: make the next one. (Exceptions agreed:
  `index.html`, `admin.html`, `README.md`, which GitHub needs under fixed names.)
- **Code fixes cite line numbers** of the change.
- **Concise, technically precise writing**, no filler; short paragraphs, structured lists.
- **Show a render / preview before final print files** (3D parts) and verify geometry numerically
  (clash checks, overhang checks, decoding checks) rather than by eye.
- **OpenSCAD must be human-readable:** named parameters, comments, a version history at the top.
- **Printer:** Prusa Core One L+, PLA, 0.4 mm nozzle, PrusaSlicer.
- **When asked to "walk me through" something, give ONE step per message** and wait for the result.
- **Never push to GitHub without the owner's explicit OK** after reviewing the files.
- Ask before expensive or irreversible work when the request is ambiguous; otherwise just do it.
- Orientation convention for the controller board/enclosure: edge **A = front, C = back,
  B = left, D = right**.

## 3. Where things live

| Thing | Location |
|---|---|
| Live app | <https://profb-1111.github.io/led-cube-studio/> (students) · `/admin.html` · `/start/` |
| Repository | `github.com/ProfB-1111/led-cube-studio` (public), GitHub Pages from `main`, root |
| Gallery backend | Google Sheet "LED Cube Gallery" + Apps Script web app (owner's Google account); URL is in `GALLERY_URL` in the pages |
| Admin password | Apps Script **Script property** `ADMIN_PASSWORD` (not in any file; ask the owner) |
| This briefing and tools | `HandOff/` in the repository: this file and `HandOff/dev/` (build and test tools) |

**Repository state at hand-off:** everything is pushed to `main`: the pages, `docs/` (six
information sheets), `cad/` (with its own README), `firmware/`, `backend/` and `HandOff/`.
Paths below are relative to the repository root.

## 4. Hardware (facts you will need)

- **Cube:** 512 blue LEDs (2 × 5 × 7 mm rectangular, V<sub>f</sub> ≈ 3.0–3.2 V), 20 mm pitch.
  **Common-cathode layers** (8), **64 anode columns**.
- **Controller (kit, 151 × 150 mm):** STC12C5A60S2 at 22.1184 MHz in a DIP-40 socket.
  8 × 74HC595 in 4 chains of 2 source the anode columns (**no column resistors**; /OE tied low).
  Layers switched by U1–U4.
- **Modification done:** the kit was designed for common-anode (P-channel APM4953 high-side).
  U1–U4 were replaced by **AOSD32334C** dual N-channel (pinout S2 G2 S1 G1 D1 D1 D2 D2), source
  pins 1 and 3 lifted and wired to ground; layer diodes **D1–D8 reversed** (band toward U1–U4).
  Cube verified working.
- **Pins:** 595 data A/B/C/D = P1.4 / P1.6 / P1.7 / P0.7, shift clock P3.7, latch P3.6;
  layers P2.0–P2.7 (push-pull); UART P3.0 RXD / P3.1 TXD.
- **Programming / live link:** a CH340 USB-TTL adapter docks magnetically on the enclosure; its
  TX/RX/GND pins are exposed. With its USB unplugged it measured VCC ≈ 0.5 V (off) and TX line
  ≈ 2.4 V (likely the STC's weak pull-up). External UART control through those pins is
  **expected to work but untested**; test plan and fallback (1 kΩ in the CH340 TXD trace) are in
  `docs/04_External_Control_FPGA_ESP32_V1.md`.
- **Wiring / calibration:** `docs/02_Wiring_Map_V1.md`. Ribbons: 34-pin = layers L1–L8
  (pins 1–8) + columns C1–C24 (pins 9–32); 40-pin = C25–C64. The layout picture is **viewed from
  below**, front at the top edge. Saved calibration: `layerMap` = identity (P2.0 = bottom);
  `colMap[x + 8y] = 8·b[x] + y` with **b = [5, 6, 7, 4, 1, 3, 0, 2]**.

## 5. Firmware (Player V2) and protocol

Details: `docs/03_Firmware_and_Protocol_V1.md`; source `firmware/LED_Cube_Player_V2.c`
(SDCC: `sdcc -mmcs51 --code-size 0x2000 …`, then `packihx`).

- 1 ms Timer0 multiplex, one layer at a time (125 Hz refresh). UART 115200 8N1 (Timer1, 1T).
- Stored animation at **0x2000**: `"CUBE"`, version 1, uint16 count (LE), flags, 8 spare;
  frames of 66 bytes (uint16 ms + 64 raw bytes) from 0x2010. **Max 806 frames.**
- Raw frame: `byte = layer·8 + chip`, `bit = 595 output`; Cube Studio converts x/y/z with the map.
- Commands: `A5 46 <64> <sum>` live frame (sum = 0x46 + bytes, & 0xFF); `A5 50` ping
  (reply `CUBE-PLAYER V2 frames=N`); `A5 52` resume; `A5 42 49 53 50` = blank, wait 500 ms,
  reset into the bootloader (`IAP_CONTR = 0x60`). Live mode times out after 2 s.

## 6. Cube Studio (the web app)

- **One self-contained HTML file.** Source: `HandOff/dev/studio-build/studio_src.html` with two
  placeholders: `__FIRMWARE_HEX__` (Player V2 hex) and `__ADMIN__` (true/false).
  `python HandOff/dev/studio-build/build.py` writes `out/index.html` and `out/admin.html`; copy both to the
  repo root. **Never edit index.html / admin.html directly**: edit the source and rebuild.
- **Admin vs student page:** elements with class `adminOnly` show only when `ADMIN` is true
  (calibration, firmware tools, gallery-server override, admin login, Delete buttons); `userOnly`
  the reverse. On phones / browsers without Web Serial, connect controls hide and a note explains.
- **Flashing:** `STC` module inside the page, a JavaScript port of **stcgal's STC12 protocol**:
  2400 baud even parity handshake, switch to 115200. Web Serial can change baud only by closing
  and reopening the port, so the code reopens immediately after each 2400-baud packet has left
  (with retries). Byte-for-byte identical to stcgal (tested against stcgal's own STC12C5A60S2
  trace: `HandOff/dev/flasher-tests/`). Images: HEX gaps filled with 0x00, padded with 0xFF to 512 bytes
  (same as stcgal). "Flash player only" also zeroes the animation header at 0x2000.
- **Effects framework:** `EFFECTS` array of `{id, name, desc, params, gen(p) → [{v: Uint8Array(512), d: ms}]}`.
  Param tuples `[key, label, min, max, step, default]`; a tick box is `[key, label, "check", default]`.
  Helpers: `blank()`, `idx(x,y,z)`, `setV(v,x,y,z)`, `inside()`, `ri(n)`, `rnd(a,b)`, `clamp()`.
  **Seamless loop** (`LOOP_GEN`, tick box on by default) for Snake, Snakes, Rain, Matrix rain,
  Fireworks, Firefly swarm, Bouncing ball, Crystal growth: snakes follow closed routes found by
  randomized DFS with a cyclic time-window clash check; particle effects use a periodic spawn
  schedule run several cycles (`periodicSim`); swarm uses whole-number-frequency sine paths.
- **Gallery client:** `galApi()` (GET for reads, POST as text/plain to avoid CORS preflight);
  likes stored per browser; the wiring map is loaded from the server at start-up on every page.
- **Testing:** `HandOff/dev/studio-build/test_end_to_end.py` (Playwright, Chromium) runs the built admin
  page with a fake Web Serial port that emulates Player V2 and the STC bootloader, plus a fake
  gallery server: connect, flash (auto-boot and power-cycle paths), cancel, share, like, preview,
  remix/undo, flash from gallery. Run `build.py` first. Last result: all passing.

## 7. Gallery backend (`backend/LED_Cube_Gallery_Backend_V2.gs`)

- Tabs: **Gallery** (id, created, title, author, frames, ms, likes, plays, hidden, thumb, hash),
  **Data** (frames JSON in ≤ 45 000-char chunks), **Filter** (extra blocked words, `=word` = whole
  word only).
- Actions: GET list / get / map; POST upload / like / play / admin / delete / setmap. Upload checks:
  word filter (English + Korean, leet-normalized), ≤ 806 frames, base64 frame format, PNG thumb,
  duplicate hash, rate limits (30 per 10 min, 5 per name). 10 wrong admin passwords → 10-min lock.
- After any script edit: **Deploy → Manage deployments → Edit → New version** (keeps the URL).
- Tests: `HandOff/dev/gallery-tests/` (Node, mocked Apps Script services).

## 8. 3D-printed parts

`cad/README.md` describes every file. Key history to respect:

- **Controller enclosure** `LED_Cube_Controller_Enclosure_V17.scad` (current). Print set: Body V15,
  Cover V15, InsertLower V15, InsertMid V15, WireClampCap V15, PowerExtender V16 (prints flat),
  ResetExtender V15 (standing, needs a brim), WirePocketFloor V17 (single 3 mm cable clamp).
- **Bug found and fixed in V15:** print exports used `mirror([0,0,1])` to flip parts, which makes
  a **mirror image** (backwards lettering, features on the wrong side). Always flip with
  `rotate([180,0,0])` (module `flip()`), and check an exported STL by turning it back upright.
- **OpenSCAD has one global namespace:** a later `x = …` silently overrides an earlier one
  (V17 briefly broke the insert ridges via `ridge_w`). Check for name collisions.
- Verification habits used: headless CGAL renders, intersection volumes for clash checks,
  section SVGs plotted with matplotlib, overhang area from STL facet normals.

## 9. Decisions already made (do not re-litigate without reason)

- Gallery: anyone uploads (word filter), new upload doesn't need approval; moderation by the
  owner in the Sheet or on the admin page. Students **cannot** delete.
- Admin functions live only on `admin.html` (linked discreetly at the bottom of the Gallery tab).
- Calibration is stored on the server so student computers never calibrate.
- Music feature stays (browser microphone / file), even though the board's audio jacks are unused.
- No random-seed feature. Per-LED brightness (e.g. 50 / 75 / 100 % snakes or rain) and more frame
  memory are **deferred to the ESP32 version**.
- Seamless loops preferred for all screensaver-style effects (snakes full length on closed routes).
- The QR sign links to the **start page**, not the app (students scan with phones but must flash
  from a computer).

## 10. Open items (where to pick up)

1. **External UART test** with a second USB-TTL adapter (procedure in docs sheet 04); if it fails,
   the 1 kΩ resistor in the CH340 TXD trace.
2. **FPGA class option:** proposed firmware command `A5 4C <64> <sum>` ("logical frame",
   byte = z·8 + y, bit = x) with the wiring map stored in the cube, plus a student protocol sheet.
   Not built.
3. **ESP32 migration / custom PCB:** requirements in `docs/06_Future_Custom_PCB_V1.md`
   (keep the enclosure outline and ribbon pinout; gate pull-downs; column resistors; /OE on PWM;
   external UART header with a selector; 16-level bit-angle modulation; live effects; hotspot
   serving the Studio; the art-piece plan: auto-play newest upload, fallback animation, PIN admin).
4. **Backlit QR lightbox** (idea only, for the ESP32 stage).
5. Reset extender could be redesigned to print flat like the power extender if the brim isn't enough.

## 11. Traps already found

- Web Serial does not work inside chat/preview sandboxes; open the page in Chrome/Edge directly
  (file:// or https).
- Only one program can hold the COM port (Studio, stcgal, serial monitors).
- STC bootloader needs a power cycle unless Player V2 is running (it reboots itself on `A5 BISP`).
- GitHub Pages caches: Ctrl+F5 after a push.
- The CH340 module shares the cube's RX line: never drive it from two devices at once.
- Cube TX is 5 V: divide it down for 3.3 V devices.
- A USB-to-USB link between an FPGA board and the cube's adapter cannot work (both are USB devices).

## 12. Package contents

```
index.html, admin.html, start/   the live pages (built from HandOff/dev/studio-build)
docs/                            information sheets 01–06
cad/                             OpenSCAD + STL, cad/README.md explains every file
firmware/                        Player V2 source + hex, hardware test
backend/                         Apps Script gallery backend
HandOff/START_HERE_V1.md         this briefing
HandOff/dev/studio-build/        studio_src.html, Player V2 hex, build.py, test_end_to_end.py
HandOff/dev/flasher-tests/       stcflash.js (flasher core), test_flash.js, ref_stcgal.py, trace.json
HandOff/dev/gallery-tests/       mock_gas.js, test_backend.js, test_admin.js
HandOff/dev/firmware/            Player V1 source (history)
```

Tools used: Python 3, Node.js, OpenSCAD, SDCC, Playwright (Chromium), stcgal (for reference tests).
