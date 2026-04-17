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

# AI-first: 구조화된 한 줄 status 출력 (key=value)
if mariadb-admin -u root --socket="$SOCK" ping >/dev/null 2>&1; then
  echo "mariadb=running sock=$SOCK"
  exit 0
fi

nohup mariadbd-safe \
  --datadir="$DATADIR" \
  --socket="$SOCK" \
  --port="$PORT" \
  > "$LOG" 2>&1 &
disown

for i in $(seq 1 15); do
  sleep 1
  if mariadb-admin -u root --socket="$SOCK" ping >/dev/null 2>&1; then
    echo "mariadb=started sock=$SOCK waited=${i}s"
    exit 0
  fi
done

echo "mariadb=failed log=$LOG" >&2
tail -20 "$LOG" 2>/dev/null >&2
exit 1
