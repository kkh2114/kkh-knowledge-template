---
description: 지식 그래프에 질문 → 관계 기반 답변 (query/path/explain)
allowed-tools: Skill, Bash, Read
---

# /graphify-query

`graphify-out/graph.json`(사본 `graph/`)에서 **관계를 엮어** 질문에 답한다.
위키 검색이 "문서를 꺼내는" 것이라면, 이 커맨드는 "여러 페이지에 흩어진 조각을 연결해 꺼낸다".

절차·금지·출력 포맷의 정본은 → [`_prompts/graphify-query.md`](../../_prompts/graphify-query.md)

## 실행 방식 (우선순위)

1. **graphify 스킬 우선** — 전역 `graphify` 스킬의 query/path/explain 흐름을 호출:
   - 질문형: `Skill` 툴로 `graphify` 실행, args = `query "$ARGUMENTS"`
   - 경로형: args = `path "개념A" "개념B"`
   - 설명형: args = `explain "노드명"`
2. 스킬 사용 불가(타 모델)·세밀 제어 필요 시 → `_prompts/graphify-query.md` 절차를 직접 수행
   (`graph.json` 로드 → 시작노드 탐색 → BFS/DFS → 그래프 내용만으로 답변 + 출처 병기)

## 선행 체크 (필수)

1. `graphify-out/graph.json` 존재 확인. 없으면 중단:
   > "그래프가 없습니다. 먼저 `/graphify` 또는 `/graphify-update` 로 빌드하세요."
2. 인자 없으면 → suggest 모드 (리포트의 추천 질문 제시 후 선택 대기).

## 금지

- 그래프에 없는 사실 지어내기 금지 (모르면 "그래프에 없음")
- `wiki/`·`graph.json` 수정 금지 (read-only 인출)
- `INFERRED` 관계를 검증된 사실처럼 단정 금지 (AGENTS.md §3 합성 지식 격리)
- MCP 서버에 그래프·답변 저장 금지 (CLAUDE.md §4)
