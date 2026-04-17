#!/data/data/com.termux/files/usr/bin/bash
# MariaDB 데몬 자동 시작 (idempotent)
# - 이미 실행 중이면 skip
# - 없으면 mariadbd-safe 백그라운드 시작
# - ping 확인 후 종료

set -e

SOCK="${MARIADB_SOCK:-/data/data/com.termux/files/usr/tmp/mysqld.sock}"
DATADIR="${MARIADB_DATADIR:-/data/data/com.termux/files/usr/var/lib/mysql}"
PORT="${MARIADB_PORT:-3306}"
LOG="$HOME/tmp/mariadbd.log"

mkdir -p "$(dirname "$SOCK")" "$(dirname "$LOG")"

# 이미 떠있는지 ping
if mariadb-admin -u root --socket="$SOCK" ping >/dev/null 2>&1; then
  echo "✅ MariaDB 이미 실행 중 ($SOCK)"
  exit 0
fi

# 없으면 시작
echo "🚀 MariaDB 시작..."
nohup mariadbd-safe \
  --datadir="$DATADIR" \
  --socket="$SOCK" \
  --port="$PORT" \
  > "$LOG" 2>&1 &
disown

# 최대 15초 대기 (ping)
for i in $(seq 1 15); do
  sleep 1
  if mariadb-admin -u root --socket="$SOCK" ping >/dev/null 2>&1; then
    echo "✅ MariaDB 시작 완료 (${i}초)"
    exit 0
  fi
done

echo "❌ MariaDB 시작 실패 - 로그 확인: $LOG"
tail -20 "$LOG" 2>/dev/null
exit 1
