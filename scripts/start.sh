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

# 1) MariaDB 자동 시작 (idempotent)
echo "🔧 MariaDB 준비..."
bash scripts/start-mariadb.sh

# 2) 기존 미용실 앱 정리
if [ -f "$PID_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE")
  if kill -0 "$OLD_PID" 2>/dev/null; then
    echo "⚠️  기존 앱 프로세스 종료 (PID $OLD_PID)"
    kill -TERM "$OLD_PID" 2>/dev/null || true
    sleep 2
    kill -9 "$OLD_PID" 2>/dev/null || true
  fi
  rm -f "$PID_FILE"
fi

# 3) DB 존재 확인
echo "🔧 beauty_salon DB 확인..."
mariadb -u root --socket="${MARIADB_SOCK:-/data/data/com.termux/files/usr/tmp/mysqld.sock}" \
  -e "CREATE DATABASE IF NOT EXISTS beauty_salon DEFAULT CHARSET=utf8mb4" 2>/dev/null

# 4) 앱 실행
if [ "$1" = "--detach" ] || [ "$1" = "-d" ]; then
  echo "🚀 백그라운드 실행 (포트 $PORT) → $LOG_FILE"
  nohup env PORT="$PORT" node bootstrap.js run src/main.fl > "$LOG_FILE" 2>&1 &
  echo $! > "$PID_FILE"
  disown
  sleep 3
  # health check
  for i in 1 2 3 4 5; do
    if curl -sf "http://localhost:$PORT/api/health" >/dev/null 2>&1; then
      echo "✅ 서버 준비 완료 (PID $(cat $PID_FILE))"
      echo "   URL:  http://localhost:$PORT"
      echo "   로그: tail -f $LOG_FILE"
      exit 0
    fi
    sleep 1
  done
  echo "❌ 서버 기동 확인 실패 — 로그:"
  tail -20 "$LOG_FILE"
  exit 1
else
  echo "🚀 포그라운드 실행 (포트 $PORT, Ctrl+C 로 종료)"
  exec env PORT="$PORT" node bootstrap.js run src/main.fl
fi
