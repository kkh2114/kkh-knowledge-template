#!/usr/bin/env bash
# ============================================================
# notify-compile.sh — 수동 알림 헬퍼
# 사용: ./scripts/notify-compile.sh "메시지"
# ============================================================

set -euo pipefail

MSG="${1:-컴파일 대기 중}"

osascript -e "display notification \"$MSG\" with title \"KKH-Knowledge\" sound name \"Tink\"" 2>/dev/null || true

printf '[%s] %s\n' "$(date '+%F %T')" "$MSG"
