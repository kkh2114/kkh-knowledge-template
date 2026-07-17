---
description: 최근 활동·컴파일 현황·건강도 요약
allowed-tools: Read, Glob, Grep, Bash
---

이 커맨드는 `_prompts/status-report.md` 의 얇은 래퍼다. 통계 항목·출력 포맷은 그 프롬프트를 따른다.

## 수집 대상

- `inbox/` : 다듬기 대기 중 파일 수 (편집 영역)
- `raw/` : 확정 파일 수, 최근 변경일 (compile 소스)
- `wiki/` : 총 파일 수, domain별(business/personal) 분포, source별(llm-compiled/human-authored/mixed) 분포
- `wiki/_changelog/` : 최근 7일 엔트리 수
- `graph/` : 마지막 생성일 (없으면 "비어있음")
- `git log --since="7 days ago" --oneline`

## 건강도 체크

- `inbox/` 에 30일 이상 대기 중인 파일 (다듬기 지연 경고 — raw/ 이전 필요)
- `raw/inbox/` (legacy) 잔존 파일 — 새 흐름에서는 더 이상 사용 안 함, 정리 권고
- `/validate` 를 실제로 실행해 errors/warnings 수 집계 (스크립트 호출: `.venv/bin/python scripts/validate_frontmatter.py` 가능한 경우)
- `human-authored` 비율 (시나리오 ⑤-B 공존 지표)

## 다음 행동 제안

- inbox 다듬기 완료분 → `raw/` 로 이전 권장
- 미컴파일 raw 개수 → `/compile` 권장
- wiki 파일 수 45+ → Graphify 도입 임박 예고
- validate 오류 있음 → `/validate` 권장

## 출력

`_prompts/status-report.md` 의 `=== KKH-Knowledge Status (YYYY-MM-DD) ===` 포맷 그대로. 기호 (📁 🔄 ⚠️ 💡) 유지.

## 금지

- 통계 수집 중 wiki 파일 **수정 금지** (read-only)
- 민감 파일 본문 요약 노출 금지
