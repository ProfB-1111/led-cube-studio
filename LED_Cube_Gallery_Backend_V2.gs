/* =====================================================================
 *  LED_Cube_Gallery_Backend_V2.gs
 *  Shared animation gallery for LED Cube Studio (Google Apps Script)
 *
 *  SETUP (once)
 *    1. Make a new Google Sheet, e.g. "LED Cube Gallery".
 *    2. Extensions > Apps Script. Replace Code.gs with this file. Save.
 *    3. Run setup() once (Run button, pick "setup"); allow the permissions.
 *       It creates the tabs Gallery, Data and Filter.
 *    4. Deploy > New deployment > type "Web app":
 *         Execute as: Me        Who has access: Anyone
 *       Copy the Web app URL (ends in /exec) into GALLERY_URL in the Studio.
 *    5. Admin password (for Delete in the Studio): Project Settings (gear) >
 *       Script properties > Add script property: ADMIN_PASSWORD = your password.
 *       It is kept out of this file because the file is public on GitHub.
 *    After editing this file: Deploy > Manage deployments > edit > Version:
 *    "New version", so the same URL serves the new code.
 *
 *  V2: admin page support: login, delete, and the cube's wiring map (saved by
 *      the admin page, loaded by every Studio). Password in the ADMIN_PASSWORD
 *      script property; 10 wrong passwords lock admin actions for 10 minutes.
 *
 *  MODERATION (in the sheet)
 *    Gallery tab, column "hidden": tick it to take an entry off the list.
 *    Deleting a row in Gallery removes the entry (its Data row can stay).
 *    Filter tab, column A: extra blocked words, one per row (any language).
 *
 *  API (JSON)
 *    GET  ?action=list                    -> { ok, items: [entry...] }
 *    GET  ?action=get&id=ID               -> { ok, item, frames: [{d, v}] }
 *    GET  ?action=map                     -> { ok, map: {colMap, layerMap} | null }
 *    POST {action:"upload", title, author, frames, thumb} -> { ok, id }
 *    POST {action:"like", id} / {action:"play", id}       -> { ok, likes|plays }
 *    POST {action:"admin", pw}                             -> { ok } if the password is right
 *    POST {action:"delete", id, pw}                        -> { ok } (removes Gallery + Data rows)
 *    POST {action:"setmap", map, pw}                       -> { ok } (stores the wiring map)
 *    POST bodies are sent as text/plain so browsers skip the CORS preflight.
 * ===================================================================== */

const MAX_FRAMES = 806;           // what fits in the cube's flash (Player firmware)
const MAX_TITLE = 40, MAX_AUTHOR = 24;
const MAX_THUMB = 30000;          // characters of the PNG data URL
const CHUNK = 45000;              // characters per Data cell (Sheets limit is 50,000)
const UPLOADS_PER_10MIN = 30;     // whole gallery
const UPLOADS_PER_AUTHOR_10MIN = 5;

const COLS = ["id", "created", "title", "author", "frames", "ms", "likes", "plays", "hidden", "thumb", "hash"];

/* Blocked words. Matching ignores case, spaces, punctuation and common
 * look-alike characters (0->o, 1->i, 3->e, 4->a, 5->s, 7->t, @->a, $->s).
 * A word is blocked anywhere inside the text ("fucking" hits "fuck").
 * A leading "=" means whole word only, for words hidden inside innocent ones
 * ("=cock" blocks "cock" but not "peacock"). The Filter tab uses the same rules. */
const BLOCKED = [
  "fuck", "shit", "bitch", "pussy", "asshole", "bastard", "whore", "slut", "nigger", "nigga",
  "faggot", "retard", "porn", "penis", "vagina", "hitler",
  "=cunt", "=dick", "=cock", "=rape", "=kys", "=fag", "=tit", "=tits", "=cum", "=sex", "=nazi",
  "씨발", "시발", "씨바", "ㅅㅂ", "병신", "ㅂㅅ", "개새끼", "좆", "존나", "지랄", "엿먹어", "미친놈", "미친년"
];

/* ---------------------------------------------------------------- setup */
function setup() {
  const ss = SpreadsheetApp.getActiveSpreadsheet();
  const g = ss.getSheetByName("Gallery") || ss.insertSheet("Gallery");
  if (g.getLastRow() === 0) {
    g.appendRow(COLS);
    g.setFrozenRows(1);
  }
  const d = ss.getSheetByName("Data") || ss.insertSheet("Data");
  if (d.getLastRow() === 0) { d.appendRow(["id", "part 1", "part 2", "part 3"]); d.setFrozenRows(1); }
  const f = ss.getSheetByName("Filter") || ss.insertSheet("Filter");
  if (f.getLastRow() === 0) { f.appendRow(["extra blocked words (one per row)"]); f.setFrozenRows(1); }
  const s1 = ss.getSheetByName("Sheet1");
  if (s1 && ss.getSheets().length > 3 && s1.getLastRow() === 0) ss.deleteSheet(s1);
}

/* ------------------------------------------------------------- helpers */
function out(obj) {
  return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);
}
function sheet(name) { return SpreadsheetApp.getActiveSpreadsheet().getSheetByName(name); }
function rows() {
  const g = sheet("Gallery"), n = g.getLastRow() - 1;
  if (n < 1) return [];
  return g.getRange(2, 1, n, COLS.length).getValues().map((r, i) => {
    const o = { _row: i + 2 }; COLS.forEach((c, k) => o[c] = r[k]); return o;
  });
}
function findRow(id) {
  const hit = sheet("Gallery").getRange("A:A").createTextFinder(String(id)).matchEntireCell(true).findNext();
  return hit ? hit.getRow() : 0;
}
function publicItem(o) {
  return { id: o.id, created: o.created instanceof Date ? o.created.toISOString() : String(o.created),
    title: o.title, author: o.author, frames: o.frames, ms: o.ms, likes: o.likes || 0, plays: o.plays || 0, thumb: o.thumb };
}

function normalize(s) {
  const map = { "0": "o", "1": "i", "!": "i", "3": "e", "4": "a", "@": "a", "5": "s", "$": "s", "7": "t", "+": "t" };
  return String(s).toLowerCase().replace(/[01!34@5$7+]/g, c => map[c]);
}
function blockedWords() {
  const f = sheet("Filter"), extra = [];
  if (f && f.getLastRow() > 1)
    f.getRange(2, 1, f.getLastRow() - 1, 1).getValues().forEach(r => { const w = String(r[0]).trim(); if (w) extra.push(w); });
  return BLOCKED.concat(extra).map(w => ({ whole: w[0] === "=",
    w: normalize(w).replace(/[^a-z0-9\u3131-\uD7A3]/g, "") })).filter(b => b.w);
}
function isClean(text) {
  const n = normalize(text);
  const squashed = n.replace(/[^a-z0-9\u3131-\uD7A3]/g, "");
  const tokens = n.split(/[^a-z0-9\u3131-\uD7A3]+/).filter(Boolean);
  for (const b of blockedWords()) {
    if (b.whole) { if (tokens.indexOf(b.w) >= 0 || squashed === b.w) return false; }
    else if (squashed.indexOf(b.w) >= 0) return false;
  }
  return true;
}

function rateOk(author) {
  const cache = CacheService.getScriptCache();
  const all = +(cache.get("up_all") || 0), mine = +(cache.get("up_" + author.toLowerCase()) || 0);
  if (all >= UPLOADS_PER_10MIN || mine >= UPLOADS_PER_AUTHOR_10MIN) return false;
  cache.put("up_all", String(all + 1), 600);
  cache.put("up_" + author.toLowerCase(), String(mine + 1), 600);
  return true;
}

/* ---------------------------------------------------------------- GET */
function doGet(e) {
  try {
    const a = (e.parameter.action || "list");
    if (a === "list") {
      const items = rows().filter(o => o.id && o.hidden !== true).map(publicItem).reverse();
      return out({ ok: true, items: items });
    }
    if (a === "get") {
      const id = String(e.parameter.id || "");
      const r = findRow(id);
      if (!r) return out({ ok: false, error: "not found" });
      const o = rows().find(x => x._row === r);
      if (!o || o.hidden === true) return out({ ok: false, error: "not found" });
      const d = sheet("Data"), hit = d.getRange("A:A").createTextFinder(id).matchEntireCell(true).findNext();
      if (!hit) return out({ ok: false, error: "data missing" });
      const parts = d.getRange(hit.getRow(), 2, 1, Math.max(1, d.getLastColumn() - 1)).getValues()[0];
      const frames = JSON.parse(parts.join(""));
      return out({ ok: true, item: publicItem(o), frames: frames });
    }
    if (a === "map") {
      const m = PropertiesService.getScriptProperties().getProperty("CUBE_MAP");
      return out({ ok: true, map: m ? JSON.parse(m) : null });
    }
    return out({ ok: false, error: "unknown action" });
  } catch (err) {
    return out({ ok: false, error: String(err && err.message || err) });
  }
}

/* ---------------------------------------------------------------- POST */
function doPost(e) {
  let lock = null;
  try {
    const q = JSON.parse(e.postData.contents);
    lock = LockService.getScriptLock();
    lock.waitLock(15000);
    if (q.action === "upload") return out(upload(q));
    if (q.action === "admin") return out(adminOk(q.pw) ? { ok: true } : { ok: false, error: adminError() });
    if (q.action === "delete") {
      if (!adminOk(q.pw)) return out({ ok: false, error: adminError() });
      return out(deleteEntry(String(q.id || "")));
    }
    if (q.action === "setmap") {
      if (!adminOk(q.pw)) return out({ ok: false, error: adminError() });
      const m = q.map || {};
      const perm = (a, n) => Array.isArray(a) && a.length === n && a.every(x => Number.isInteger(x) && x >= 0 && x < n) && new Set(a).size === n;
      if (!perm(m.colMap, 64) || !perm(m.layerMap, 8)) return out({ ok: false, error: "not a valid wiring map" });
      PropertiesService.getScriptProperties().setProperty("CUBE_MAP", JSON.stringify({ colMap: m.colMap, layerMap: m.layerMap }));
      return out({ ok: true });
    }
    if (q.action === "like" || q.action === "play") {
      const r = findRow(q.id);
      if (!r) return out({ ok: false, error: "not found" });
      const col = COLS.indexOf(q.action === "like" ? "likes" : "plays") + 1;
      const cell = sheet("Gallery").getRange(r, col), v = (+cell.getValue() || 0) + 1;
      cell.setValue(v);
      return out(q.action === "like" ? { ok: true, likes: v } : { ok: true, plays: v });
    }
    return out({ ok: false, error: "unknown action" });
  } catch (err) {
    return out({ ok: false, error: String(err && err.message || err) });
  } finally {
    if (lock) try { lock.releaseLock(); } catch (x) {}
  }
}

function upload(q) {
  const title = String(q.title || "").trim().slice(0, MAX_TITLE);
  const author = String(q.author || "").trim().slice(0, MAX_AUTHOR);
  if (!title) return { ok: false, error: "Give the animation a title" };
  if (!author) return { ok: false, error: "Enter a name or nickname" };
  if (!isClean(title) || !isClean(author)) return { ok: false, error: "Please choose a different title or name" };

  const fr = q.frames;
  if (!Array.isArray(fr) || fr.length < 1) return { ok: false, error: "No frames" };
  if (fr.length > MAX_FRAMES) return { ok: false, error: "Too many frames (max " + MAX_FRAMES + ")" };
  let ms = 0;
  const clean = fr.map(f => {
    const d = Math.round(+f.d);
    if (!(d >= 1 && d <= 65535)) throw new Error("bad frame duration");
    if (typeof f.v !== "string" || !/^[A-Za-z0-9+/]{86}==$/.test(f.v)) throw new Error("bad frame data");
    ms += d;
    return { d: d, v: f.v };
  });
  const thumb = String(q.thumb || "");
  if (thumb && (thumb.length > MAX_THUMB || thumb.indexOf("data:image/png;base64,") !== 0))
    return { ok: false, error: "bad thumbnail" };

  const json = JSON.stringify(clean);
  const hash = Utilities.base64Encode(Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_1, json));
  if (rows().some(o => o.hash === hash && o.hidden !== true))
    return { ok: false, error: "This animation is already in the gallery" };
  if (!rateOk(author)) return { ok: false, error: "Too many uploads right now, try again in a few minutes" };

  const id = Utilities.getUuid().slice(0, 8);
  const parts = [];
  for (let i = 0; i < json.length; i += CHUNK) parts.push(json.slice(i, i + CHUNK));
  sheet("Data").appendRow([id].concat(parts));
  sheet("Gallery").appendRow([id, new Date(), title, author, clean.length, ms, 0, 0, false, thumb, hash]);
  sheet("Gallery").getRange(sheet("Gallery").getLastRow(), COLS.indexOf("hidden") + 1).insertCheckboxes();
  return { ok: true, id: id };
}

/* ---------------------------------------------------------------- admin */
function adminOk(pw) {
  const cache = CacheService.getScriptCache();
  if (+(cache.get("admin_fail") || 0) >= 10) return false;           // locked for 10 min
  const real = PropertiesService.getScriptProperties().getProperty("ADMIN_PASSWORD");
  if (!real) return false;
  const a = Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, String(pw || ""));
  const b = Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, real);
  let diff = 0; for (let i = 0; i < a.length; i++) diff |= a[i] ^ b[i];
  if (diff === 0) return true;
  cache.put("admin_fail", String(+(cache.get("admin_fail") || 0) + 1), 600);
  return false;
}
function adminError() {
  if (!PropertiesService.getScriptProperties().getProperty("ADMIN_PASSWORD")) return "No admin password set on the server";
  if (+(CacheService.getScriptCache().get("admin_fail") || 0) >= 10) return "Too many wrong passwords, try again in 10 minutes";
  return "Wrong password";
}
function deleteEntry(id) {
  if (!id) return { ok: false, error: "no id" };
  const r = findRow(id);
  if (!r) return { ok: false, error: "not found" };
  sheet("Gallery").deleteRow(r);
  const hit = sheet("Data").getRange("A:A").createTextFinder(id).matchEntireCell(true).findNext();
  if (hit) sheet("Data").deleteRow(hit.getRow());
  return { ok: true };
}

/* ------------------------------------------------- self-test (Run > test) */
function test() {
  Logger.log(isClean("Rainbow rain") + " " + !isClean("f.u.c.k") + " " + isClean("Scunthorpe") + " " + !isClean("ㅅㅂ"));  // all true
  Logger.log(rows().length + " gallery entries");
  Logger.log("admin password set: " + !!PropertiesService.getScriptProperties().getProperty("ADMIN_PASSWORD"));
}
