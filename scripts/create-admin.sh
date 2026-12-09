#!/usr/bin/env bash
# 建立／重設後台帳號。密碼用隱藏輸入，不會進 shell 歷史，也不會寫進任何保留的檔案。
#   用法： bash scripts/create-admin.sh            → 建到遠端（正式站）
#          bash scripts/create-admin.sh --local    → 建到本機開發資料庫
set -euo pipefail
cd "$(dirname "$0")/.."

TARGET=--remote
[ "${1:-}" = "--local" ] && TARGET=--local

read -rp "帳號（直接 Enter 用 venshin）： " U
U=${U:-venshin}
read -rsp "密碼： " P; echo
read -rsp "再輸入一次： " P2; echo
[ "$P" = "$P2" ] || { echo "兩次密碼不同，已取消。"; exit 1; }
[ ${#P} -ge 8 ] || { echo "密碼至少 8 個字元，已取消。"; exit 1; }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP" scripts/seed.sql' EXIT

ADMIN_USER="$U" ADMIN_PASS="$P" node scripts/seed.js >/dev/null
# 只取帳號那一段，不重灌文章
awk '/^-- 後台帳號/{f=1} f' scripts/seed.sql > "$TMP/admin.sql"
grep -q 'INSERT INTO admin_users' "$TMP/admin.sql" || { echo "產生失敗，已取消。"; exit 1; }

npx wrangler d1 execute venshin-dental "$TARGET" --file="$TMP/admin.sql" >/dev/null
echo "✓ 帳號「${U}」已建立／更新（${TARGET}）"
