#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TASKS_FILE="$PROJECT_DIR/STATE/TASKS.json"
LOG_FILE="$PROJECT_DIR/STATE/resume.log"
PROMPT="Đọc STATE/CHECKPOINT.md và STATE/TASKS.json, tiếp tục thực hiện chính xác từ task chưa hoàn thành tiếp theo và giữ nguyên cơ chế checkpoint."

mkdir -p "$PROJECT_DIR/STATE"
touch "$LOG_FILE"

log() {
  printf "[%s] %s\n" "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "$*" | tee -a "$LOG_FILE"
}

is_all_completed() {
  node -e '
    const fs = require("fs");
    try {
      const data = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
      process.exit(data.all_completed === true ? 0 : 1);
    } catch (e) {
      process.exit(1);
    }
  ' "$TASKS_FILE"
}

check_agy_ready() {
  agy -p "Reply only: OK" --print-timeout 30s >/dev/null 2>&1
}

log "Auto-resume watchdog started in $PROJECT_DIR"

while true; do
  if is_all_completed; then
    log "ALL_COMPLETED=true in STATE/TASKS.json. Watchdog exiting cleanly."
    exit 0
  fi

  log "Invoking agy to resume from checkpoint..."
  set +e
  OUTPUT=$(cd "$PROJECT_DIR" && agy --dangerously-skip-permissions --mode auto -p "$PROMPT" 2>&1)
  EXIT_CODE=$?
  set -e

  echo "$OUTPUT" >> "$LOG_FILE"
  log "agy exited with code $EXIT_CODE"

  if is_all_completed; then
    log "ALL_COMPLETED=true after run. Exiting."
    exit 0
  fi

  if echo "$OUTPUT" | grep -qiE "rate.?limit|quota|429|resource_exhausted|too many requests|usage limit"; then
    log "Rate-limit or quota exhaustion detected. Entering smart wait loop (checking every 5 minutes)..."
    while true; do
      sleep 300
      log "Pinging agy to check if limits have reset..."
      if check_agy_ready; then
        log "Limits appear to have reset! Resuming..."
        break
      fi
      log "Still limited or unavailable. Sleeping another 5 minutes..."
    done
  else
    log "Non-rate-limit exit ($EXIT_CODE). Waiting 60s before retry..."
    sleep 60
  fi
done
