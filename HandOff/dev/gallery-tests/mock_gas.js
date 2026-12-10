// Minimal Google Apps Script mocks to exercise the gallery backend in Node.
const vm = require("vm"), fs = require("fs"), crypto = require("crypto");
function makeSheet(name) {
  const data = [];
  const sh = {
    name, data,
    getLastRow: () => data.length,
    getLastColumn: () => Math.max(0, ...data.map(r => r.length)),
    appendRow: r => data.push(r.slice()),
    deleteRow: n => data.splice(n - 1, 1),
    setFrozenRows() {},
    getRange(a, b, nr = 1, nc = 1) {
      if (typeof a === "string") {
        if (a === "A:A") return { createTextFinder: t => ({ matchEntireCell: () => ({ findNext: () => {
          const i = data.findIndex(r => String(r[0]) === t); return i < 0 ? null : { getRow: () => i + 1 }; } }) }) };
        return { insertCheckboxes() {} };
      }
      const r0 = a - 1, c0 = b - 1;
      return {
        getValues: () => Array.from({ length: nr }, (_, i) => Array.from({ length: nc }, (_, j) => (data[r0 + i] || [])[c0 + j] ?? "")),
        getValue: () => (data[r0] || [])[c0] ?? "",
        setValue: v => { data[r0][c0] = v; },
        insertCheckboxes() {}
      };
    }
  };
  return sh;
}
const sheets = {};
const ss = { getSheetByName: n => sheets[n] || null, insertSheet: n => (sheets[n] = makeSheet(n)), getSheets: () => Object.values(sheets), deleteSheet() {} };
const cache = new Map(); const props = { ADMIN_PASSWORD: "cube123" };
const ctx = {
  SpreadsheetApp: { getActiveSpreadsheet: () => ss },
  ContentService: { createTextOutput: s => ({ setMimeType: () => ({ body: s }) }), MimeType: { JSON: 1 } },
  LockService: { getScriptLock: () => ({ waitLock() {}, releaseLock() {} }) },
  CacheService: { getScriptCache: () => ({ get: k => cache.get(k) ?? null, put: (k, v) => cache.set(k, v) }) },
  Utilities: {
    getUuid: () => crypto.randomUUID(),
    base64Encode: b => Buffer.from(b.map ? b.map(x => x & 255) : b).toString("base64"),
    computeDigest: (alg, s) => [...crypto.createHash(alg === 1 ? "sha1" : "sha256").update(s).digest()].map(b => b > 127 ? b - 256 : b),
    DigestAlgorithm: { SHA_1: 1, SHA_256: 2 }
  },
  Logger: { log: x => console.log("LOG", x) },
  PropertiesService: { getScriptProperties: () => ({ getProperty: k => props[k] ?? null, setProperty: (k, v) => { props[k] = v; } }) },
  console
};
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(require("path").join(__dirname, "../../../backend/LED_Cube_Gallery_Backend_V2.gs"), "utf8"), ctx);
module.exports = { ctx, sheets };
