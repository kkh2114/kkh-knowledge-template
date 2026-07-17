---
description: raw/ 변경분을 wiki/ 로 컴파일 (선택: 특정 파일만)
argument-hint: "[raw_path]"
allowed-tools: Read, Glob, Grep, Edit, Write, Bash
---

이 커맨드는 `_prompts/compile-wiki.md` 의 **얇은 래퍼**다. 실제 절차·금지사항·출력 포맷은 전부 그 프롬프트를 따른다. Claude Code 고유 문법을 이 절차에 주입하지 말 것 (모델 독립 원칙).

## 선행 로드 (반드시 순서 유지)

1. `AGENTS.md` 전체
2. `_prompts/compile-wiki.md` 전체 — 이 파일의 `## 절차` 단계를 그대로 실행
3. `wiki/README.md` frontmatter 규칙

## 인자 처리

- `$ARGUMENTS` 가 비어있으면 → `raw/` 전체 중 최근 변경/신규 파일(git status 기준)을 컴파일 대상으로 삼음. **`inbox/` 는 컴파일 소스 아님** (사용자가 다듬어 `raw/` 로 이전한 파일만 대상)
- `$ARGUMENTS` 에 경로가 주어지면 → **그 파일 하나만** 컴파일 (`_prompts/compile-wiki.md` 의 "## 입력" §2 케이스)

## 필수 준수

- `source: human-authored` 페이지 덮어쓰기 절대 금지 → `wiki/_changelog/YYYY-MM-DD.md` 에 "추가 제안"으로만 기록
- `source: mixed` 페이지는 `<!-- human -->` ~ `<!-- /human -->` 구간 보존
- 도메인(business/personal) 모호 시 **사용자에게 질문**. 임의 선택 금지
- 민감정보(계약가·주민번호·API키) 탐지 시 마스킹 + `⚠️ 민감정보 마스킹됨` 표기
- `raw/` 파일 수정·삭제 금지
- 컴파일 후 `_changelog/YYYY-MM-DD.md` 에 신규/갱신/건너뜀 항목 append

## 보고

- markdown 표 형식: `raw 경로 | wiki 경로 | 동작(신규/갱신/건너뜀)`
- 사용자 확인 대기 항목 별도 목록

시작 전 대상 파일 목록을 먼저 제시하고 진행 여부를 확인하라 (raw 파일이 10개 이상이면 특히).
