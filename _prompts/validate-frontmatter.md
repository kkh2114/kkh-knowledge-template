# validate-frontmatter — wiki frontmatter 스키마 검증

> 모델 독립. 또한 Python 스크립트(`.venv/bin/python`)로도 동일 검증 가능.

## 입력

- `$KKH_WIKI` (wiki/) 내 모든 `.md` 파일
- (선택) 특정 경로만 검증

## 절차

### 1. 필수 필드 확인
> **구조용 파일 예외**: `wiki/index.md` · `**/README.md` · `wiki/_changelog/*` 는 콘텐츠 페이지가 아니므로 아래 스키마 검사에서 제외 (검사 대상은 `business/`·`personal/` 의 콘텐츠 페이지).

각 콘텐츠 `wiki/**/*.md` 파일 frontmatter에 다음 필드가 존재하는지:
- `title` (string, 비어있지 않음)
- `description` (string) — `source: llm-compiled`·`mixed` 이면 **필수(없으면 오류)**, `human-authored` 이면 없어도 **경고만**. 영어 1~2문장 권장
- `source` (enum: `llm-compiled` | `human-authored` | `mixed`)
- `domain` (enum: `business` | `personal`)
- `created` (YYYY-MM-DD)
- `updated` (YYYY-MM-DD)

### 2. 선택 필드 타입 검증
- `tags` : list of string
- `aliases` : list of string
- `raw_refs` : list of string (경로 형식)
- `related` : list of string
- `model_used` : string
- `compile_version` : integer >= 1
- `reuse_type` : enum `lesson | playbook | asset | decision`
- **외부 콘텐츠 평탄 필드** (2026-06-05): `category`(string) · `channel`(string) · `url`(string, http(s) 시작) · `upload_date`(YYYY-MM-DD) · `duration`(string). 종전의 중첩 `youtube:` block이 발견되면 **경고**(0006에서 평탄 필드로 마이그레이션 완료)

### 3. 경로 규칙
- `source: llm-compiled` 또는 `source: mixed` 이면서 `raw_refs` 비어있음 → 경고 (출처 불명)
- `domain: business` 이면서 `wiki/personal/` 경로에 위치 → 경로·도메인 불일치 오류
- 반대 케이스 동일 체크

### 4. 날짜 검증
- `updated >= created`
- `created`, `updated` 가 ISO 8601 YYYY-MM-DD 형식

### 5. 민감정보 스캔 (간이)
- 본문에 정규식 매칭:
  - 주민번호 패턴 `\d{6}-\d{7}`
  - 사업자번호 패턴 `\d{3}-\d{2}-\d{5}`
  - 키 패턴 `sk-[A-Za-z0-9]{20,}`
- 매칭 시 **경고 + 파일 경로 보고**. 자동 수정 금지.

### 6. index.md 교차 점검 (2026-05-24 추가)
`wiki/index.md` 카탈로그 ↔ 실제 `business/`·`personal/` 콘텐츠 파일을 양방향 대조:
- **인덱스 누락** (실파일 O / index X) → 경고: "index.md 에 미등재 — 카탈로그에 추가 필요"
- **유령 항목** (index O / 실파일 X) → 경고: "index.md stale — 삭제·이동된 페이지가 카탈로그에 잔존"
- 상단 "현황" 카운트가 실제 콘텐츠 파일 수와 일치하는지 확인 → 불일치 시 경고
- human-authored 참조 문서(`_*`)도 index 등재 여부 확인 (등재 권장, 수정은 안 함)

> 교차 점검은 **경고만** 낸다 (index 자동 수정 금지). 사용자가 `/compile` 또는 수동으로 카탈로그 갱신.

## 출력

### 리포트 형식

```
=== Frontmatter Validation Report ===
검사 대상: 73개 파일
통과: 69개
실패: 4개
경고: 7개

[ERRORS]
- wiki/business/공공조달-적격심사.md
  - source 필드 누락
- wiki/personal/독서노트-2026.md
  - domain 값 "work" 은 허용되지 않음 (business|personal 중 선택)

[WARNINGS]
- wiki/business/입찰.md
  - raw_refs 비어있음 (source=llm-compiled)
- wiki/personal/건강.md
  - 주민번호 패턴 감지 (라인 42)
- wiki/index.md
  - 교차 점검: wiki/personal/새페이지.md 가 카탈로그에 미등재

[요약]
민감정보 감지: 1건 → 사용자 수동 확인 필요
```

### Python 스크립트 대안

동일 검증을 Python으로 실행:
```bash
.venv/bin/python scripts/validate_frontmatter.py
```
> 스크립트는 Step 6 후반부에서 생성.

## 금지 사항

- frontmatter 자동 수정 (반드시 사용자 검토 후 수동 수정)
- 민감정보 자동 삭제·마스킹
- human-authored 파일 frontmatter 경고 시 자동 정정
