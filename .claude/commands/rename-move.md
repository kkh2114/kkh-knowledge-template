---
description: wiki 페이지 rename/move 및 위키링크 일괄 갱신
argument-hint: "<기존경로> <신규경로>"
allowed-tools: Read, Glob, Grep, Edit, Write, Bash
---

이 커맨드는 `_prompts/rename-move.md` 의 얇은 래퍼다. 링크 치환·aliases 갱신 규약은 그 프롬프트를 따른다.

## 인자 처리 (필수 2개)

- 첫 번째: 기존 경로 (예: `wiki/business/입찰.md`)
- 두 번째: 신규 경로 또는 신규 파일명
- 인자가 부족하면 **사용자에게 질문**, 진행 금지

## 절차 (요약)

1. 신규 경로에 기존 파일 존재 여부 확인 → 존재 시 **덮어쓰기 금지**, 사용자 재확인
2. `source: human-authored` 파일의 rename 은 사용자 명시 요청 시에만
3. `wiki/**/*.md` 전체 grep 으로 참조 검색:
   - `[[기존제목]]` 및 `[[기존제목|별칭]]`
   - 표준 마크다운 링크 `](./기존slug.md)` 포함
4. 일괄 치환 → 치환된 파일 목록 출력
5. aliases 에 **이전 제목 추가** (검색 경로 보존):
   ```yaml
   aliases: [이전제목]
   ```
6. 파일 이동: `git mv` 권장 (이력 보존)
7. 이동 후 해당 파일 frontmatter `updated` 오늘 날짜로 갱신
8. `_changelog/YYYY-MM-DD.md` 에 엔트리 append:
   ```
   ## HH:MM rename
   - wiki/.../old.md → wiki/.../new.md
   - aliases 보강: [old]
   - 링크 갱신: N개 파일
   ```

## 금지

- 외부 링크 (`[text](https://...)`) 변경
- 사용자 확인 없는 대량 rename
- human-authored 파일 aliases 임의 추가 (사용자 명시 요청 시에만)
