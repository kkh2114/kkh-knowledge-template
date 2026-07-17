# SETUP — 클론 후 설치·설정 가이드

> 클론만 하면 규칙·커맨드·절차는 바로 작동한다.
> 아래는 **도구 층**의 설치 안내다. ①만 필수, 나머지는 쓰는 기능만 골라 설치.
> 자동 점검·설치: `bash scripts/setup.sh` (아래 전 항목을 체크하고 부족한 것을 안내/설치)

## ① 필수

| 항목 | 설치 | 확인 |
|------|------|------|
| **Claude Code** | https://claude.com/claude-code (CLI 또는 데스크탑) | `claude --version` |
| **git** | macOS 기본 포함 (`xcode-select --install`) | `git --version` |
| **Python 3.11+** | macOS: `brew install python` | `python3 --version` |
| **.env 작성** | `cp .env.example .env` 후 값 입력 (API 키 전부 선택 — 비워도 동작) | — |

여기까지 하면: 수집(`/add-link` 웹 본문은 ② 필요)·컴파일(`/compile`)·질의(`/ask`)·검증(`/validate`) 등
핵심 워크플로가 작동한다.

## ② 수집 스크립트 의존성 (권장)

`/add-link`(웹 본문 추출)·`/add-youtube`(자막 수집)가 사용:

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
```

- 포함: `trafilatura`(웹 본문), `yt-dlp`(유튜브), `python-frontmatter` 등
- 유튜브 자막 2단계 fallback을 쓰려면 `.env`에 `GEMINI_API_KEY` 입력 (선택)

## ③ 지식 그래프 (권장 — wiki 50+ 축적 후 진가)

`/graphify-update`(그래프 생성·증분 갱신, `/compile`이 자동 호출)와
`/ask`의 관계 검색이 사용:

```bash
.venv/bin/pip install graphifyy
```

- `/compile` 시 그래프 갱신이 실패해도 컴파일은 정상 완료된다 (실패 격리)
- 참고: `/graphify` 풀 빌드 커맨드는 전역 graphify 스킬이 있는 환경 전용이다.
  일반 팀원 환경에서는 **`/graphify-update`가 자체 완결**이므로 이것만 쓰면 된다.

## ④ watch 모드 (선택)

raw/ 폴더 변경을 감지해 컴파일 시점을 알림 (자동 LLM 호출은 하지 않음):

```bash
brew install fswatch
./scripts/watch.sh
```

## ⑤ Telegram 원격 수집 (선택)

폰에서 URL을 던지면 inbox로 수집되는 파이프라인. 각자 봇 토큰이 필요하다:

```bash
bash scripts/setup_telegram.sh   # BotFather 봇 발급 → .env 입력까지 단계별 안내
```

## ⑥ Claude Desktop 연동 (선택)

Claude Code만 쓰면 불필요. Desktop 앱에서도 지식 그래프 **관계 검색**을 쓰려면
`claude_desktop_config.json`(macOS: `~/Library/Application Support/Claude/`)에 추가:

```json
{
  "mcpServers": {
    "graphify": {
      "command": "<클론경로>/.venv/bin/python3",
      "args": ["-m", "graphify.serve", "<클론경로>/graphify-out/graph.json"]
    }
  }
}
```

- 사전 조건: ③ 설치 + `.venv/bin/pip install mcp` + 그래프 1회 생성(`/graphify-update`)
- stdio 방식이라 상시 서버 불필요 — Desktop이 필요할 때 자동으로 띄운다
- 그래프 갱신 후에는 Desktop 재시작 시점부터 반영

## ⑦ Obsidian 시각화 (선택)

`wiki/` 폴더를 Obsidian 볼트로 열면 위키링크·백링크·그래프 뷰를 쓸 수 있다.
볼트 설정(`.obsidian/`)은 템플릿에 포함되지 않으므로 각자 기본 설정으로 시작.

---

## 설치 후 첫 확인

1. Claude Code에서 이 폴더 열기 → `/status` (현황 요약이 나오면 커맨드 인식 OK)
2. `/add-link <아무 기사 URL>` → `inbox/`에 파일 생성 확인 (② 설치 확인)
3. inbox 파일 검토 → raw/ 이전 → `/compile` → `wiki/`에 첫 페이지 + `graphify-out/` 생성 확인 (③)
4. `/ask <방금 컴파일한 주제> 가 뭐야` → `[구조]` 경로 답변 확인

## 문제 해결

| 증상 | 원인·해결 |
|------|----------|
| 슬래시 커맨드가 안 보임 | 프로젝트 루트가 아닌 폴더를 열었음 — `.claude/commands/`가 있는 폴더에서 실행 |
| `/add-link` 본문 추출 실패 | ② 미설치 또는 `.venv` 비활성 — `bash scripts/setup.sh`로 점검 |
| `/compile`이 "그래프 갱신 실패" 경고 | ③ graphifyy 미설치 — 컴파일 자체는 정상, 그래프만 스킵됨 |
| 규모 임계치 알림이 안 뜸 | 정상 — wiki 300페이지/index 150줄 도달 전에는 침묵 |
