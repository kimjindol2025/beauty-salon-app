#!/data/data/com.termux/files/usr/bin/bash
# 미용실 앱 종료 (PID 파일 기반, graceful)

PID_FILE="$HOME/tmp/beauty-salon.pid"

if [ ! -f "$PID_FILE" ]; then
  # PID 파일 없으면 이름으로 fallback
  PIDS=$(pgrep -f "bootstrap.js run src/main.fl" 2>/dev/null || true)
  if [ -z "$PIDS" ]; then
    echo "ℹ️  실행 중인 앱이 없습니다"
    exit 0
  fi
  echo "⚠️  PID 파일 없음 — 이름 매칭으로 종료: $PIDS"
  echo "$PIDS" | xargs -r kill -TERM
  sleep 2
  echo "$PIDS" | xargs -r kill -9 2>/dev/null || true
  exit 0
fi

PID=$(cat "$PID_FILE")
if kill -0 "$PID" 2>/dev/null; then
  echo "🛑 SIGTERM 송신 (PID $PID)"
  kill -TERM "$PID"
  # 최대 10초 graceful 대기
  for i in $(seq 1 10); do
    sleep 1
    if ! kill -0 "$PID" 2>/dev/null; then
      echo "✅ 정상 종료 (${i}초)"
      rm -f "$PID_FILE"
      exit 0
    fi
  done
  echo "⚠️  graceful 실패, SIGKILL 강제 종료"
  kill -9 "$PID" 2>/dev/null || true
else
  echo "ℹ️  PID $PID 는 이미 종료됨"
fi
rm -f "$PID_FILE"
