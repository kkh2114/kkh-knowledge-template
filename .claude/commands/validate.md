---
description: wiki/ frontmatter 스키마 검증 (선택: 특정 경로만)
argument-hint: "[wiki_path]"
allowed-tools: Read, Glob, Grep, Bash
---

이 커맨드는 `_prompts/validate-frontmatter.md` 의 얇은 래퍼다. 검증 규칙·리포트 형식은 그 프롬프트를 따른다.

## 실행 방식 (우선순위)

1. **Python 스크립트 우선** — `scripts/validate_frontmatter.py` 가 존재하면 그걸로 실행:
   ```bash
   .venv/bin/python scripts/validate_frontmatter.py $ARGUMENTS
   ```
   (venv 없으면 시스템 python3 로 fallback)
2. 스크립트 실행 불가·결과 해석 필요 시 → `_prompts/validate-frontmatter.md` 의 LLM 절차 수동 실행

## 인자 처리

- `$ARGUMENTS` 비어있음 → `wiki/**/*.md` 전체 검사
- 경로 주어짐 → 해당 경로만

## 검증 항목 (요약, 상세는 프롬프트 참조)

- 필수 필드: `title`, `source`, `domain`, `created`, `updated`
- `source ∈ {llm-compiled, human-authored, mixed}`
- `domain ∈ {business, personal}` + 경로 일치
- `updated >= created`, ISO 8601
- 민감정보 정규식 스캔 (주민번호·사업자번호·API키)

## 금지

- **frontmatter 자동 수정 금지** — 반드시 리포트만 출력하고 사용자가 수동 수정
- 민감정보 자동 삭제·마스킹 금지
- human-authored 파일 경고에 대한 자동 정정 금지

## 출력

`_prompts/validate-frontmatter.md` 의 `=== Frontmatter Validation Report ===` 포맷 그대로.
