# AGENTS.md — KKH-Knowledge 시스템 공통 지시서

> 이 문서는 **모델 중립적(model-agnostic)** 이다. Claude Code · Gemini CLI · OpenAI Codex · Cursor · 기타 모든 코딩/문서 에이전트가 이 문서를 최우선 지시서로 읽는다. Claude 전용 보강 지시는 `CLAUDE.md`에 있으며, `AGENTS.md`를 대체하지 않고 **확장**한다.

---

## 0. 한 줄 정체성

**운영자 개인 지식관리 시스템 (KKH-Knowledge 템플릿).** Andrej Karpathy의 LLM Wiki 패턴(2026.04) 기반. raw 입력을 LLM이 컴파일해 wiki로 생성하고, 사람과 LLM이 공존하며, 3년 후에도 동작하도록 포맷·도구·모델 독립성을 지킨다.

---

## Essential (Post-Compact)

> 컨텍스트가 압축되어도 반드시 유지해야 할 핵심 규칙. 이것만 남아도 시스템이 안전하게 동작한다. (상세는 아래 각 절)
>
> 0. **raw 가 근본 지식 — wiki 직접 수정 금지** ⭐ — `wiki/` 는 손으로 쓰는 문서가 아니라 **`raw/` 에서 컴파일된 산출물**이다. 지식은 항상 **inbox → (검증) → raw → `/compile` → wiki** 한 방향으로만 흐른다. 에이전트는 `wiki/**/*.md` 를 **직접 편집하지 않는다** (§0.1).
> 1. **inbox(편집) / raw(불변) 분리** — `inbox/` 는 다듬는 staging, 자유 편집. `raw/` 는 확정·불변, 에이전트 수정·삭제 절대 금지. 다듬기 끝난 자료만 inbox → raw 이전 (§1, §11.2, §13.1).
> 2. **human-authored 보호** — `source: human-authored` 파일은 읽기만, 덮어쓰기 금지. `mixed` 는 `<!-- human -->` 구간 보존 (§3).
> 3. **모델 독립성 최우선** — 특정 모델 고유 문법(Artifact·MCP·function calling 등)을 wiki·`_prompts/` 에 저장 금지. Claude 전용은 `CLAUDE.md` 에만 (§2.1).
> 4. **frontmatter 필수** — title · `description`(영어, llm-compiled·mixed 필수) · source · domain · created · updated. 모든 콘텐츠 페이지 (§3).
> 5. **민감정보 마스킹** — 사업자번호·주민번호·계약가·API 키는 wiki 저장 전 마스킹 (§11.2, §7.1).
> 6. **도메인 임의 추정 금지** — business/personal 모호하면 사용자에게 질문 (§5).
> 7. **변경 기록** — 컴파일은 `wiki/_changelog/YYYY-MM-DD.md`, 운영 시스템(지시서·`_prompts/`·`scripts/`) 변경은 `_prompts/flow-change-protocol.md` 절차로 `_flow-history/` 에.
> 8. **index 동기화** — 페이지 신규·삭제 시 `wiki/index.md` 카탈로그 함께 갱신.
> 9. **합성 지식 격리** — 대화 답변에서 파생된 지식은 `source: llm-synthesized` + `wiki/_synthesis/` 격리 + `derived_from` 필수. 검증 전엔 1차 근거로 쓰지 않고 원본을 덮어쓰지 않는다 (§3 "합성 지식 격리·비순환").

---

## 0.1 근본 원칙 — raw 가 지식의 뿌리 ⭐

> 이 시스템의 **방향성**을 규정하는 최상위 원칙. 다른 모든 규칙보다 앞선다.

### 지식은 한 방향으로만 흐른다

```
inbox/  →  (사용자 검증)  →  raw/  →  /compile  →  wiki/  →  graph/
편집·수집 staging          확정·불변       LLM 컴파일    파생 산출물   2차 관계
                            ★ 뿌리                      ★ 열매
```

**`raw/` 가 근본이고 `wiki/` 는 그것의 파생물이다.** `wiki/` 는 **손으로 쓰는 문서가 아니라 컴파일 결과**다.
raw 만 있으면 wiki 는 언제든 다시 만들 수 있지만, 그 반대는 성립하지 않는다.

### 그래서 — 에이전트는 `wiki/**/*.md` 를 직접 수정하지 않는다

내용을 고치거나 보강할 일이 생기면 **반드시 경로를 거친다**:

1. `inbox/YYYYMMDD-<type>-<slug>.md` 로 **초안** 작성
2. **사용자 검증** (inbox 는 다듬는 자리다)
3. `raw/YYYY/MM/` 로 이전 — **확정·불변**
4. `/compile`(또는 `_prompts/compile-wiki.md`) 로 wiki 생성·갱신

**보강이 필요하면 기존 raw 를 고치지 말고 새 raw 파일을 추가한다** (§1 raw 불변).

### 왜 (Why)

| 직접 수정하면 | 결과 |
|---|---|
| `raw_refs` 가 가리킬 근거가 없음 | **출처 추적 단절** — 이 문장이 어디서 왔는지 영영 모름 |
| 사용자 검증 단계를 건너뜀 | inbox staging 의 존재 이유가 사라짐 |
| `source: llm-compiled` 의 의미 붕괴 | "재컴파일 가능"이라는 계약 위반 → 다시 만들면 내용이 날아감 |
| 변경 기록 누락 | `wiki/_changelog/` 에 안 남음 (§7 위반) |

> **사고 사례 (2026-07-17)**: 강의안을 wiki 에서 직접 v1→v6 까지 수정한 결과, **v2~v6 의 raw 근거가 통째로 없고 changelog 기록도 빠진 상태**가 됐다. 사용자가 *"위키에 다 반영됐니?"* 라고 묻고서야 드러났고, 사후에 raw 파일을 만들어 메워야 했다. → **직접 수정이 만든 부채.**

### 예외

- **구조용 파일**(`wiki/README.md`·`index.md`·`_changelog/`·`_재사용-카탈로그.md`)은 컴파일 절차의 일부로 갱신한다 — 이들은 콘텐츠가 아니라 **카탈로그**다.
- 그 외 wiki 를 직접 손대야 하면 **먼저 사용자에게 이유를 말하고 승인**을 받는다.

### 파생물은 언제든 버릴 수 있어야 한다

같은 원리가 아래로도 이어진다:

| 층 | 성격 | 잃으면 |
|---|---|---|
| `raw/` | **뿌리** (불변) | 복구 불가 ❌ |
| `wiki/` | raw 의 파생 | `/compile` 로 재생성 ✅ |
| `graph/`·`graphify-out/` | wiki 의 파생 | `/graphify` 로 재생성 ✅ |

→ **보호 우선순위: `raw/` > `wiki/` > `graph/`.** 백업도 이 순서로.

---

## 1. 디렉토리 구조 (불변 계약)

```
llm wiki/               ← 프로젝트 루트 (향후 kkh-knowledge/로 rename 가능)
├── AGENTS.md           ← 이 문서. 모든 에이전트 공통 지시서
├── CLAUDE.md           ← Claude 전용 부록. AGENTS.md에 종속
├── inbox/              ← 수집·편집 staging. 사용자가 자유롭게 다듬는 영역
├── raw/                ← 확정·불변 원본. 에이전트 수정 금지 (inbox에서 다듬어 이전)
│   └── YYYY/MM/        ← 날짜별 원본 (예: raw/2026/07/). 옛 raw/inbox/ 는 0010에서 여기로 통합됨
│   └── misc/           ← 날짜 없는 원본 (raw/inbox 통합 시 편입)
├── wiki/               ← LLM 컴파일 결과 + 사람 작성분. Obsidian 볼트
├── graph/              ← Graphify 관계 데이터 (향후 도입)
├── _prompts/           ← 재사용 프롬프트 템플릿. 모델 독립
├── .env                ← 환경변수 (git 제외)
├── .env.example        ← 환경변수 템플릿
├── .venv/              ← Python 가상환경 (git 제외)
├── requirements.txt    ← Python 의존성
└── .gitignore
```

**폴더 역할 엄수:**
- `inbox/` : **수집·편집 staging**. 사용자가 자유롭게 다듬는 영역(텍스트 보강·슬러그 정리·민감정보 마스킹·분류 메모 등). 에이전트는 사용자 명시 요청 시에만 수정. 다듬기 끝나면 사용자가 `raw/` 로 이전.
- `raw/` : **확정·불변 원본**. 일단 들어오면 수정·삭제 금지. 새 파일만 추가(보통 inbox에서 이전). **날짜별 `raw/YYYY/MM/`** 로 조직(예: `raw/2026/07/`), 날짜 없는 것은 `raw/misc/`. 텍스트가 아닌 파일은 추출·변환본을 함께 저장.
  - (구) `raw/inbox/` legacy 는 **0010(2026-07-04)에서 `raw/YYYY/MM/`·`raw/misc/` 로 통합 완료**. 참조하던 wiki `raw_refs` 도 새 경로로 일괄 수정됨. 이 경로는 더 이상 존재하지 않으며, `_changelog` 의 과거 언급은 역사 기록으로 보존.
- `wiki/` : Obsidian 볼트. LLM과 사람이 공동 편집. frontmatter `source` 필드 필수.
- `graph/` : Graphify 산출물. wiki 축적 이전엔 비워둔다 (시나리오 ③).
- `_prompts/` : 프롬프트 템플릿. 특정 모델 문법 금지 (XML 태그·Claude MCP 호출·OpenAI function-calling 등 배제).

---

## 2. 핵심 원칙 (타협 불가 7개)

### 2.1 모델 독립성 (Model-Agnostic) — 최우선
- 모든 지시서·프롬프트·파일은 **Claude / Gemini / GPT / Codex 어느 것으로 교체해도 작동**해야 한다.
- 특정 모델 고유 기능(Claude Artifact, OpenAI function calling, Gemini 긴 컨텍스트 전용 문법)에 **의존 금지**.
- Claude 전용 최적화가 필요하면 `CLAUDE.md`에만 작성한다.

### 2.2 장기 유지보수성 (3년+)
- 특정 LLM 서비스·Obsidian 플러그인이 중단되어도 `raw/` + `wiki/` 만으로 재시작 가능해야 한다.
- 종속 스크립트 최소화. 맥OS 내장 도구 (`fswatch`, `grep`, `sed`, `find`) 우선.

### 2.3 데이터 포맷 표준성
- 모든 wiki 파일은 **plain markdown + YAML frontmatter**.
- frontmatter는 [CommonMark + YAML 1.2] 표준만 사용. Obsidian 고유 문법(`[[링크]]`)은 허용하되, 표준 링크(`[text](path)`)로도 읽을 수 있도록 병기 권장.

### 2.4 도메인 적합성
- 주 도메인: **건설 · 인테리어 · 공공조달**. 서브: 개인 지식(독서·취향·건강 등).
- 두 도메인은 통합 wiki에 공존하되 `domain:` frontmatter 필드로 구분 (시나리오 ⑥-B).

### 2.5 사람+LLM 공존
- 모든 wiki 파일은 frontmatter에 **`source:` 필드 필수**. LLM은 `human-authored` 파일을 덮어쓰지 않는다 (시나리오 ⑤-B).

### 2.6 운영 단순성
- 자동화는 맥북 로컬 단일 기기 전제 (시나리오 ④-C). 멀티디바이스 동기화는 목표 아님.
- 슬래시 커맨드·쉘 alias 등 사용자 학습 부담이 낮은 인터페이스 우선.

### 2.7 자동화 신뢰성
- `fswatch`로 `raw/` 변경 감지 → 디바운스 후 컴파일 제안 (시나리오 ⑧-A).
- 자동 실행은 **"제안"** 수준, 실제 LLM 호출은 사용자 확인 or 명시적 승인 후.

---

## 3. frontmatter 표준 스키마

모든 `wiki/**/*.md` 파일은 다음 frontmatter를 포함한다.

```yaml
---
title: "페이지 제목"             # 필수
description: "What it covers + when to reference. English, 1-2 sentences." # llm-compiled·mixed 필수 / human-authored 선택
source: llm-compiled             # 필수. llm-compiled | human-authored | mixed | llm-synthesized
domain: business                 # 필수. business | personal
tags: [건설, 공공조달, 입찰]      # 선택
aliases: [대체명1, 대체명2]       # 선택
created: 2026-04-23              # 필수 (YYYY-MM-DD)
updated: 2026-04-23              # 필수 (YYYY-MM-DD)
raw_refs:                        # 선택. 출처 raw/ 파일 목록
  - raw/2026/04/입찰공고-001.pdf
related: [다른페이지1, 다른페이지2] # 선택
reuse_type: lesson               # 선택. 완성 프로젝트에서 추출한 재사용 지식 분류. lesson | playbook | asset | decision
derived_from:                    # llm-synthesized 필수. 합성의 근거가 된 노트/출처 위키링크 목록
  - "[[원본노트A]]"
verified: false                  # llm-synthesized 권장. 사람 검증 여부 (기본 false)
confidence: low                  # 선택. low | medium | high (합성 지식 신뢰도)
category: "유튜브"               # 선택. 단일값. 유튜브 | 책 | 기사 | 강의 | 회의 | 분석 등
channel: "김플립 - LLM 코딩"     # 선택. 외부 출처(채널·저자·출판사 등)
url: "https://youtu.be/XXX"      # 선택. 주 URL. Obsidian Properties 패널에서 클릭 가능
upload_date: 2026-05-05          # 선택. 외부 콘텐츠 업로드/발행일
duration: "26분 53초"            # 선택. 영상·강의 길이 (사람 친화 표시)
model_used: claude-opus-4.x      # 선택. 컴파일에 사용된 모델 기록 (감사용)
compile_version: 1               # 선택. 같은 주제 재컴파일 시 증가
---
```

### description 필드 (2026-05-24 추가)

- **`source: llm-compiled`·`mixed` → 필수**, `human-authored` → 선택 (LLM이 임의로 추가하지 않음).
- **영어 1~2문장**, skill/tool description 스타일: *무엇을 담았나 + 언제 참조하나*. LLM이 페이지 관련성·로드 우선순위를 판단하는 기계 가독 힌트다 (`tags`보다 강한 신호).
- 값 안에 `: `·`#` 등이 들어가면 YAML 파싱이 깨지므로 **항상 큰따옴표로 감싼다**.
- ✅ `"Karpathy's LLM Wiki pattern; the foundational pattern this KKH system implements."`
- ❌ `"위키 문서"` (한국어·무정보)

### reuse_type 필드 (2026-06-04 추가)

- **선택 필드.** 완성된 프로젝트에서 추출한 **재사용 지식**을 표시한다. 일반 주제 페이지에는 붙이지 않는다(값 없음 = 일반 페이지).
- `domain`(business/personal)·주제 폴더 분류를 **대체하지 않고 교차(cross-cut)** 한다. 대부분 `domain: business`.
- 4개 값:
  - `lesson` — 교훈. 무엇이 통했고 무엇이 실패했나. "다음엔 이렇게 하라".
  - `playbook` — 재사용 절차·체크리스트. 단계마다 완료 기준.
  - `asset` — 그대로 복사해 쓰는 완성물(템플릿·프롬프트·코드·문서 스니펫).
  - `decision` — 의사결정 기록(ADR식). 맥락→후보→선택→트레이드오프.
- 추출 절차는 `_prompts/extract-reuse.md`. 카탈로그는 `wiki/_재사용-카탈로그.md`.

### 외부 콘텐츠 평탄 필드 (2026-06-05 추가)

- 유튜브 영상·기사·도서·강의 등 *외부 출처에서 비롯된 페이지* 의 메타데이터를 frontmatter **최상위 평탄 필드** 로 표현. Obsidian Properties 패널이 한 줄씩 또렷이 렌더링하고, Dataview·필터링이 쉽다.
- 모두 선택 필드. 일반 분석·내부 작성 페이지에는 붙이지 않음(값 없음 = 외부 콘텐츠 페이지 아님).
- 종전의 중첩 객체(`youtube:` block)는 폐기. 기존 페이지는 0006 변경에서 마이그레이션 완료.
- 필드 의미:
  - `category` — 페이지의 출처 형식(단일값). `유튜브` · `책` · `기사` · `강의` · `회의` · `분석` 등.
  - `channel` — 외부 출처 명(채널·저자·출판사). 단일값.
  - `url` — 주 URL. Obsidian Properties 패널에서 클릭 가능 위젯 적용.
  - `upload_date` — 외부 콘텐츠의 업로드/발행일 (ISO 8601).
  - `duration` — 영상·강의 길이 표시 문자열 (예: "26분 53초").
- 추가로 inbox 단계의 raw 수집 파일에는 `channel_id` · `video_id` · `duration_sec` · `view_count` · `subtitle_lang` · `subtitle_source` 도 평탄 필드로 저장된다 (분석 보조용).

### source 필드 의미
| 값 | 편집 주체 | LLM 동작 |
|---|---|---|
| `llm-compiled` | LLM이 생성·갱신 | 재컴파일 시 덮어쓰기 허용 |
| `human-authored` | 사람이 직접 작성 | **덮어쓰기 절대 금지**. 읽기만 허용 |
| `mixed` | 혼합 | 본문 내 `<!-- human -->` ~ `<!-- /human -->` 구간은 보존, 나머지는 갱신 가능 |
| `llm-synthesized` | LLM이 대화에서 연결·추론해 만든 2차 지식 | **격리 구역(`wiki/_synthesis/`)에만**. 검증 전엔 1차 근거로 사용 금지 (§3.x) |

### 합성 지식(llm-synthesized) 격리·비순환 (2026-06-05 추가)

AI 대화로 여러 지식을 연결해 만든 답변을 다시 노트로 넣을 때, **원본 지식의 오염·왜곡·순환(모델 붕괴)** 을 막는 규칙. (배경: 합성물이 원본 행세를 하면 환각이 "사실"로 세탁되고, AI가 자기 출력을 재학습하듯 오차가 복리로 증폭된다.)

1. **출처 등급 분리** — 대화 답변에서 파생된 지식은 `source: llm-synthesized` 로 표시한다. raw 를 충실히 정리한 `llm-compiled` 과 명확히 구분.
2. **물리적 격리** — `llm-synthesized` 페이지는 **`wiki/_synthesis/`** 에만 둔다. 정규 wiki(business/personal)에 직접 섞지 않는다.
3. **근거 링크 강제** — `derived_from:` 에 합성의 근거가 된 노트/출처를 **반드시** 위키링크로 기재. 근거 없는 합성 주장 금지.
4. **비순환 규칙 (핵심)** — `llm-synthesized` 페이지는 **다음 합성·컴파일의 1차 근거로 쓰지 않는다.** 후보·참고로만 쓰고, 사실 주장은 항상 `llm-compiled`/`human-authored` 원본으로 되짚는다. → 순환 오염 차단.
5. **검증·승격 게이트** — 기본 `verified: false`. 본문 상단에 `> ⚠️ AI 합성 — 검증 전` 배너. 사람이 검증하면 `verified: true` 로 올리고, 정규 지식으로 **승격**할 때만 `wiki/<domain>/` 로 이동하며 `source` 를 `human-authored`(또는 `mixed`)로 상향한다.
6. **원본 불가침** — 합성 노트는 `human-authored`·`llm-compiled` 원본을 **절대 덮어쓰지 않는다**. 새 통찰은 별도 합성 노트로만.
7. **답변 ≠ 지식** — 모든 대화 답변을 노트화하지 않는다. 재사용 가치가 분명한 것만 합성 노트로 졸업시킨다(YAGNI).

> 추출 절차: `_prompts/synthesize-from-dialogue.md`. 격리 구역 진입점: `wiki/_synthesis/README.md`.

---

## 4. 작업별 모델 라우팅 (시나리오 ⑨-B)

| 작업 유형 | 우선 모델 | 이유 |
|---|---|---|
| wiki 컴파일 · 구조 설계 · 리팩터 | **Claude** | 문맥·코드 강점 |
| 긴 PDF · 멀티모달 · 대량 처리 | **Gemini** | 긴 컨텍스트·멀티모달 |
| 초안 · 빠른 질의 · 브레인스토밍 | **GPT** | 범용·속도 |
| 이식성 검증 | 3개 모델 순차 통과 | 모델 독립성 실증 |

**원칙:** 라우팅은 사용자가 선택. 에이전트가 임의 전환 금지. 각 모델별 CLI/플러그인은 독립 실행.

---

## 5. wiki 컴파일 규칙

### 5.1 트리거
- **자동 제안**: `fswatch`가 `raw/` 변경 감지 → 디바운스(30초) 후 알림.
- **수동 실행**: `/compile` 슬래시 커맨드 (Claude Code) 또는 프롬프트 수동 실행.

### 5.2 절차
1. `raw/` 신규·변경 파일 식별
2. 변경된 raw 파일에 대응하는 wiki 페이지 후보 탐색
3. **기존 wiki 페이지의 `source` 확인**:
   - `human-authored` → 건드리지 않음. 새 내용은 별도 섹션 제안
   - `llm-compiled` → 전체 갱신 가능
   - `mixed` → `<!-- human -->` 구간 제외하고 갱신
4. 신규 개념이면 새 wiki 페이지 생성. 경로는 `wiki/<domain>/<topic>/<slug>.md`
5. 관련 페이지 상호 링크 갱신 (Obsidian `[[링크]]` 사용)
6. `updated`, `compile_version`, `model_used` frontmatter 갱신
7. 변경 요약을 `wiki/_changelog/YYYY-MM-DD.md`에 추가

### 5.3 금지
- `raw/` 파일 수정·삭제 금지
- `human-authored` 파일 덮어쓰기 금지
- 사용자 확인 없이 `wiki/_changelog/` 외 대량 삭제 금지

---

## 6. 외부 링크 처리 (시나리오 ⑦-B)

- 자동 링크 수집 **비활성**. Obsidian 메모에 있는 외부 URL은 사용자가 직접 `inbox/` 에 내용 저장 (이후 다듬어 `raw/` 로 이전).
- 에이전트는 `_prompts/collect-links-from-obsidian.md` 프롬프트를 참조해 수동 수집을 지원한다 (실행은 사용자 트리거).

---

## 7. 도메인 가이드

### 7.1 업무 (business)
- 주 용어: 건설 (공종·공정·BOQ), 인테리어 (마감재·견적), 공공조달 (나라장터·입찰·적격심사·낙찰률·PQ·협상)
- 민감: 계약서·견적서·입찰가. 외부 공유 절대 금지 선언 파일 `wiki/business/_sensitive.md` 참조

### 7.2 개인 (personal)
- 독서 노트, 취향, 건강, 재무 등
- 업무 파일과 네임스페이스 분리: `wiki/personal/`

### 7.3 언어
- 주 언어 한국어. 기술 용어 영문 병기 허용.
- wiki 제목은 **한국어 단일**. aliases에 영문·약어 등록.

---

## 8. Obsidian 통합 (시나리오 ①-C, ⑩-A)

- Obsidian 볼트 경로 = `wiki/` 폴더
- LLM 플러그인: **Smart Connections** (로컬 임베딩). OpenAI/Ollama 중 선택.
- Obsidian에서 질의응답도 가능하되, **대규모 컴파일은 Claude Code 등 외부 CLI 사용** (시나리오 ②-B).
- Obsidian 설정 파일 `wiki/.obsidian/` 은 `.gitignore` 일부 적용 (workspace.json 등 동기화 제외).

---

## 9. Graphify 도입 시점 (시나리오 ③-B)

- 도입 조건: `wiki/` 내 `.md` 파일 **50개 이상** 축적 시점
- 도입 후 실행: `/graphify` 스킬 또는 동등 도구
- 산출물 경로: `graph/`

---

## 10. 자동화 (시나리오 ⑧-A)

### 10.1 fswatch 규칙
```
감시 대상: raw/
디바운스: 30초 (.env의 KKH_WATCH_DEBOUNCE)
동작: 변경 감지 → 알림 출력 → 사용자 /compile 판단
```

### 10.2 실행 스크립트
- 스크립트는 `CLAUDE.md`가 정의하는 `scripts/watch.sh`에 배치 (Claude Code에서 구동 편의)
- 다른 모델 사용 시에도 맥OS 표준 `fswatch`만 있으면 동작

---

## 11. 에이전트 행동 규범

### 11.1 반드시
- AGENTS.md · CLAUDE.md를 **먼저** 읽는다
- frontmatter `source` 필드를 **항상** 확인한다
- raw 파일 출처를 `raw_refs`에 기록한다
- 변경 사유를 `_changelog/`에 기록한다
- 사용자가 명시적으로 요청하지 않은 도메인의 지식을 혼입하지 않는다

### 11.2 절대 금지
- Claude Artifact / OpenAI function calling 고유 문법 wiki 저장
- `human-authored` 파일 수정
- `raw/` 파일 수정·삭제
- API 키·비밀정보 wiki에 기록
- 특정 모델 브랜드명을 wiki 본문에 노출 (frontmatter `model_used`만 허용)
- 멀티디바이스 동기화를 전제로 한 설계 추가 (시나리오 ④-C 위반)

---

## 12. 평가 기준 (Evaluator 참조)

| 항목 | 가중치 | 측정 포인트 |
|---|---|---|
| 모델 독립성 | 20 | Claude·Gemini·GPT 3종 모두 AGENTS.md만으로 동작하는가 |
| 도메인 적합성 | 20 | 건설·공공조달 용어 정확도, 민감정보 구분 |
| 장기 유지보수성 | 15 | 3년 후 raw/+wiki/만으로 재시작 가능성 |
| 데이터 포맷 표준성 | 15 | frontmatter 표준 준수, Obsidian 고유 문법 최소화 |
| 운영 단순성 | 10 | 명령어 수, 학습 곡선 |
| 사람+LLM 공존 명확성 | 10 | source 필드 일관성, human-authored 보호 |
| 자동화 신뢰성 | 10 | fswatch 오동작 여부, 컴파일 재현성 |

**PASS 기준: 총점 90점 이상.**

---

## 13. 일상 워크플로우 (한 페이지 요약)

**사용자(운영자)가 평소 할 일은 아래 4가지뿐.**

### 13.1 자료 수집 (매일)
```
① 자료를 inbox/YYYYMMDD-<슬러그>.<확장자> 로 투입 (스크립트 또는 수동)
② 텍스트가 아닌 자료(PDF/이미지)는 추출본(.txt/.md) 함께 저장
③ 사업자번호·주민번호·계약가 등 민감정보는 저장 전 마스킹
④ 내용 보강·정정·슬러그 정리가 끝나면 raw/<YYYY>/<MM>/<파일> 로 이전 (확정)
     ↳ raw/ 진입 = "수정 금지" 영역. fswatch 가 감지해 /compile 제안.
```

### 13.2 컴파일 (변경 있을 때)
```
방법 A (Claude Code):        /compile 실행
방법 B (Gemini/GPT/기타):     _prompts/compile-wiki.md 복사 → 붙여넣기 → 실행
방법 C (자동 알림):           scripts/watch.sh 백그라운드 실행 → 알림 받으면 방법 A/B
```

### 13.3 열람·편집 (필요할 때)
```
① Obsidian 에서 wiki/ 볼트 열기
② Smart Connections 로 관련 노트 탐색
③ 사람이 직접 쓸 때는 frontmatter 에 source: human-authored 명시
```

### 13.4 검증 (주 1회 권장)
```
① .venv/bin/python scripts/validate_frontmatter.py
② 경고·오류 파일 수동 정정
③ git commit 으로 스냅샷 (주간 루틴)
```

---

## 14. 모델별 진입 절차

> 이 섹션은 **Claude/Gemini/GPT/Codex 등 모든 모델이 처음 이 프로젝트에 들어올 때 공통으로 따르는 절차**다. Claude 고유 기능은 CLAUDE.md가 확장한다.

### 14.1 공통 진입 순서
```
Step 1  AGENTS.md 전체 읽기 (이 문서)
Step 2  wiki/README.md 읽기 (frontmatter 규칙)
Step 3  _prompts/README.md 인덱스 확인
Step 4  $KKH_ROOT/.env 가 있으면 경로 변수 사용, 없으면 프로젝트 루트에서 상대경로 해석
Step 5  사용자 요청 유형 → §14.2 매핑
```

### 14.2 요청 유형 → 실행 프롬프트 매핑

| 요청 유형 | 실행할 프롬프트 | 타 모델 실행법 |
|---|---|---|
| raw 를 wiki 로 컴파일 | `_prompts/compile-wiki.md` | 파일 내용 전체 복사 → 대상 모델 대화창 붙여넣기 → `## 입력` 섹션 아래에 대상 raw 파일 경로 지정 → 실행 |
| 완성 프로젝트 → 재사용 지식 추출 | `_prompts/extract-reuse.md` | 동일. `## 입력` 에 완성 프로젝트 raw 경로 지정 → lesson/playbook/asset/decision 후보 도출 → 확정 후 컴파일 |
| 대화 답변 → 합성 지식(격리) | `_prompts/synthesize-from-dialogue.md` | 동일. `## 입력` 에 대화 답변·근거 노트 지정 → wiki/_synthesis/ 에 llm-synthesized 노트 생성(derived_from·verified:false) |
| frontmatter 검증 | `_prompts/validate-frontmatter.md` **또는** `scripts/validate_frontmatter.py` | Python 버전은 `.venv/bin/python scripts/validate_frontmatter.py` 명령만 실행 |
| 외부 링크 수집 | `_prompts/collect-links-from-obsidian.md` | 모델이 웹 접근 도구(WebFetch 등) 보유 시만 가능 |
| 현황 보고 | `_prompts/status-report.md` | 어느 모델이든 가능 |
| 새 페이지 생성 | `_prompts/new-topic.md` | 어느 모델이든 가능 |
| rename/move | `_prompts/rename-move.md` | 어느 모델이든 가능 |

### 14.3 model_used 필드 표준 ID

`frontmatter.model_used` 에 기록할 표준 값 예시:

```
claude-opus-4-7         (Claude Opus 4.7)
claude-sonnet-4-6       (Claude Sonnet 4.6)
claude-haiku-4-5        (Claude Haiku 4.5)
gemini-2.0-pro          (Gemini 2.0 Pro)
gemini-2.0-flash        (Gemini 2.0 Flash)
gpt-5                   (GPT-5)
gpt-5-mini              (GPT-5 mini)
codex-latest            (OpenAI Codex 최신)
```

알 수 없으면 `unknown-<vendor>` (예: `unknown-openai`).

### 14.4 타 모델 주의사항

- **Claude 고유 문법 금지**: `<thinking>` 태그, Artifact, MCP 호출 등을 프롬프트·wiki 에 저장하지 말 것
- **OpenAI function calling JSON** 을 프롬프트에 요구하지 말 것 (다른 모델 파싱 실패)
- **Gemini 긴 컨텍스트 의존 지시 금지**: "파일 전체를 한 번에 로드하라"는 GPT 에서 실패
- 위 제약을 위반한 프롬프트는 `_prompts/` 에서 **제거 또는 CLAUDE.md 로 이동**

### 14.5 영문·외국어 자료 처리

- raw 파일이 영문·기타 외국어일 때:
  - **번역하지 않고 원문 보존**
  - wiki 생성 시 **한국어 요약 + 주요 원문 발췌** 병기
  - frontmatter `tags` 에 `lang:en` 등 언어 태그 추가

---

## 15. 버전·변경 이력

| 버전 | 날짜 | 주요 변경 |
|---|---|---|
| v0.1-draft | 2026-04-23 | 초안. 시나리오 11개 결정 반영 |
| v0.2-draft | 2026-04-23 | Step 7-9 결과 반영: §13 일상 워크플로우, §14 모델별 진입 절차 추가. 공공조달 용어집 seed 추가. |

---

## 16. 참조

- Karpathy LLM Wiki 패턴 (2026.04)
- 하네스 패턴: Planner → Generator → Evaluator → Chairman + cartesian-review 5렌즈
- 용어집: `wiki/business/_용어집-공공조달.md`
