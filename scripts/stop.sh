#!/data/data/com.termux/files/usr/bin/bash
# 미용실 앱 종료 (PID 파일 기반, graceful)

PID_FILE="$HOME/tmp/beauty-salon.pid"

if [ ! -f "$PID_FILE" ]; then
  PIDS=$(pgrep -f "bootstrap.js run src/main.fl" 2>/dev/null || true)
  if [ -z "$PIDS" ]; then
    echo "app=not_running"
    exit 0
  fi
  echo "$PIDS" | xargs -r kill -TERM
  sleep 2
  echo "$PIDS" | xargs -r kill -9 2>/dev/null || true
  echo "app=stopped method=name_match pids=$PIDS"
  exit 0
fi

PID=$(cat "$PID_FILE")
if kill -0 "$PID" 2>/dev/null; then
  kill -TERM "$PID"
  for i in $(seq 1 10); do
    sleep 1
    if ! kill -0 "$PID" 2>/dev/null; then
      rm -f "$PID_FILE"
      echo "app=stopped pid=$PID method=sigterm waited=${i}s"
      exit 0
    fi
  done
  kill -9 "$PID" 2>/dev/null || true
  rm -f "$PID_FILE"
  echo "app=stopped pid=$PID method=sigkill"
else
  rm -f "$PID_FILE"
  echo "app=already_dead pid=$PID"
fi
