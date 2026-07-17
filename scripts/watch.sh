#!/usr/bin/env bash
# ============================================================
# watch.sh — raw/ 폴더 변경 감지 후 컴파일 알림
# 요구 도구: fswatch (brew install fswatch)
# 참조: AGENTS.md §10 / 시나리오 ⑧-A
# ============================================================

set -euo pipefail

# ---- .env 로드 ----
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT"

if [[ -f "$PROJECT_ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$PROJECT_ROOT/.env"
  set +a
fi

# ---- 기본값 (env 없을 때) ----
KKH_RAW="${KKH_RAW:-$PROJECT_ROOT/raw}"
KKH_WATCH_DEBOUNCE="${KKH_WATCH_DEBOUNCE:-30}"
KKH_WATCH_TARGET="${KKH_WATCH_TARGET:-raw}"

# ---- 전제 조건 확인 ----
if ! command -v fswatch >/dev/null 2>&1; then
  echo "❌ fswatch 가 설치되어 있지 않습니다."
  echo "   설치: brew install fswatch"
  exit 1
fi

if [[ ! -d "$KKH_RAW" ]]; then
  echo "❌ raw 디렉토리가 존재하지 않습니다: $KKH_RAW"
  exit 1
fi

# ---- 알림 함수 ----
notify() {
  local changed_path="$1"
  local relative="${changed_path#$PROJECT_ROOT/}"

  # macOS 알림 센터
  osascript -e "display notification \"$relative 변경 감지\" with title \"KKH-Knowledge\" sound name \"Tink\"" 2>/dev/null || true

  # 콘솔 로그
  printf '\n\033[1;33m[%s]\033[0m raw 변경: %s\n' "$(date '+%F %T')" "$relative"
  printf '  → /compile 실행하여 wiki 갱신 권장\n\n'
}

# ---- 시작 배너 ----
cat <<EOF
============================================================
 KKH-Knowledge watch 시작
------------------------------------------------------------
 대상       : $KKH_RAW
 디바운스   : ${KKH_WATCH_DEBOUNCE}s (변경 중복 방지)
 종료 방법  : Ctrl+C
------------------------------------------------------------
 ⚠ 이 스크립트는 **알림만** 보낸다.
   실제 LLM 컴파일은 사용자가 /compile 로 수동 실행.
============================================================
EOF

# ---- 감시 루프 ----
# -l : latency (초 단위 디바운스)
# -r : 재귀
# --event=Updated,Created,Removed : 파일 단위 이벤트만
fswatch \
  -l "$KKH_WATCH_DEBOUNCE" \
  -r \
  --event=Updated \
  --event=Created \
  --event=Removed \
  --event=Renamed \
  "$KKH_RAW" \
| while IFS= read -r changed; do
    notify "$changed"
  done
