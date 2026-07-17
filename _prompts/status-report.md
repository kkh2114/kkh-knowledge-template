# status-report — 시스템 상태 요약

## 입력

- `$KKH_ROOT` 전체 (raw, wiki, graph, _changelog)
- git log (최근 7일)

## 절차

### 1. 폴더 통계
- `inbox/` : 다듬기 대기 중 파일 수 (편집 영역)
- `raw/` : 확정 파일 수, 최근 변경일 (compile 소스)
- `wiki/` : 총 파일 수, domain별 분포, source별 분포
- `wiki/_changelog/` : 최근 7일 엔트리 수
- `graph/` : 마지막 생성일 (있으면)

### 2. 최근 활동
- git log --since="7 days ago" --oneline
- 최근 컴파일 대상 raw 파일 목록
- 최근 생성·갱신된 wiki 페이지 목록

### 3. 건강도 체크
- `/validate` 지표 요약 (errors/warnings 수)
- `human-authored` 파일 비율 (시나리오 ⑤-B 공존 지표)
- `inbox/` 에 30일 이상 대기 중인 파일 (다듬기·raw 이전 지연 경고)
- `raw/inbox/` (legacy) 잔존 파일 — 새 흐름에선 사용 안 함, 정리 권고

### 4. 다음 행동 제안
- inbox 다듬기 완료 파일 → 사용자가 `raw/YYYY/MM/` 로 이전 권장
- 미컴파일 raw 개수에 따라 `/compile` 실행 권장
- wiki/ 파일 수가 50 접근 시 Graphify 도입 예고 (시나리오 ③-B)
- frontmatter 오류 있으면 `/validate` 실행 권고

## 출력 포맷

```
=== KKH-Knowledge Status (2026-04-23) ===

📁 inbox/     3 files   (다듬기 대기 — 편집 영역)
📁 raw/       29 files  (확정 — compile 소스)
📁 wiki/      47 files  (business: 31, personal: 16)
              source:  llm-compiled 38 / human-authored 6 / mixed 3
📁 _changelog 7 entries (last 7 days)
📁 graph/     비어있음  (wiki 50+ 축적 시 도입)

🔄 최근 활동 (7일)
- 3 inbox 신규 (다듬기 대기)
- 2 raw 신규 (compile 대기)
- 5 wiki 갱신 (compile_version↑)
- 2 human-authored 신규

⚠️ 경고
- inbox/20260401-....md : 22일 대기 중 (다듬기 → raw 이전 필요)
- /validate 경고 2건 (raw_refs 비어있음)

💡 권장 행동
- inbox 정리 → raw 이전 (3건)
- /compile 실행 (raw 신규 2건 처리)
- /validate 실행 (frontmatter 보강)
```

## 금지

- 민감 파일(`wiki/business/_sensitive.md` 규정) 본문 요약 노출
- 통계 수집 중 wiki 파일 수정
