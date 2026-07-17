#!/usr/bin/env bash
# setup_telegram.sh — Telegram 봇 + macOS launchd git pull 설정 가이드
#
# 실행: bash scripts/setup_telegram.sh
#
# 이 스크립트는 자동 설치가 아닌 '체크리스트 안내'입니다.
# 각 단계를 직접 진행 후 Enter를 눌러 다음으로 넘어갑니다.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PLIST="$PROJECT_ROOT/com.kkh.gitpull.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/com.kkh.gitpull.plist"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok() { echo -e "${GREEN}✓${NC} $1"; }
step() { echo -e "\n${YELLOW}▶ $1${NC}"; }
pause() { read -rp "  완료 후 Enter →"; }

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  KKH-Knowledge Telegram 봇 설정 가이드"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ── Step 1: GitHub 리모트 확인 ────────────────────────────────────────────────
step "Step 1 — GitHub 리포지토리 확인"
cd "$PROJECT_ROOT"
if git remote get-url origin &>/dev/null; then
    REMOTE=$(git remote get-url origin)
    ok "리모트 설정됨: $REMOTE"
else
    echo "  리모트가 없습니다. GitHub에 레포를 만들고 아래 명령을 실행하세요:"
    echo ""
    echo "  git remote add origin https://github.com/<YOUR_USERNAME>/llm-wiki.git"
    echo "  git push -u origin main"
    pause
fi

# ── Step 2: GitHub Fine-grained PAT ──────────────────────────────────────────
step "Step 2 — GitHub Fine-grained Personal Access Token 발급"
echo "  브라우저에서: https://github.com/settings/personal-access-tokens/new"
echo ""
echo "  설정 값:"
echo "    Token name: kkh-telegram-bot"
echo "    Expiration: 1 year"
echo "    Repository access: Only select repositories → 이 레포 선택"
echo "    Permissions → Contents: Read and write"
echo ""
echo "  발급된 토큰을 .env 의 GITHUB_TOKEN 에 입력하세요."
pause

# ── Step 3: Telegram Bot 발급 ─────────────────────────────────────────────────
step "Step 3 — Telegram Bot 토큰 발급"
echo "  1. Telegram 앱에서 @BotFather 검색"
echo "  2. /newbot 명령 → 봇 이름 입력 (예: KKH Knowledge Bot)"
echo "  3. 발급된 토큰을 .env 의 TELEGRAM_BOT_TOKEN 에 입력"
echo ""
echo "  내 Telegram user_id 확인:"
echo "    @userinfobot 에게 메시지 전송 → 숫자 ID 확인"
echo "    .env 의 TELEGRAM_ALLOWED_USERS 에 입력 (본인 ID만)"
pause

# ── Step 4: .env 업데이트 확인 ───────────────────────────────────────────────
step "Step 4 — .env 파일 확인"
if [ -f "$PROJECT_ROOT/.env" ]; then
    if grep -q "TELEGRAM_BOT_TOKEN" "$PROJECT_ROOT/.env"; then
        ok ".env 에 Telegram 변수 있음"
    else
        echo "  .env 에 다음 줄을 추가하세요:"
        echo ""
        echo "  # Telegram Bot"
        echo "  TELEGRAM_BOT_TOKEN=\"\""
        echo "  TELEGRAM_ALLOWED_USERS=\"\"  # 본인 Telegram user_id"
        echo "  GITHUB_TOKEN=\"\""
        echo "  GITHUB_REPO=\"<owner>/<repo>\"  # 예: kkh2114/llm-wiki"
        echo "  GITHUB_BRANCH=main"
        pause
    fi
fi

# ── Step 5: Bot 의존성 설치 ───────────────────────────────────────────────────
step "Step 5 — Bot 의존성 설치 (로컬 테스트용)"
echo "  pip install -r scripts/requirements_bot.txt"
read -rp "  지금 설치하시겠습니까? [y/N] " ans
if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
    if [ -f "$PROJECT_ROOT/.venv/bin/pip" ]; then
        "$PROJECT_ROOT/.venv/bin/pip" install -r "$SCRIPT_DIR/requirements_bot.txt"
    else
        pip3 install -r "$SCRIPT_DIR/requirements_bot.txt"
    fi
    ok "설치 완료"
fi

# ── Step 6: 로컬 테스트 ──────────────────────────────────────────────────────
step "Step 6 — 로컬 폴링 모드 테스트"
echo "  .env 설정 완료 후 아래 명령으로 봇 실행:"
echo ""
echo "  source .env && python3 scripts/telegram_bot.py"
echo ""
echo "  Telegram 앱에서 봇에게 텍스트 · URL · 사진을 보내 테스트하세요."
echo "  GitHub inbox/ 에 파일이 커밋되면 성공입니다."
pause

# ── Step 7: launchd git pull 설치 ────────────────────────────────────────────
step "Step 7 — macOS launchd git pull 자동화 (5분마다)"
chmod +x "$SCRIPT_DIR/launchd_gitpull.sh"
cp "$PLIST" "$PLIST_DEST"
launchctl load "$PLIST_DEST" 2>/dev/null && ok "launchd 등록 완료" || echo "  (이미 등록됨)"
echo ""
echo "  로그 확인: tail -f /tmp/kkh-gitpull.log"
echo "  중지: launchctl unload $PLIST_DEST"

# ── Step 8: Render 배포 ───────────────────────────────────────────────────────
step "Step 8 — Render 배포 (선택사항, 24/7 운영)"
echo "  1. https://render.com 무료 계정 생성"
echo "  2. New Web Service → GitHub 연결 → 이 레포 선택"
echo "  3. 빌드 설정:"
echo "     Build Command: pip install -r scripts/requirements_bot.txt"
echo "     Start Command: python scripts/telegram_bot.py"
echo "  4. Environment Variables 에 .env 값 모두 입력"
echo "  5. WEBHOOK_URL = https://<your-app>.onrender.com/<BOT_TOKEN>"
echo ""
echo "  → Render가 발급한 URL을 WEBHOOK_URL 에 설정하면 webhook 모드로 자동 전환"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ok "설정 가이드 완료!"
echo "  워크플로: 모바일 Telegram → 봇 → GitHub → git pull → inbox/ → 다듬기 → raw/ → /compile"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
