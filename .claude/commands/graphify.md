---
description: Graphify 스킬 호출 (wiki 50+ 축적 후 관계 그래프 생성)
allowed-tools: Skill, Glob, Read
---

이 커맨드는 **`graphify` 스킬의 진입점**이다. Claude Code 외 모델에서는 해당 기능이 없으므로 수동 시각화 도구를 사용해야 한다 (AGENTS.md 원칙).

## 선행 체크 (필수)

1. `wiki/**/*.md` 파일 수를 세어 사용자에게 알림
2. **50개 미만**이면 경고:
   > "wiki 축적이 N개로 Graphify 도입 임계치(50)에 미달합니다. 시나리오 ③-B에 따라 더 축적 후 실행을 권장합니다. 그래도 진행할까요?"
   사용자가 진행 의사를 명확히 밝히기 전에는 스킬 호출 금지.
3. 50개 이상이면 바로 스킬 호출.

## 호출

`Skill` 툴로 `graphify` 스킬을 실행한다. 인자는 `$ARGUMENTS` 그대로 전달. 입력 소스는 기본적으로 `$KKH_WIKI` (wiki/ 전체) 로 고정.

## 저장

- 결과물은 `graph/` 디렉토리에 저장 (HTML + JSON + audit report)
- 생성 후 `_changelog/YYYY-MM-DD.md` 에 "graphify 실행" 엔트리 추가 제안

## 금지

- MCP 서버에 그래프 데이터 저장 (CLAUDE.md §4)
- wiki/ 파일 수정 (graphify 는 read-only 소스 분석)
