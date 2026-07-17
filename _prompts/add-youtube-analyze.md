# add-youtube-analyze — YouTube raw 파일 → wiki 컴파일 (스크립트 분석 강화)

> 이 프롬프트는 모델 독립이다. Claude/Gemini/GPT 어디서든 그대로 실행한다.  
> `compile-wiki.md` 의 §1~§8 절차를 따르되, YouTube 콘텐츠 특화 분석 단계를 추가한다.

## 입력

- `raw/<YYYY>/<MM>/YYYYMMDD-youtube-<slug>.md` — `add-youtube.sh` 가 처음 `inbox/` 에 만든 뒤 사용자가 다듬어 `raw/` 로 이전한 파일 (`raw/inbox/` legacy 경로도 호환)
  - frontmatter (평탄): `title`, `url`, `category: 유튜브`, `channel`, `channel_id`, `video_id`, `upload_date`, `duration`, `duration_sec`, `view_count`, `subtitle_lang`, `subtitle_source`
  - legacy 파일은 중첩 `youtube:` 블록을 가질 수 있음 — 둘 다 인식
  - 섹션: `## 영상 설명`, `## 자막 (전문)`

## 절차

### 0. 전처리 — 자막 가용성 분기

`subtitle_lang` 값에 따라 분석 깊이를 조정한다:

| subtitle_lang | subtitle_source | 분석 방식 |
|---|---|---|
| `ko` 또는 `en` | `youtube-transcript-api` | 전문(full) 분석 — 발언 인용·핵심주장 추출 |
| `ko` | `gemini-api` | 전문 분석 (동일) |
| `ko-auto` / `en-auto` | `auto` | 전문 분석 (자동생성 자막 — 오타 있을 수 있음 표기) |
| `none` | `none` | 제목·설명 기반 요약 — 본문에 `> 자막 없음 — 제목·설명 기반 요약` 표기 |

자막 없어도 **건너뜀 금지**. 가용 정보 최대 활용.

### 1. 핵심 내용 추출 (스크립트 분석)

자막 전문이 있는 경우 다음을 추출한다:

**A. 주제 요약 (3~5줄)**
- 영상이 말하는 핵심 주장 1개
- 배경/문제 의식
- 결론/제안

**B. 핵심 포인트 목록 (5~10개)**
- 각 포인트: 한 문장으로 압축
- 구체적 수치·사례가 있으면 반드시 포함
- 영상 순서(시간순) 유지

**C. 주목할 발언 (선택, 자막 있을 때만)**
- 인용 가치 있는 발언 2~5개
- 형식: `> "발언 내용"` — 화자 또는 영상 제목 (출처)

**D. 실행 가능한 인사이트 (선택)**
- 지식관리·AI·업무에 즉시 적용 가능한 것만
- 없으면 섹션 생략

### 2. 도메인 분류

- 건설·인테리어·공공조달·조직·계약 → `domain: business`
- 독서·취향·건강·재무·AI·기술·일기 → `domain: personal`
- YouTube 영상은 대부분 `domain: personal`
- 모호하면 **사용자에게 질문**. 임의 선택 금지.

### 3. 기존 wiki 페이지 매칭

- 핵심 주제 3~5개 키워드 추출
- `wiki/<domain>/` 내 관련 페이지 검색 (제목·aliases·tags)
- 매칭 없음 → 신규 생성 (slug: 한국어 핵심 주제 기반)
- 매칭 1개 → 갱신 후보 (source 필드 확인 후)
- 매칭 복수 → 사용자에게 확인

### 4. wiki 페이지 작성

#### frontmatter

```yaml
---
title: "<영상 핵심 주제를 나타내는 한국어 제목>"
description: "<English 1-2 sentences: what it covers + when to reference>"
aliases:
  - "<YouTube 영상 원제목>"
  - "<채널명> 영상"
tags:
  - <주제 태그들>
  - youtube
domain: personal
source: llm-compiled
created: YYYY-MM-DD
updated: YYYY-MM-DD
compile_version: 1
model_used: <현재 모델 ID>
raw_refs:
  - raw/<YYYY>/<MM>/YYYYMMDD-youtube-<slug>.md
category: "유튜브"
channel: "<채널명>"
url: "<YouTube URL>"
upload_date: YYYY-MM-DD
duration: "<N분 M초>"
subtitle_source: <source>
---
```
> 평탄 필드(`category` · `channel` · `url` · `upload_date` · `duration` · `subtitle_source`) — Obsidian Properties 패널이 한 줄씩 또렷이 렌더링. 종전 중첩 `youtube:` 블록은 폐기 (AGENTS.md §3 외부 콘텐츠 평탄 필드 참조).

#### 본문 구조

```markdown
# <title>

> <주제 요약 1~2줄 — 이 영상이 말하는 것>

(자막 없으면 → `> 자막 없음 — 제목·설명 기반 요약`)

## 핵심 포인트

1. **<포인트 제목>**: <설명>
2. ...

## 주목할 발언

> "발언 내용"
> — <채널명> / <영상 제목>

(없으면 섹션 생략)

## 실행 가능한 인사이트

- <인사이트>

(없으면 섹션 생략)

## 영상 정보

- **채널**: <채널명>
- **업로드**: YYYY-MM-DD
- **길이**: N분 M초
- **자막**: <subtitle_source>
- **URL**: <<url>>

## 관련 페이지

- [[관련 wiki 페이지]] (위키링크)
```

### 5. source 필드 보호

`compile-wiki.md §4` 와 동일 규칙 적용.

### 6. changelog 기록

`wiki/_changelog/YYYY-MM-DD.md` 에 append:

```markdown
## HH:MM 컴파일 (add-youtube)
| raw/<YYYY>/<MM>/YYYYMMDD-youtube-<slug>.md | wiki/personal/<slug>.md | 신규/갱신 |
- subtitle_source: <source> / <segments>개 세그먼트
```

### 7. 사용자 보고

```
Step 2: ✅ wiki/personal/<slug>.md (신규 v1)
  - 자막: youtube-transcript-api (628 세그먼트)
  - 핵심 포인트: 7개 추출
  - 관련 페이지: [[MCP-Model-Context-Protocol]]
```

## 금지 사항

- `raw/` 파일 수정·삭제
- `source: human-authored` 파일 덮어쓰기
- 자막 없다고 건너뜀 (설명 기반이라도 작성)
- 발언 인용 시 원문에 없는 내용 추가
- 민감정보(API키·비밀번호) wiki 저장
