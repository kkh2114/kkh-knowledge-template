# Flow Change Protocol — 플로우 변경 추적 프로토콜

## 목적

KKH-Knowledge 시스템의 워크플로우 관련 파일이 변경될 때 **변경의 이유·범위·이전 상태·복구 경로**를 기록하여 다음 용도로 활용한다:

- **프로젝트 개선 이력 추적** — 시스템이 어떻게 진화했는지 회고
- **향후 유사 프로젝트 참고** — 다른 지식관리 시스템 설계 시 재활용
- **롤백 추적** — 이전 버전으로 되돌릴 때 근거 확보

> ※ 새 세션마다 읽을 필요 없다. 플로우 수정·롤백·이식할 때만 참조한다.

---

## 기록 트리거

**"주요 운영 시스템의 변화"만** 기록한다.

### 기록 대상 (운영 변경)

| 범주 | 기록 필요 예 |
|------|------------|
| Claude 지시서 변경 | `CLAUDE.md` 핵심 원칙·자동 트리거·섹션 추가/삭제 |
| 모델 공통 지시서 변경 | `AGENTS.md` 핵심 원칙·평가 기준·섹션 구조 변경 |
| 컴파일 알고리즘 변경 | `_prompts/compile-wiki.md` 절차·금지사항·frontmatter 규칙 변경 |
| 분석 프롬프트 변경 | `_prompts/add-youtube-analyze.md` 분석 기준·출력 형식 변경 |
| 기타 템플릿 변경 | `_prompts/*.md` 규칙·절차 추가/삭제 (문구 정정 제외) |
| 스크립트 흐름 변경 | `scripts/*.sh`, `scripts/*.py` 핵심 로직 변경·엔드포인트 교체 |
| 커맨드 흐름 변경 | `.claude/commands/*.md` 절차 추가·순서 변경·트리거 변경 |

### 기록 불필요

- 문구 정정·오타·포맷팅
- 주석·설명 추가 (규칙은 동일)
- 스크립트 내부 로깅·에러 메시지 개선
- `_flow-history/` 자체의 메타 문구 정정

### 추적 대상 아님 (카테고리 자체 제외)

- 운영 산출물: `wiki/` 페이지, `graph/` 파일
- 수집 입력물: `inbox/` 파일 (편집 가능 staging — 다듬어 `raw/` 로 이전)
- Graphify 실행 결과: `graphify-out/`
- `.env`, `.gitignore` 등 환경 설정

---

## 필수 절차 (기록 대상일 때)

### 1. 사전 판단

- **해당 없음** (문구·포맷): 기록 없이 수정
- **해당 — major** (규칙·흐름 변경): 변경 레코드 + CHANGELOG 엔트리
- **해당 — breaking** (하위 호환 깨짐): 변경 레코드 + 이전 버전 레거시 보존 + snapshot 문서 + CHANGELOG 엔트리

### 2. 변경 레코드 작성

`_flow-history/changes/NNNN-YYYY-MM-DD-slug.md` 신규 파일.
- NNNN = 기존 최고 번호 + 1 (4자리 0 패딩)
- 템플릿: [`_flow-history/changes/TEMPLATE.md`](../_flow-history/changes/TEMPLATE.md)

### 3. CHANGELOG.md 업데이트

`_flow-history/CHANGELOG.md` 최상단에 한 줄 추가.

### 4. Breaking 변경 시 레거시 보존

- 이전 상태를 `_flow-history/legacy/v[N-1]-system/`에 복사
- 관련 커맨드는 `.claude/commands/legacy/`로 이동
- `_flow-history/snapshots/v[N-1].md` / `v[N].md` 문서 작성

### 5. 버전 인덱스 업데이트

`_flow-history/CHANGELOG.md` 하단 "버전 인덱스" 표에 새 버전 행 추가.

---

## 구별 기준 (판단이 모호할 때)

> **"이 변경이 없었더라면 다음에 실행하는 결과가 달라지는가?"**
> - 달라진다 → 시스템 변경 → **기록 대상**
> - 달라지지 않는다 → 산출물 또는 문구 → 기록 불필요

---

## 위반 시 대응

| 위반 | 대응 |
|------|------|
| 운영 변경인데 레코드 없음 | 변경 롤백 또는 즉시 레코드 생성 |
| Breaking 변경인데 레거시 없음 | 컨텍스트로 즉시 복원 후 사용자 보고 |

## 예외

- **컨텍스트 손실로 이전 버전 복구 불가**: 사용자 보고 → 승인 후 재구성 또는 포기
- **긴급 수정**: CHANGELOG 한 줄만 먼저, 상세는 24시간 내 작성

---

- **정본 위키 진입점**: [_flow-history/README.md](../_flow-history/README.md)
