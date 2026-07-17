---
description: raw 없이 직접 새 wiki 페이지 생성
argument-hint: "<주제> [domain]"
allowed-tools: Read, Glob, Grep, Write, Edit, Bash
---

이 커맨드는 `_prompts/new-topic.md` 의 얇은 래퍼다. 절차·frontmatter 스켈레톤은 그 프롬프트를 따른다.

## 인자 처리

- `$ARGUMENTS` 첫 토큰 = 주제 (한국어 제목 후보)
- 두 번째 토큰이 `business` 또는 `personal` → 도메인으로 사용
- 도메인이 불명확하면 **사용자에게 질문**, 임의 추정 금지

## 절차 (요약)

1. `wiki/<domain>/` 내 동일·유사 제목 검색 → 중복이면 병합/별도 생성/취소 선택받기
2. slug = 한국어 제목 (공백 → `-`), 파일명: `wiki/<domain>/<slug>.md`
3. frontmatter 초기값 작성 (`_prompts/new-topic.md` §3 참조):
   - `source: llm-compiled` (기본) — 사용자가 직접 쓸 예정이라고 명시하면 `human-authored`
   - `created`, `updated` = 오늘
   - `compile_version: 1`
   - `model_used`: 현재 사용 모델 ID (예: `claude-opus-4-7`)
4. 본문 스켈레톤: `# 제목` → `## 개요` → `## 핵심 내용` → `## 관련 개념` → `## 참고`
5. 관련 페이지 `related` 필드 제안 + 상호링크 제안
6. `wiki/_changelog/YYYY-MM-DD.md` 에 "신규: wiki/..." append

## 금지

- 사용자 확인 없는 중복 생성
- `source: human-authored` 를 LLM이 임의로 설정 (사용자 명시 요청 시에만)
