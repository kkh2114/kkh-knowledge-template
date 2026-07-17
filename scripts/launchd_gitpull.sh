#!/usr/bin/env bash
# launchd_gitpull.sh — macOS launchd가 5분마다 실행하는 git pull 래퍼
#
# 설치 방법:
#   bash scripts/setup_telegram.sh
# 또는 수동:
#   cp com.kkh.gitpull.plist ~/Library/LaunchAgents/
#   launchctl load ~/Library/LaunchAgents/com.kkh.gitpull.plist
#
# 로그 확인:
#   tail -f /tmp/kkh-gitpull.log

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

# git pull (fast-forward 전용 — 충돌 방지)
if git pull --ff-only origin main 2>&1; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') [OK] git pull 완료"
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') [WARN] git pull 실패 또는 변경 없음"
fi
