---
description: 완성 프로젝트 → 재사용 지식(lesson/playbook/asset/decision) 추출
argument-hint: "[프로젝트 raw 경로]"
allowed-tools: Read, Glob, Grep, Edit, Write, Bash
---

이 커맨드는 `_prompts/extract-reuse.md` 의 **얇은 래퍼**다. 실제 절차·금지사항·출력 포맷은 전부 그 프롬프트를 따른다. Claude Code 고유 문법을 이 절차에 주입하지 말 것 (모델 독립 원칙).

## 선행 로드 (반드시 순서 유지)

1. `AGENTS.md` 전체 (특히 §3 `reuse_type 필드`)
2. `_prompts/extract-reuse.md` 전체 — 이 파일의 `## 절차` 단계를 그대로 실행
3. `wiki/README.md` frontmatter 규칙

## 인자 처리

- `$ARGUMENTS` 에 완성 프로젝트 raw 경로(폴더 또는 파일들)가 주어지면 → 그 프로젝트를 대상으로 추출
- 비어 있으면 → 대상 프로젝트 경로를 **사용자에게 질문**

## 필수 준수

- **후보 도출 → 사용자 확정 → 컴파일** 순서. 확정 없이 페이지 대량 생성 금지
- 재사용 가치 없는 후보 제외 (YAGNI)
- 생성 페이지 frontmatter 에 `reuse_type`(lesson|playbook|asset|decision) **필수** + 영어 `description` 필수
- 본문은 자급자족적으로 (원프로젝트 없이 적용 가능)
- 도메인 모호 시 질문 · 민감정보 마스킹 · `raw/` 수정 금지 · `human-authored` 덮어쓰기 금지
- 생성 후 `wiki/_재사용-카탈로그.md` · `wiki/index.md` · `wiki/_changelog/YYYY-MM-DD.md` 갱신

## 보고

- 후보 목록(제목 | reuse_type | 한 줄) → 확정 요청
- 확정 후 요약 표: `raw 경로 | wiki 경로 | reuse_type`
