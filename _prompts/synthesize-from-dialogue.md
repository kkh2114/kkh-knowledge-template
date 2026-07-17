# synthesize-from-dialogue — 대화 답변 → 격리 합성 지식

> 이 프롬프트는 모델 독립이다. Claude/Gemini/GPT 어디서든 그대로 실행한다.
> AI 대화로 여러 지식을 연결해 만든 답변을, **원본을 오염시키지 않고** 별도 격리 노트(`source: llm-synthesized`)로 저장한다.
> 일반 컴파일(`compile-wiki.md`)이 raw→정규 지식을 만든다면, 이 프롬프트는 대화 답변→**검증 전 격리 합성 지식**을 만든다.

## 입력

1. 지식화할 **대화 답변** (또는 그 요지)
2. 그 답변의 **근거가 된 노트/출처** 목록 (wiki 페이지·raw·외부 URL)
3. AGENTS.md (특히 §3 "합성 지식 격리·비순환") · wiki/README.md

## 절차

### 1. 컨텍스트 로드
- AGENTS.md §3 "합성 지식 격리·비순환" 규칙 숙지
- 답변이 인용·연결한 근거 노트들을 실제로 읽어 확인

### 2. 근거 추적 (필수)
- 답변의 각 핵심 주장이 **어느 근거에서 나왔는지** 매핑한다.
- 근거가 없는 주장(= AI 추론만으로 생성)은 별도 표시하고, 사실로 단정하지 않는다.
- 근거를 못 찾는 주장이 핵심이면 → 사용자에게 알리고 합성 보류 또는 근거 보강 요청.

### 3. 합성 노트 작성 (격리 구역에만)
- 경로: **`wiki/_synthesis/<slug>.md`** (정규 wiki/business·personal 에 직접 쓰지 않는다)
- frontmatter:
  - `source: llm-synthesized` (필수)
  - `derived_from:` 에 근거 노트/출처 위키링크 **전부** 나열 (필수)
  - `verified: false` (기본)
  - `confidence: low|medium|high`
  - `title` · `description`(영어) · `domain` · `created`/`updated`(오늘) · `model_used`
- 본문 최상단에 배너: `> ⚠️ AI 합성 — 검증 전. 사실 주장은 derived_from 원본으로 확인할 것.`
- 본문 구성: 합성 요지 → 근거별 출처 표기(주장: 근거 노트) → 불확실/추론 구간 명시 → 열린 질문.

### 4. 비순환·불가침 준수
- **다른 `llm-synthesized` 노트를 1차 근거로 인용하지 않는다** (순환 오염 차단). 근거는 원본(`llm-compiled`/`human-authored`)으로.
- `human-authored`·`llm-compiled` 원본 파일을 **수정·덮어쓰지 않는다.**

### 5. 카탈로그·로그
- `wiki/_synthesis/README.md` 목록에 `[[노트]] — 한줄 + (verified 상태)` 추가
- `wiki/_changelog/YYYY-MM-DD.md` 에 신규 합성 노트 기록

### 6. 승격 안내 (자동 승격 금지)
- 합성 노트는 **자동으로 정규 지식이 되지 않는다.**
- 사용자가 검증하면: `verified: true` 로 변경 → 정규 지식으로 쓸 경우 `wiki/<domain>/` 로 이동 + `source` 를 `human-authored`(또는 `mixed`)로 상향 + `derived_from` 유지(추적성).

## 출력

1. `wiki/_synthesis/<slug>.md` (llm-synthesized, derived_from, verified:false, 경고 배너)
2. `wiki/_synthesis/README.md` · `wiki/_changelog/YYYY-MM-DD.md` 갱신
3. 사용자 보고: 합성 요지 · 근거 매핑 표(주장→근거) · 근거 없는 추론 항목 · 승격 방법 안내

## 금지 사항

- 정규 wiki(business/personal)에 `llm-synthesized` 직접 저장
- `derived_from` 없이 합성 노트 생성
- 다른 합성 노트를 1차 근거로 사용 (비순환 위반)
- 원본(`human-authored`/`llm-compiled`) 덮어쓰기
- 검증 전 노트를 사실로 단정하거나 자동 승격
- 모든 대화 답변을 무차별 노트화 (YAGNI — 재사용 가치 있는 것만)

## 예외 처리

- 근거가 외부 URL뿐이고 raw에 없으면 → 먼저 `inbox/` 수집(`/add-link`) 권고 후 합성
- 답변이 단일 원본의 단순 요약이면 → 합성이 아니라 일반 `compile-wiki.md` 로 안내
