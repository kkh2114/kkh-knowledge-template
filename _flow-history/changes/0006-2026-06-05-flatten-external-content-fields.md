# 0006 외부 콘텐츠 frontmatter 평탄화 (YouTube 우선)

## 메타
- **번호**: 0006
- **일시**: 2026-06-05
- **변경자**: 김길호 (Claude Opus 4.7 세션)
- **영향 범위**: major (스키마 + 스크립트 + 분석 프롬프트 + 기존 페이지 마이그레이션)
- **이전 버전**: v1
- **새 버전**: v1 (스키마 확장, breaking 아님 — legacy 호환)

## 동기 (Why)

다른 Obsidian 시스템(CMDS/Slashpage 화면 캡처)에서 YouTube 페이지를 *최상위 평탄 Property*(날짜·카테고리·키워드·채널·URL)로 표현해 옵시디언 Properties 패널이 한 줄씩 또렷이 렌더링하는 것을 사용자가 발견. 우리 시스템은 `youtube:` 중첩 객체를 써서:

- Obsidian Properties 패널이 `Object` 타입 한 줄로 접어 표시 → 시각적으로 가독성 낮음
- Dataview·필터링 시 `youtube.channel` 처럼 점 표기 필요 → 번거로움
- URL · 날짜 등에 자동 위젯 미적용

→ "YouTube 페이지 frontmatter 평탄화" 옵션 ① 채택. 본문 분량·페이지 개수는 그대로 유지. 머리말 *구조만* 평탄화하는 최소 침습.

## 변경 내용 (What)

### 신규 평탄 필드 (모두 선택)

| 필드 | 의미 | 예시 |
|---|---|---|
| `category` | 단일값. 페이지 출처 형식 | `유튜브` · `책` · `기사` · `강의` |
| `channel` | 외부 출처(채널·저자·출판사) | `김플립 - LLM 코딩` |
| `url` | 주 URL | `https://youtu.be/XXX` |
| `upload_date` | 외부 콘텐츠 업로드/발행일 | `2026-05-05` |
| `duration` | 길이 표시 문자열 | `26분 53초` |

### 수정된 파일 (총 7개)

| 파일 | 변경 요약 |
|------|----------|
| `AGENTS.md` §3 | 스키마 블록에 5개 평탄 필드 추가 + "외부 콘텐츠 평탄 필드" 절 신설 |
| `wiki/README.md` | frontmatter 예시에 선택 평탄 필드 주석 추가 |
| `_prompts/validate-frontmatter.md` | 선택 필드 목록에 평탄 5종 추가. 중첩 `youtube:` 감지 시 경고 |
| `_prompts/add-youtube-analyze.md` | 입력/출력 frontmatter 평탄 표기로 갱신 |
| `scripts/add-youtube.sh` | Python YAML 출력 변경: `youtube:` 중첩 → 평탄. `category: 유튜브`·`title:`·`url:`·`duration:` 추가 |
| `wiki/personal/AI-쓸수록-지능이-올라가는-사람.md` | 마이그레이션 |
| `wiki/personal/Claude-Code-루틴스.md` | 마이그레이션 |
| `wiki/personal/카파시-AI시대-핵심-인사이트.md` | 마이그레이션 |

### 변경 전 (v1, ~0005)
```yaml
youtube:
  channel: 김플립 - LLM 코딩
  url: "https://youtu.be/XXX"
  upload_date: 2026-05-05
  duration: 26분 53초
  subtitle_source: youtube-transcript-api
```

### 변경 후 (v1+, 0006)
```yaml
category: 유튜브
channel: 김플립 - LLM 코딩
url: "https://youtu.be/XXX"
upload_date: 2026-05-05
duration: 26분 53초
subtitle_source: youtube-transcript-api
```

### inbox 단계 변화

`add-youtube.sh`가 생성하는 YouTube 수집 파일의 frontmatter도 평탄화. 추가로 `title:`·`url:` 최상위 필드 + `category: 유튜브` 등재. `youtube:` 객체 폐기. 기존 collection 변수(`source_url`)는 `url`로 대체(중복 제거).

## 기대 효과

- **Obsidian Properties UX↑** — 각 필드가 한 줄씩 또렷이 표시, URL 클릭·날짜 위젯 자동 적용.
- **Dataview 쿼리 단순화** — `youtube.channel` → `channel` 직접 참조.
- **다른 외부 콘텐츠 일관성** — 향후 책·기사·강의 페이지도 동일 평탄 스키마.
- **그 Slashpage 화면과 시각 동치** — 메타 수준에서 약 80% 시각 재현.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| legacy `youtube:` 블록 잔존 위험 | 기존 3개 페이지 일괄 마이그레이션 완료. validate가 잔존 시 경고 |
| 기존 `raw/inbox/*-youtube-*.md` 파일은 중첩 구조 | `raw/` 불변 원칙에 따라 보존. 분석 프롬프트가 양쪽 다 인식 |
| 신규 평탄 필드가 일반 페이지에 잘못 붙음 | AGENTS.md 정의에 "값 없음 = 외부 콘텐츠 페이지 아님" 명시 |
| 필드 redundancy (inbox의 `source_url` vs `url`) | YouTube inbox에서 `source_url` 폐기, `url`만 사용 |

## 롤백 방법

- 3개 wiki 페이지 frontmatter에서 평탄 필드 5종 제거 후 `youtube:` 블록 복원
- `scripts/add-youtube.sh` Python 블록을 0005 시점으로 revert
- `_prompts/add-youtube-analyze.md` 입력/출력 절 revert
- `AGENTS.md`·`wiki/README.md`·`_prompts/validate-frontmatter.md`의 추가분 제거
- git: 이 변경 직전 커밋으로 reset

## 검증 방법

- Python YAML 파싱: 3개 페이지 모두 `flat=True, no-nested-block=True` 확인 (실행 완료 2026-06-05)
- 새 자료 `bash scripts/add-youtube.sh "<url>"` → 결과 파일 frontmatter가 평탄 필드 포함, `youtube:` 블록 없음
- 옵시디언 Properties 패널에서 `category`·`channel`·`url`·`upload_date`·`duration`이 각각 한 줄 위젯으로 표시

## 관련 자료

- 사용자 발견: 2026-06-05 — 다른 Obsidian/Slashpage 시스템의 YouTube 페이지 캡처
- 분류 철학 원천: [[CMDS-지식관리-시스템-분석]] (frontmatter UX 통찰)
- 선행 변경: 0005 (inbox/raw 분리) — 이 변경은 그 위에 얹는 스키마 보강
- 이전 버전 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
