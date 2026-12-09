/* assets/ → public/assets/ 的鏡像同步。
   Worker 的靜態資源目錄是 public/，但原始檔放在 assets/。
   這份複本原本靠手動維護，結果漂移了：封面圖 56 張一張都沒複製過去，
   style.css 也停在舊版，線上等於跑著舊樣式。
   build 和 deploy 前都會跑這支，讓兩邊永遠一致。 */
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const ROOT = path.join(__dirname, "..");
const SRC = path.join(ROOT, "assets");
const DST = path.join(ROOT, "public", "assets");

let copied = 0, removed = 0, kept = 0;

function walk(dir, base = "") {
  const out = [];
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const rel = base ? path.join(base, e.name) : e.name;
    if (e.isDirectory()) out.push(...walk(path.join(dir, e.name), rel));
    else out.push(rel);
  }
  return out;
}

const srcFiles = new Set(walk(SRC));

for (const rel of srcFiles) {
  const s = path.join(SRC, rel), d = path.join(DST, rel);
  // 大小與 mtime 都沒變就跳過，省去每次都重寫幾百個檔
  if (fs.existsSync(d)) {
    const a = fs.statSync(s), b = fs.statSync(d);
    if (a.size === b.size && Math.abs(a.mtimeMs - b.mtimeMs) < 1000) { kept++; continue; }
    if (a.size === b.size && fs.readFileSync(s).equals(fs.readFileSync(d))) { kept++; continue; }
  }
  fs.mkdirSync(path.dirname(d), { recursive: true });
  fs.copyFileSync(s, d);
  copied++;
}

// assets/ 裡刪掉的，public/ 也要跟著刪，否則舊檔會一直被部署上去
if (fs.existsSync(DST)) {
  for (const rel of walk(DST)) {
    if (!srcFiles.has(rel)) { fs.unlinkSync(path.join(DST, rel)); removed++; }
  }
}

console.log(`· public/assets 同步：複製 ${copied}、刪除 ${removed}、未變動 ${kept}`);
