# compile-wiki — raw/ 변경분을 wiki/ 로 컴파일

> 이 프롬프트는 모델 독립이다. Claude/Gemini/GPT 어디서든 그대로 실행한다.

## 입력

1. `$KKH_RAW` (raw/) 의 최근 변경/신규 파일 목록
2. (선택) 특정 파일 경로가 지정되면 해당 파일만 처리
3. `$KKH_WIKI` (wiki/) 의 현재 상태 (덮어쓰기 안전성 확인용)
4. AGENTS.md (지시서) · wiki/README.md (frontmatter 규칙)

## 절차

### 1. 컨텍스트 로드
- AGENTS.md 전체 읽기
- wiki/README.md 프론트매터 규칙 확인
- 처리 대상 raw 파일 읽기 (텍스트 추출본 우선)

### 2. 도메인 분류
각 raw 파일에 대해:
- 건설·인테리어·공공조달·조직·계약 → `domain: business`
- 독서·취향·건강·재무·일기 → `domain: personal`
- 모호하면 **사용자에게 질문**. 임의 선택 금지.

### 3. 기존 wiki 페이지 매칭
- raw 내용의 핵심 주제 추출 (3~5개 키워드)
- `wiki/<domain>/` 내 관련 페이지 검색 (제목·aliases·tags)
- 매칭 결과:
  - 매칭 없음 → **신규 페이지 생성** (slug: 한국어 제목 기반, 공백은 `-`)
  - 매칭 1개 → 해당 페이지 **갱신 후보**
  - 매칭 복수 → 사용자에게 분기 의도 확인

### 4. source 필드 보호 (필수)
매칭된 페이지의 frontmatter `source` 확인:
- `human-authored` → **절대 덮어쓰지 않음.** 대신 `wiki/_changelog/YYYY-MM-DD.md`에 "추가 제안" 기록
- `mixed` → `<!-- human -->` ~ `<!-- /human -->` 구간 식별 후 **그 외 구간만** 갱신
- `llm-compiled` → 전체 갱신 가능

### 5. 컴파일 수행
각 대상 페이지에 대해:
- frontmatter:
  - `description` = 영어 1~2문장 LLM 힌트 (신규 페이지 **필수**, 내용이 크게 바뀌면 갱신)
  - `updated` = 오늘 날짜 (YYYY-MM-DD)
  - `compile_version` += 1
  - `model_used` = 현재 사용 모델 ID
  - `raw_refs` 에 소스 raw 파일 경로 추가 (중복 제거)
- 본문:
  - 제목·개요·핵심내용·참고 순
  - 관련 페이지가 있으면 Obsidian 위키링크 `[[페이지명]]` 추가
  - 민감정보(계약가·개인번호·비밀번호) 발견 시 **마스킹** + 본문에 `⚠️ 민감정보 마스킹됨` 표기

### 6. 링크 상호 갱신
- 신규 페이지가 기존 페이지에 등장할 개념을 다루면, 기존 페이지 `related` 업데이트 제안
- 역링크는 Obsidian이 자동 처리하므로 명시 불요
- **`wiki/index.md` 갱신**: 페이지를 신규 생성·삭제했으면 인덱스 카탈로그의 해당 도메인 그룹에 한 줄(`[[페이지]] — 한줄요약`)을 추가/제거하고 상단 "현황" 카운트 갱신

### 7. 변경 로그 작성
`wiki/_changelog/YYYY-MM-DD.md` 에 append:
```
## HH:MM 컴파일
- 신규: wiki/business/공공조달-적격심사.md
- 갱신: wiki/business/입찰.md (compile_version 2→3)
- 건너뜀: wiki/business/계약서작성법.md (source=human-authored)
- 사용자 확인 대기: <원인>
```

- 비자명한 결정·사고(중복 생성, 분류 번복, 누락 등)가 있었으면 **사고/원인/재발방지 3줄** 추가 (서사화 — `wiki/_changelog/README.md` 참조)

### 8. 지식 그래프 증분 갱신
wiki/ 페이지를 1개 이상 신규 생성·갱신했으면 graphify 증분 갱신을 이어서 실행한다:
- Claude Code: `/graphify-update` 절차 수행 (`.claude/commands/graphify-update.md`)
- 기타 모델/CLI: graphify `--update` 파이프라인을 wiki/ 대상으로 실행
- 캐시 덕에 이번 컴파일로 바뀐 파일만 재추출된다 (비용은 변경분만큼)
- **스킵 조건**: 이번 컴파일에서 wiki 변경이 0건(전부 건너뜀/확인 대기)이면 실행하지 않음
- 그래프 갱신 실패는 컴파일 실패가 아니다 — 경고만 남기고 9단계 보고에 포함

### 9. 사용자 보고
- 컴파일 대상 N개 중 M개 처리, K개는 사용자 확인 대기
- 요약 표 제공: raw 경로 → wiki 경로 → 동작 종류(신규/갱신/건너뜀)
- 갱신된 파일 목록 링크 제공
- 그래프 갱신 결과 1줄 (노드/엣지 수 또는 스킵/실패 사유)

## 출력

1. 변경된 `wiki/**/*.md` 파일 (각 frontmatter 규칙 준수)
2. `wiki/_changelog/YYYY-MM-DD.md` 신규 또는 append
3. `graphify-out/` 그래프 3종 갱신 (graph.html·graph.json·GRAPH_REPORT.md — wiki 변경 시)
4. 사용자에게 요약 보고 (markdown 표 형식)
5. 사용자 확인 대기 항목 목록 (있으면)

## 금지 사항

- **`wiki/**/*.md` 직접 편집** (이 절차를 거치지 않고 손으로 고치기) — AGENTS.md §0.1. 보강할 내용은 `inbox/` 초안 → 사용자 검증 → `raw/` 이전 → 재컴파일. 구조용 파일(README·index·_changelog·재사용 카탈로그) 갱신은 이 절차의 일부이므로 예외
- `raw/` 파일 수정·삭제
- `source: human-authored` 파일 덮어쓰기
- 도메인 판별을 임의 추정 (모호하면 질문)
- API 키·비밀번호 wiki 본문 저장
- 민감정보 마스킹 누락
- `_changelog/` 외 wiki 파일 대량 삭제

## 예외 처리

- raw 파일이 너무 커서 처리 불가 → 긴 컨텍스트 모델(Gemini)로 재실행 안내
- frontmatter 파싱 오류 → 해당 파일 건너뛰고 `/validate` 실행 권고
- 사용자 요청이 AGENTS.md 원칙과 충돌 → 요청 거부 + 이유 명시
