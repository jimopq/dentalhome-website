-- 文章封面：舊站每篇文章都有專屬封面圖，改用它而不是從內文截第一張圖。
-- 寬高一起存，標記上寫得出正確尺寸，載入時才不會跳版。
ALTER TABLE articles ADD COLUMN cover   TEXT;
ALTER TABLE articles ADD COLUMN cover_w INTEGER;
ALTER TABLE articles ADD COLUMN cover_h INTEGER;
