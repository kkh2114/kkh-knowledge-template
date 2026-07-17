---
description: Obsidian 메모의 외부 링크를 inbox/ 로 수집 (drop-only)
argument-hint: "[days]"
allowed-tools: Read, Glob, Grep, Bash, WebFetch
---

이 커맨드는 `_prompts/collect-links-from-obsidian.md` 의 얇은 래퍼다. 수집 대상·본문 추출·저장 규약은 그 프롬프트를 따른다. 시나리오 ⑦-B: **자동 감지 비활성**, 수동 트리거 전용.

## 인자 처리

- `$ARGUMENTS` 비어있음 → 최근 **7일**간 `updated` 된 wiki 파일
- 숫자 N 이 주어지면 → 최근 **N일**
- 경로가 주어지면 → 해당 파일만 스캔

## 절차 (요약)

1. `wiki/**/*.md` 에서 대상 파일 선정 (frontmatter `updated` 기준)
2. 본문에서 `[text](https?://...)` 외부 링크 추출, `[[...]]` 위키링크 제외
3. 이미 `inbox/` 또는 `raw/inbox/`(legacy) 에 존재하는 URL 중복 제거
4. **사용자에게 URL 목록을 먼저 제시**하고 체크박스 형식으로 수집 대상 선택받기
5. 선택된 URL만 `WebFetch` 또는 `scripts/add-link.sh` 활용해 `inbox/YYYYMMDD-<slug>.md` 로 저장
6. 저장 파일 frontmatter: `source_url`, `source_date`, `ingested_at`, `original_format`, `referenced_in`
7. 보고: 추출 URL 수, 수집 수, 건너뜀 수(이유 포함)

## 금지

- 사용자 선택 없는 일괄 수집
- 로그인 필요 페이지·유료 콘텐츠 자동 우회
- 수집 본문을 wiki/ 에 즉시 반영 (반드시 별도 `/compile` 단계)
- robots.txt 위반 수집

## 기존 스크립트 연계

`scripts/add-link.sh <url>` 가 이미 존재 → 단일 URL이면 이걸 직접 호출해 재활용 가능.
