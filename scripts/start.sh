#!/data/data/com.termux/files/usr/bin/bash
# 미용실 앱 올인원 프로덕션 시작 스크립트
#
# 사용:
#   bash scripts/start.sh                  # 기본 포트 30322
#   PORT=30333 bash scripts/start.sh       # 커스텀 포트
#   bash scripts/start.sh --detach         # 백그라운드 실행 (PID 파일)
#
# 종료:
#   bash scripts/stop.sh

set -e
cd "$(dirname "$0")/.."

PORT="${PORT:-30322}"
PID_FILE="$HOME/tmp/beauty-salon.pid"
LOG_FILE="$HOME/tmp/beauty-salon.log"
mkdir -p "$(dirname "$PID_FILE")"

# AI-first: 구조화된 key=value 출력만. 에러는 stderr.

# 1) MariaDB (idempotent)
bash scripts/start-mariadb.sh

# 2) 기존 앱 정리
if [ -f "$PID_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE")
  if kill -0 "$OLD_PID" 2>/dev/null; then
    kill -TERM "$OLD_PID" 2>/dev/null || true
    sleep 2
    kill -9 "$OLD_PID" 2>/dev/null || true
  fi
  rm -f "$PID_FILE"
fi

# 3) DB
mariadb -u root --socket="${MARIADB_SOCK:-/data/data/com.termux/files/usr/tmp/mysqld.sock}" \
  -e "CREATE DATABASE IF NOT EXISTS beauty_salon DEFAULT CHARSET=utf8mb4" 2>/dev/null

# 4) 앱
if [ "$1" = "--detach" ] || [ "$1" = "-d" ]; then
  nohup env PORT="$PORT" node bootstrap.js run src/main.fl > "$LOG_FILE" 2>&1 &
  echo $! > "$PID_FILE"
  disown
  sleep 3
  for i in 1 2 3 4 5; do
    if curl -sf "http://localhost:$PORT/api/health" >/dev/null 2>&1; then
      echo "app=running pid=$(cat $PID_FILE) port=$PORT log=$LOG_FILE"
      exit 0
    fi
    sleep 1
  done
  echo "app=failed log=$LOG_FILE" >&2
  tail -20 "$LOG_FILE" >&2
  exit 1
else
  exec env PORT="$PORT" node bootstrap.js run src/main.fl
fi
