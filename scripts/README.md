# scripts/ — 자동화 스크립트

모델 독립·맥OS 표준 도구 우선. 종속성 최소화.

## 파일

| 파일 | 언어 | 용도 |
|---|---|---|
| `watch.sh` | bash + fswatch | raw/ 변경 감지 → macOS 알림 |
| `notify-compile.sh` | bash | 수동 알림 발송 헬퍼 |
| `validate_frontmatter.py` | Python 3.11+ | wiki frontmatter 스키마 검증 |
| `add-youtube.sh` | bash + yt-dlp + python3 | YouTube URL → inbox/*.md (자막·설명 포함, 3단계 fallback) |
| `youtube_transcript.py` | python3 | YouTube 자막 3단계 추출기 (youtube-transcript-api → Gemini API → yt-dlp SRT) |
| `add-link.sh` | bash + trafilatura + python3 | 일반 웹 URL → inbox/*.md (본문·메타데이터 자동 추출) |
| `telegram_bot.py` | Python 3.11+ | **Telegram → inbox/** 원격 수집 봇 (텍스트·URL·사진·파일) |
| `requirements_bot.txt` | — | telegram_bot.py 전용 의존성 |
| `setup_telegram.sh` | bash | Telegram 봇 + launchd 설정 단계별 가이드 |
| `launchd_gitpull.sh` | bash | macOS launchd용 git pull 래퍼 (5분마다 자동 동기화) |

## 실행 방법

### watch 시작
```bash
./scripts/watch.sh
```
- `fswatch` 가 `raw/` 를 30초 디바운스로 감시
- 변경 시 macOS 알림 + 콘솔 로그
- 자동 LLM 호출 없음 — 알림만

### frontmatter 검증
```bash
.venv/bin/python scripts/validate_frontmatter.py
# 또는 특정 폴더
.venv/bin/python scripts/validate_frontmatter.py wiki/business
```

### 수동 알림 발송
```bash
./scripts/notify-compile.sh "raw/ 변경 — /compile 검토"
```

### Telegram 봇 (원격 수집)

```bash
# 1. 설정 가이드 (최초 1회)
bash scripts/setup_telegram.sh

# 2. 로컬 테스트 (polling 모드)
source .env && python3 scripts/telegram_bot.py

# 3. git pull 자동화 확인
tail -f /tmp/kkh-gitpull.log
```

워크플로: 모바일 Telegram → 봇(GitHub 커밋) → launchd git pull → `inbox/` → 사용자가 다듬기 → `raw/` 로 이전 → fswatch 알림 → `/compile`

---

## 확장 규칙 (AGENTS.md §2.2 준수)

스크립트 추가 시:
- bash/python 중 택1. 둘 다 표준 도구로 가능해야 함
- 외부 의존성 추가 시 `requirements.txt` 업데이트
- 모델 API 호출 스크립트는 **CLAUDE.md 전용 부록**으로 분리 (타 모델 환경에서 무시 가능하도록)
