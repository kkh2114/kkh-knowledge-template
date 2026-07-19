#!/bin/bash
# check-scale-trigger.sh — wiki 규모 임계치 도달 시 CMDS 보류 항목 재검토 알림
# SessionStart 훅에서 호출된다. 임계치 미달이면 아무것도 출력하지 않는다.
# 근거: wiki/personal/CMDS-지식관리-시스템-분석.md §5 로드맵의 "조건부 보류" 항목.
#
# 임계치 (환경변수로 조정 가능):
#   KKH_SCALE_PAGE_TRIGGER  — wiki 콘텐츠 페이지 수 (기본 300, 현재 ~130)
#   KKH_SCALE_INDEX_TRIGGER — index.md 줄 수 (기본 150, 현재 ~77)
# 알림 빈도: 임계치 도달 후에도 7일에 1회만 (상태 파일로 제어)

set -u
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WIKI_DIR="$PROJECT_ROOT/wiki"
STATE_FILE="$PROJECT_ROOT/.claude/.scale-notify-state"
PAGE_TRIGGER="${KKH_SCALE_PAGE_TRIGGER:-300}"
INDEX_TRIGGER="${KKH_SCALE_INDEX_TRIGGER:-150}"
SNOOZE_DAYS=7

[ -d "$WIKI_DIR" ] || exit 0

# 콘텐츠 페이지 수 (.obsidian·.smart-env 등 숨김 폴더 제외)
page_count=$(find "$WIKI_DIR" -name "*.md" -not -path "*/.*/*" | wc -l | tr -d ' ')
index_lines=0
[ -f "$WIKI_DIR/index.md" ] && index_lines=$(wc -l < "$WIKI_DIR/index.md" | tr -d ' ')

# 임계치 미달이면 침묵
if [ "$page_count" -lt "$PAGE_TRIGGER" ] && [ "$index_lines" -lt "$INDEX_TRIGGER" ]; then
    exit 0
fi

# 스누즈: 최근 알림 후 SNOOZE_DAYS 이내면 침묵
now=$(date +%s)
if [ -f "$STATE_FILE" ]; then
    last=$(cat "$STATE_FILE" 2>/dev/null || echo 0)
    case "$last" in (*[!0-9]*|'') last=0;; esac
    if [ $(( now - last )) -lt $(( SNOOZE_DAYS * 86400 )) ]; then
        exit 0
    fi
fi
mkdir -p "$(dirname "$STATE_FILE")"
echo "$now" > "$STATE_FILE"

msg="📐 wiki 규모 임계치 도달 (페이지 ${page_count}/${PAGE_TRIGGER}, index ${index_lines}/${INDEX_TRIGGER}줄) — CMDS 보류 항목 재검토 시점입니다. 자세한 선택지는 Claude가 안내합니다."
ctx="wiki 규모 임계치에 도달했다 (콘텐츠 페이지 ${page_count}개 ≥ ${PAGE_TRIGGER} 또는 index.md ${index_lines}줄 ≥ ${INDEX_TRIGGER}). CMDS 벤치마크(wiki/personal/CMDS-지식관리-시스템-분석.md §5)에서 '규모가 커지면 재검토'로 보류해 둔 선택지를 사용자에게 안내하라: ① index.md 도메인별 분할 + graphify 커뮤니티를 상위 네비게이션으로 승격 (CMDS Head Quarter 패턴) ② _prompts·AGENTS.md에 STATIC/DYNAMIC 마커 도입 (프롬프트 캐싱 효율) ③ frontmatter에 precedence·token-estimate 필드 추가 (다문서 로드 우선순위) ④ 검색 성능 점검: pkm-manager-wiki-mcp maxSearchResults 한도와 graphify 쿼리 응답 시간 실측. 사용자가 이번 세션에서 다른 작업 중이면 한 줄로만 알리고, 채택 여부를 물어본 뒤 선택 시 설계로 진행하라. 이 알림은 7일에 1회만 나온다 (scripts/check-scale-trigger.sh, 임계치는 KKH_SCALE_* 환경변수로 조정)."

# JSON 출력 (systemMessage = 사용자 표시, additionalContext = 모델 주입)
python3 - "$msg" "$ctx" <<'PYEOF'
import json, sys
print(json.dumps({
    "systemMessage": sys.argv[1],
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": sys.argv[2],
    },
}, ensure_ascii=False))
PYEOF
