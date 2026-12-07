# LED Cube Studio

Browser app for designing animations for an 8x8x8 LED cube (STC12C5A60S2 controller), streaming them live over Web Serial, flashing them to the cube and sharing them in a gallery.

**App:** https://profb-1111.github.io/led-cube-studio/ (Chrome or Edge on a desktop computer)

## Hosting and gallery setup

Files:

| File | Purpose |
|---|---|
| `index.html` | The app for everyone (LED Cube Studio V3). |
| `admin.html` | Admin page: calibration, gallery delete, firmware tools. |
| `LED_Cube_Gallery_Backend_V2.gs` | Apps Script backend for the gallery and the wiring map (Google Sheet). |
| `LED_Cube_Player_V2.c` / `.hex` | Cube firmware source. The hex is already built into the app. |

## 1. Gallery backend (Google Sheet + Apps Script)

1. Create a Google Sheet, e.g. **LED Cube Gallery**.
2. **Extensions → Apps Script**. Replace the contents of `Code.gs` with `LED_Cube_Gallery_Backend_V2.gs`. Save.
3. Select **setup** in the function menu and click **Run**. Allow the permissions; it only uses this sheet. This creates the tabs **Gallery**, **Data** and **Filter**.
4. **Deploy → New deployment → Web app**:
   - Execute as: **Me**
   - Who has access: **Anyone**
5. Copy the **Web app URL** (it ends in `/exec`).
6. Set the admin password: **Project Settings** (⚙️) → **Script properties** → **Add script property**:
   - Property: `ADMIN_PASSWORD`
   - Value: your password

   It is kept out of the code because the repository is public.

After changing the script later: **Deploy → Manage deployments → Edit → Version: New version**. This keeps the same URL.

## 2. Point the app at the backend

In both pages, near the top of the script (search for `GALLERY_URL`):

```js
const GALLERY_URL = "https://script.google.com/macros/s/XXXXXXXX/exec";
```

## 3. GitHub Pages

1. Make a new public repository, e.g. `led-cube-studio`.
2. Upload `LED_Cube_Studio_V3.html` as `index.html` and `LED_Cube_Studio_Admin_V3.html` as `admin.html`.
3. **Settings → Pages → Build and deployment → Deploy from a branch → main / (root)**.
4. After about a minute the app is live at `https://<user>.github.io/led-cube-studio/`.

Web Serial needs Chrome or Edge on a desktop computer. GitHub Pages serves over https, which Web Serial requires.

To update the app, upload the new version as `index.html` over the old one.

## 4. Admin page

The admin page is `https://<user>.github.io/led-cube-studio/admin.html`. It is not linked from the main page. Log in with `ADMIN_PASSWORD` at the top of the **Cube** tab. Every action is checked by the server.

- **Calibrate wiring**, then **Save map for everyone**. Every Studio loads this map from the server at start-up, so students never calibrate.
- **Gallery**: a **Delete** button appears on each animation.
- **Flash player only**, and **Manual: .hex file + stcgal**, for firmware.

## 5. Moderation in the Sheet

You can also moderate directly in the Google Sheet:

- **Gallery** tab, column **hidden**: tick to remove an entry from the list. Deleting the row also removes it.
- **Filter** tab, column A: extra blocked words, one per row. Prefix a word with `=` to match it only as a whole word (e.g. `=ass` blocks "ass" but not "class").
- Built-in limits:
  - 806 frames per animation;
  - 30 uploads per 10 minutes in total, and 5 per nickname;
  - identical animations are rejected.

## 6. Firmware

Player V2 adds the command `A5 'B' 'I' 'S' 'P'`. It blanks the cube, waits 500 ms, then resets into the STC bootloader (`IAP_CONTR = 0x60`). This is what lets **Flash to cube** work without a power cycle.

The first flash onto a board running older firmware still needs one SW1 power cycle; the app prompts for it.

Build:

```
sdcc -mmcs51 --code-size 0x2000 LED_Cube_Player_V2.c
packihx LED_Cube_Player_V2.ihx > LED_Cube_Player_V2.hex
```
