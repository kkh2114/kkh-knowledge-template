# [0001] 초기 시스템 빌드 (v1)

## 메타
- **번호**: 0001
- **일시**: 2026-04-23
- **변경자**: 김길호 + harness-designer-workspace 스킬
- **영향 범위**: major (초기 구축)
- **이전 버전**: N/A
- **새 버전**: v1

## 동기 (Why)

Andrej Karpathy의 LLM Wiki 패턴(2026.04) 기반으로 개인 지식관리 시스템을 구축.
건설·인테리어·공공조달(업무 도메인) + 독서·취향·건강(개인 도메인)을 통합 관리.

핵심 요구사항:
- 모델 독립성 — Claude/Gemini/GPT 어느 것으로 교체해도 동작
- 3년+ 유지보수성 — raw/ + wiki/ 만으로 재시작 가능
- 사람+LLM 공존 — source 필드로 human-authored 보호

## 변경 내용 (What)

### 생성된 구조

| 파일/폴더 | 역할 |
|---|---|
| `AGENTS.md` | 모델 중립 공통 지시서 (최우선) |
| `CLAUDE.md` | Claude Code 전용 부록 |
| `raw/` | 원본 파일 보관소 (수정 금지) |
| `wiki/` | LLM 컴파일 결과 + 사람 작성분 (Obsidian 볼트) |
| `graph/` | Graphify 관계 데이터 |
| `_prompts/compile-wiki.md` | raw→wiki 컴파일 알고리즘 (모델 독립) |
| `_prompts/validate-frontmatter.md` | frontmatter 스키마 검증 |
| `_prompts/add-youtube-analyze.md` | YouTube 자막 → wiki 분석 |
| `_prompts/status-report.md` | 현황 요약 |
| `_prompts/new-topic.md` | 신규 wiki 페이지 생성 |
| `_prompts/rename-move.md` | wiki 페이지 이동 + 위키링크 갱신 |
| `_prompts/collect-links-from-obsidian.md` | Obsidian 링크 → raw/inbox/ 수집 |
| `scripts/add-youtube.sh` | YouTube URL → raw/inbox/ (3단계 자막 fallback) |
| `scripts/add-link.sh` | 웹 URL → raw/inbox/ (본문 추출) |
| `scripts/watch.sh` | fswatch → 컴파일 알림 (30초 디바운스) |
| `scripts/validate_frontmatter.py` | frontmatter 자동 검증 |
| `scripts/telegram_bot.py` | 원격 수집 봇 (Telegram → raw/inbox/) |
| `.claude/commands/*.md` | 슬래시 커맨드 10개 래퍼 |

### 슬래시 커맨드 (초기 10개)

`/compile`, `/validate`, `/add-youtube`, `/add-link`, `/graphify`,
`/graphify-update`, `/collect-links`, `/status`, `/new-topic`, `/rename-move`

### 설계 근거

- **파이프라인**: raw/inbox/ → /compile → wiki/ → /graphify → graph/
- **자동 트리거**: YouTube URL 단독 입력 → add-youtube 즉시 실행
- **frontmatter 표준**: title, source, domain, tags, created, updated 필수
- **source 필드**: llm-compiled(덮어쓰기 가능) / human-authored(절대 금지) / mixed(구간 보존)

## 기대 효과

- raw 파일이 쌓이면 /compile 한 번으로 wiki에 반영
- Obsidian으로 wiki 탐색 + Smart Connections 의미 검색
- /graphify로 지식 관계 시각화 (50개 이상 축적 후)

## 롤백 방법

- 이 버전 이전 상태: 없음 (초기 빌드)

## 검증 방법

- `bash scripts/validate_frontmatter.py` → 0 errors
- `/add-youtube <URL>` → raw/inbox/ 저장 + wiki 컴파일 완료
- `/compile` → 대상 파일 목록 제시 후 변환 완료

## 관련 자료

- 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
- 변경 추적 프로토콜: [_prompts/flow-change-protocol.md](../../_prompts/flow-change-protocol.md)
