-- 線上預約收件匣
--
-- 原本 booking.js 的 ENDPOINT 是空字串：病人填完表單，程式只是延遲 320ms
-- 顯示「預約資料已送出，我們會以電話或 LINE 與你確認」，但資料沒有送到
-- 任何地方。診所收不到，也就不可能回電；病人卻以為約好了。
-- 這張表就是那個缺掉的收件匣。

CREATE TABLE bookings (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  name       TEXT NOT NULL,
  phone      TEXT NOT NULL,
  email      TEXT,
  service    TEXT,                 -- 診療項目（顯示用文字）
  visit      TEXT,                 -- 初診／複診
  date_label TEXT,                 -- 病人看到的日期文字，如「12/15（一）」
  date_iso   TEXT,                 -- 同一天的 YYYY-MM-DD，排序用
  time_slot  TEXT,                 -- 時段，如「上午」
  note       TEXT,
  status     TEXT NOT NULL DEFAULT 'new',   -- new / contacted / done / cancelled
  ip         TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  handled_at TEXT,
  handled_by INTEGER
);

CREATE INDEX idx_bookings_status  ON bookings (status, created_at DESC);
CREATE INDEX idx_bookings_created ON bookings (created_at DESC);
