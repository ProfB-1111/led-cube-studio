# 05 · Cube Studio, gallery and hosting

## Pages

| Page | URL | For |
|---|---|---|
| Start page | `/led-cube-studio/start/` | The QR code target. Explains the steps; on a phone, buttons send the link to a computer (KakaoTalk via the share sheet, email, more, copy). |
| Cube Studio | `/led-cube-studio/` (`index.html`) | Everyone: design, live view, flash, gallery. |
| Admin | `/led-cube-studio/admin.html` | Calibration, gallery delete, firmware tools. Linked discreetly at the bottom of the Gallery tab. |

Live site: <https://profb-1111.github.io/led-cube-studio/>.

<img src="img/LED_Cube_Studio_QR.png" alt="QR code: LED Cube Studio start page" width="200">

Scan to open the start page (`https://profb-1111.github.io/led-cube-studio/start/`);
the same code is on the printed sign.

Web Serial (connecting to the cube) needs **Chrome or Edge on a computer**; phones, Safari
and Firefox can design and use the gallery but not connect. The Studio has a phone layout.

## Studio features

- **Draw:** layer / front slice / side slice editors, copy slice forward/back, shift,
  rotate, mirror, fill/clear; click LEDs in the 3D view; undo/redo.
- **Timeline:** add, duplicate, multi-select (Ctrl/Shift), copy/cut/paste, move, drag,
  per-frame duration, **Clear timeline** (undoable).
- **Animations → Effects:** Rain, Sine wave, Ripple, Spinning plane (tick boxes for X/Y/Z axes,
  tumbles when several are ticked), Bouncing ball, Plane sweep, Box grow, Pulse sphere, Helix,
  Fireworks, Snake, Snakes, Firefly swarm, Matrix rain, Crystal growth, Sparkle.
  **Seamless loop** tick box (on by default) on Snake, Snakes, Rain, Matrix rain, Fireworks,
  Firefly swarm, Bouncing ball and Crystal growth: the last frame flows into the first.
- **Animations → Text** (scrolling text) and **Music** (reacts to the computer's microphone or
  an audio file; not the board's audio jacks).
- **Cube tab:** connect (Web Serial), **Live** mirroring, **Flash to cube** with progress bar.
  Manual .hex + stcgal fallback on the admin page.
- **Projects:** Save / Open (.json); autosave in the browser.
- **Capacity:** 806 frames (sheet 03).

## Admin page

1. Log in with the admin password (top of the Cube tab). The gallery server checks it on
   every admin action; it is kept only until the tab closes.
2. **Calibrate wiring:** 1 · Layers (click the height of each lit layer), 2 · Columns (click
   each lit column's position, seen from the front), **Test map** (three plane sweeps).
3. **Save map for everyone:** stores the map on the gallery server; every Studio loads it at
   start-up, so nobody else calibrates. Export / Import map keeps a file copy.
4. **Gallery:** a **Delete** button on every animation.
5. **Flash player only** (puts Player V2 on a board; also zeroes any stored animation)
   and **Manual: .hex file + stcgal**.

## Gallery backend (Google Sheet + Apps Script)

File: [`backend/LED_Cube_Gallery_Backend_V2.gs`](../backend/LED_Cube_Gallery_Backend_V2.gs).

**Setup**

1. Make a Google Sheet (*LED Cube Gallery*). Extensions → Apps Script → paste the file → Save.
2. Run `setup` once and allow the permissions. It creates the tabs **Gallery**, **Data**, **Filter**.
3. Project Settings → Script properties → add `ADMIN_PASSWORD` = your password
   (kept out of the code because the repository is public).
4. Deploy → New deployment → Web app: *Execute as* **Me**, *Who has access* **Anyone**.
   Copy the URL (ends in `/exec`).
5. Put the URL in `GALLERY_URL` near the top of the script in `index.html` and `admin.html`.
6. After editing the script: Deploy → Manage deployments → Edit → Version: **New version**
   (same URL).

**API**

| Request | Answer |
|---|---|
| `GET ?action=list` | all visible entries (title, name, frames, length, likes, plays, thumbnail) |
| `GET ?action=get&id=…` | one entry with its frames |
| `GET ?action=map` | the saved wiring map |
| `POST {action:"upload", title, author, frames, thumb}` | new entry |
| `POST {action:"like"/"play", id}` | counters |
| `POST {action:"admin"/"delete"/"setmap", pw, …}` | admin actions (10 wrong passwords lock them for 10 min) |

POST bodies are sent as `text/plain` so browsers skip the CORS preflight.

**Moderation and limits**

- Sheet → **Gallery** tab: tick **hidden** to remove an entry, or delete the row
  (the matching row in **Data** can be deleted too). Or use Delete on the admin page.
- **Filter** tab, column A: extra blocked words; prefix `=` for whole-word-only. Built-in list
  covers common English and Korean profanity, ignoring case, spacing and look-alike characters.
- Limits: 806 frames, 30 uploads per 10 min overall and 5 per name, identical uploads rejected.
- Animations themselves are not filtered (e.g. scrolled text): use *hidden* / Delete.

## QR sign

The printed sign carries the code shown at the top of this sheet.

- `cad/qr-sign/LED_Cube_Studio_QR_V2.scad`: 100 × 112 mm sign, QR version 4 (33 × 33), error
  correction M, encoding `https://profb-1111.github.io/led-cube-studio/start/`.
- 3 mm light base + 1 mm raised dark squares and label. One extruder: colour change at **3.0 mm**.
  Multi-material: `…_Base_V2.stl` + `…_Dark_V2.stl`.
- Any two colours with a large brightness difference work (dark squares on a light base).
  Avoid silk/metallic and translucent filament.
- Idea for later: backlit desk-stand lightbox with a USB LED strip (white/natural translucent
  base, ~1.4 mm black squares, 15–20 mm diffusion gap).

## Repository layout

| Path | Content |
|---|---|
| `index.html`, `admin.html`, `start/` | the web pages (GitHub Pages, branch `main`, root) |
| `backend/` | Apps Script gallery backend |
| `firmware/` | Player V2 (and the hardware test) |
| `cad/` | OpenSCAD sources and STLs: build tools, cube base, controller enclosure, QR sign |
| `docs/` | these sheets |

`index.html` and `admin.html` are built from one source; the only differences are the
`ADMIN` flag and the title.
