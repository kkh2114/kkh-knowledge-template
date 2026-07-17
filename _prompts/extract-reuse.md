# extract-reuse — 완성 프로젝트 → 재사용 지식 추출

> 이 프롬프트는 모델 독립이다. Claude/Gemini/GPT 어디서든 그대로 실행한다.
> 완성된 프로젝트의 raw 자료에서 **재사용 가능한 알맹이**를 뽑아, `reuse_type` 이 붙은 wiki 페이지로 컴파일한다.
> 일반 컴파일(`compile-wiki.md`)이 "주제별 지식 페이지"를 만든다면, 이 프롬프트는 "다음 업무에 또 쓸 지식"을 만든다.

## 입력

1. 대상 **완성 프로젝트**의 raw 경로 (예: `$KKH_RAW/<YYYY>/<MM>/<프로젝트>` · `$KKH_RAW/<프로젝트>` · `$KKH_RAW/inbox/<프로젝트>`(legacy) 또는 지정 파일들)
2. `$KKH_WIKI` (wiki/) 현재 상태 (중복·덮어쓰기 안전성 확인용)
3. AGENTS.md (지시서) · wiki/README.md (frontmatter 규칙)

## 절차

### 1. 컨텍스트 로드
- AGENTS.md 전체 읽기 (특히 §3 frontmatter, `reuse_type` 필드 정의)
- 대상 프로젝트 raw 파일 읽기 (텍스트 추출본 우선)

### 2. 도메인 분류
- 건설·인테리어·공공조달·조직·계약 → `domain: business`
- 독서·취향·건강·재무 → `domain: personal`
- 모호하면 **사용자에게 질문**. 임의 선택 금지.

### 3. 후보 도출 (4종) — 노트를 바로 만들지 말 것
프로젝트를 읽고 아래 4종 후보를 분류해 **목록만** 제시한다:
- **lesson** — 무엇이 통했고 무엇이 실패했나
- **playbook** — 다시 쓸 절차·체크리스트
- **asset** — 그대로 복사 가능한 완성물(템플릿·프롬프트·코드·문서)
- **decision** — 왜 그렇게 정했나 (맥락→후보→선택→트레이드오프)

각 후보에 "다음 업무에 실제로 쓰일까?"를 자문해 **재사용 가치 낮은 건 제외**한다(YAGNI). 해석이 갈리면 사용자에게 질문.

### 4. 사용자 확정
후보 목록(제목 + 한 줄 + reuse_type)을 제시하고 **어떤 것을 컴파일할지 확정**받는다. 확정 전 페이지 생성 금지.

### 5. 컴파일
확정된 각 후보를 wiki 페이지로 생성한다. 경로 `wiki/<domain>/<slug>.md`.
- frontmatter (AGENTS.md §3 준수):
  - `reuse_type` = lesson | playbook | asset | decision (**필수**)
  - `description` = 영어 1~2문장 (무엇을 담았나 + 언제 참조하나) **필수**
  - `source: llm-compiled` · `domain` · `created`/`updated`(오늘) · `model_used`
  - `raw_refs` 에 출처 프로젝트 raw 경로
- 본문은 **자급자족적**으로 (원프로젝트 raw 없이 읽고 적용 가능하게):
  - lesson: 상황 → 한 일/결과 → 일반화 교훈 → 적용 범위
  - playbook: 언제 쓰나 → 번호 단계(각 완료 기준) → 주의점
  - asset: 언제·어떻게 쓰나 → 복사 가능한 본문(코드블록) → 변형 팁
  - decision: 맥락 → 후보 → 선택과 이유 → 트레이드오프 → 다음 적용법
- 민감정보(계약가·개인번호·API키) 발견 시 **마스킹** + `⚠️ 민감정보 마스킹됨`.
- 관련 페이지에 Obsidian 위키링크 `[[..]]` 상호 연결.

### 6. 카탈로그·로그 갱신
- `wiki/_재사용-카탈로그.md` 의 해당 reuse_type 섹션에 `[[페이지]] — 한줄요약` 추가.
- `wiki/index.md` 에도 신규 페이지를 해당 domain 그룹에 추가 (일반 인덱스 규칙).
- `wiki/_changelog/YYYY-MM-DD.md` 에 신규/갱신 항목 append.

## 출력

1. (4단계) 후보 목록 + 사용자 확정 요청
2. (확정 후) 생성된 `wiki/**/*.md` 페이지 (reuse_type 포함)
3. `wiki/_재사용-카탈로그.md` · `wiki/index.md` · `wiki/_changelog/YYYY-MM-DD.md` 갱신
4. 요약 표: raw 경로 → wiki 경로 → reuse_type

## 금지 사항

- `raw/` 파일 수정·삭제
- `source: human-authored` 페이지 덮어쓰기
- 도메인 임의 추정 (모호하면 질문)
- 후보 확정 없이 페이지 대량 생성
- 재사용 가치 없는데 페이지 생성 (YAGNI)
- API 키·민감정보 wiki 저장

## 예외 처리

- 완성 프로젝트가 아니라 단편 자료면 → 일반 `compile-wiki.md` 로 안내
- raw 가 너무 크면 → 긴 컨텍스트 모델(Gemini)로 재실행 안내
