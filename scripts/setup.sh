#!/bin/bash
# setup.sh — 클론 후 도구 층 점검·설치 (SETUP.md의 자동화 버전)
# 사용:
#   bash scripts/setup.sh          # 점검 + 부족한 것 설치 (venv·pip 범위만)
#   bash scripts/setup.sh --check  # 점검만 (아무것도 설치하지 않음)
# 원칙: brew 등 시스템 설치는 안내만 하고 자동 실행하지 않는다.

set -u
CHECK_ONLY=false
[ "${1:-}" = "--check" ] && CHECK_ONLY=true
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

ok()   { printf "  ✅ %s\n" "$1"; }
warn() { printf "  ⚠️  %s\n" "$1"; }
miss() { printf "  ❌ %s\n" "$1"; }

echo "== ① 필수 =="
command -v git >/dev/null && ok "git $(git --version | awk '{print $3}')" || miss "git 없음 — xcode-select --install"
if command -v python3 >/dev/null; then
    PYV=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
    python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,11) else 1)' \
        && ok "python3 $PYV" || warn "python3 $PYV — 3.11+ 권장 (brew install python)"
else
    miss "python3 없음 — brew install python"
fi
command -v claude >/dev/null && ok "Claude Code $(claude --version 2>/dev/null | head -1)" \
    || warn "claude CLI 없음 — https://claude.com/claude-code (데스크탑 앱 사용 시 무시 가능)"
[ -f .env ] && ok ".env 존재" || { warn ".env 없음"; $CHECK_ONLY || { cp .env.example .env && ok ".env 생성 (.env.example 복사 — 값은 직접 입력)"; }; }

echo "== ② 수집 의존성 (venv) =="
if [ -x .venv/bin/python3 ]; then
    ok "가상환경 .venv 존재"
else
    if $CHECK_ONLY; then miss ".venv 없음 — bash scripts/setup.sh 로 생성"; else
        python3 -m venv .venv && ok ".venv 생성"
    fi
fi
if [ -x .venv/bin/python3 ]; then
    if .venv/bin/python3 -c "import trafilatura, yt_dlp" 2>/dev/null; then
        ok "requirements 설치됨 (trafilatura·yt-dlp)"
    else
        if $CHECK_ONLY; then miss "requirements 미설치 — .venv/bin/pip install -r requirements.txt"; else
            .venv/bin/pip install -q -r requirements.txt && ok "requirements 설치 완료"
        fi
    fi

    echo "== ③ 지식 그래프 =="
    if .venv/bin/python3 -c "import graphify" 2>/dev/null; then
        ok "graphifyy 설치됨"
    else
        if $CHECK_ONLY; then miss "graphifyy 미설치 — .venv/bin/pip install graphifyy"; else
            .venv/bin/pip install -q graphifyy && ok "graphifyy 설치 완료"
        fi
    fi
    .venv/bin/python3 -c "import mcp" 2>/dev/null && ok "mcp SDK 설치됨 (Desktop 연동 가능)" \
        || warn "mcp SDK 없음 — Claude Desktop 연동(⑥)을 쓸 때만: .venv/bin/pip install mcp"
fi

echo "== ④~⑤ 선택 =="
command -v fswatch >/dev/null && ok "fswatch (watch 모드 가능)" || warn "fswatch 없음 — watch 모드 쓰려면: brew install fswatch"
if [ -f .env ] && grep -q '^TELEGRAM_BOT_TOKEN="..*"' .env 2>/dev/null; then
    ok "Telegram 봇 설정됨"
else
    warn "Telegram 봇 미설정 — 원격 수집 쓰려면: bash scripts/setup_telegram.sh"
fi

echo ""
echo "완료. 다음 단계: SETUP.md '설치 후 첫 확인' 4단계를 따라가세요."
$CHECK_ONLY && echo "(--check 모드: 아무것도 변경하지 않았습니다)"
exit 0
