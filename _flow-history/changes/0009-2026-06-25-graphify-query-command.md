# 0009 graphify-query 커맨드 추가 — 그래프 지식 인출 통로

## 메타
- **번호**: 0009
- **일시**: 2026-06-25
- **변경자**: 김길호 (Claude Code 세션)
- **영향 범위**: minor (신규 커맨드 추가, 기존 흐름 비파괴)
- **이전 버전**: v8
- **새 버전**: v9

## 동기 (Why)

기존엔 그래프를 **만드는** 통로(`/graphify`, `/graphify-update`)만 있고,
만들어진 그래프에서 **꺼내는** 통로가 커맨드로 정비돼 있지 않았다.
위키 검색은 "문서를 꺼내는" 반면, 그래프는 "여러 페이지에 흩어진 관계를 엮어 꺼내는"
별도 인출 통로가 필요하다. 사용자가 위키 검색처럼 한 줄로 그래프에 질문할 수 있도록 정비.

## 변경 내용 (What)

### 수정/생성된 파일

| 파일 | 변경 요약 |
|------|----------|
| `_prompts/graphify-query.md` | **신규.** 정본 절차 — query/path/explain/suggest 모드, BFS/DFS, 출처 병기, 금지 규칙 |
| `.claude/commands/graphify-query.md` | **신규.** Claude 진입점(얇은 래퍼). graphify 스킬 호출 우선, 불가 시 프롬프트 직접 수행 |
| `CLAUDE.md` §2 | 슬래시 커맨드 인덱스 표에 `/graphify-query` 행 추가 |

### 변경 전 (v8)

- 그래프 인출: 전역 graphify 스킬의 `query`/`path`/`explain` 을 수동 호출하거나
  `graph.html`·`GRAPH_REPORT.md` 를 눈으로 보는 방법뿐. 프로젝트 커맨드 부재.

### 변경 후 (v9)

- `/graphify-query "<질문>"` (BFS) · `path "A" "B"` · `explain "노드"` · (무인자) suggest.
- 플래그 `--dfs`, `--budget N`.
- 다른 11개 커맨드와 동일한 "얇은 래퍼 → `_prompts/` 정본" 패턴.

## 기대 효과

- 그래프에 쌓인 관계 지식을 위키 검색과 동일한 한 줄 UX로 인출.
- 모델 독립 유지(절차는 `_prompts/`), 타 모델에서도 동일 동작.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 오래된 그래프로 답변 (그래프가 wiki보다 뒤처짐) | 선행 체크에서 생성일 비교 후 `/graphify-update` 권고 |
| INFERRED 관계를 사실로 오인 | 답변에 신뢰도 태그·출처 위키 페이지 병기, 단정 금지 (AGENTS.md §3) |

## 롤백 방법

- `_prompts/graphify-query.md`, `.claude/commands/graphify-query.md` 삭제
- `CLAUDE.md` §2 표에서 해당 행 제거

## 검증 방법

- `/graphify-query "..."` 실행 → graph.json 기반 답변 + 근거 경로·출처 출력 확인.
- 그래프 미존재 시 빌드 안내 메시지 출력 확인.

## 관련 자료

- 정본 절차: [`_prompts/graphify-query.md`](../../_prompts/graphify-query.md)
- 형제 커맨드: `_prompts/` (graphify-update 등), `.claude/commands/`
