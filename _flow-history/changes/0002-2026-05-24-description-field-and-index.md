# 0002 description 필드 표준 편입 + index.md 카탈로그 도입

## 메타
- **번호**: 0002
- **일시**: 2026-05-24
- **변경자**: 김길호 (Claude Opus 4.7 세션)
- **영향 범위**: major (frontmatter 표준 + 컴파일/검증 절차 변경, 하위 호환 유지)
- **이전 버전**: v1
- **새 버전**: v1 (스키마 진화, breaking 아님)

## 동기 (Why)

[[CMDS-지식관리-시스템-분석]] 벤치마크에서 도출. CMDS(10,000+ 노트 성숙 시스템)는 ① 모든 노트에 영어 `description`(LLM 라우팅 힌트)을 필수화하고 ② Karpathy 패턴의 `index.md` 콘텐츠 카탈로그를 운영한다. 우리 시스템은 둘 다 부재했다(description 0/24, index 없음 — `llm-wiki-패턴.md`에 "도입 예정"으로만 표기). wiki가 24개로 아직 작은 지금이 일괄 도입 비용이 가장 낮은 시점이라 판단해 "큰 것 2개"를 함께 적용.

## 변경 내용 (What)

### 수정된 파일

| 파일 | 변경 요약 |
|------|----------|
| `wiki/index.md` | **신규** — 콘텐츠 카탈로그(도메인·주제별 1줄 요약). LLM 첫 로드 대상 |
| `wiki/business/*.md`·`wiki/personal/*.md` (21개) | frontmatter에 `description`(영어) 백필. human-authored 3개 제외 |
| `AGENTS.md` §3 | 표준 스키마에 `description` 추가 + "description 필드" 규칙 절 신설 |
| `wiki/README.md` | frontmatter 예시에 `description` 추가 |
| `_prompts/validate-frontmatter.md` | description 검사(조건부 필수) + 구조용 파일(index/README/_changelog) 예외 |
| `_prompts/compile-wiki.md` | 5단계에 description 작성, 6단계에 index.md 갱신 추가 |
| `_prompts/new-topic.md` | frontmatter 템플릿에 description, 6단계에 index.md 갱신 추가 |
| `wiki/personal/llm-wiki-패턴.md` | KKH 매핑표 Index 행 "도입 예정" → "도입 완료" |

### 변경 전 (v1)
- frontmatter 필수: title·source·domain·created·updated. description 없음.
- 콘텐츠 카탈로그(index.md) 없음 → LLM이 매번 전체 파일을 스캔해 지형 파악.

### 변경 후 (v1, 스키마 진화)
- frontmatter 표준에 `description`(llm-compiled·mixed 필수, human-authored 선택) 편입.
- `wiki/index.md`가 단일 카탈로그로 존재. 컴파일/신규생성 절차가 index를 함께 갱신.

## 기대 효과
- **쿼리/컴파일 정확도↑** — LLM이 index.md 첫 로드로 전체 지형 파악, 관련 페이지 누락·중복 생성 감소.
- **토큰 절약** — 24개 파일 전수 스캔 대신 카탈로그 1개 + description으로 후보 선별.
- **라우팅 신호 강화** — description(영어)이 tags보다 정밀한 관련성 판단 근거 제공.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| index.md ↔ 실제 파일 drift (갱신 누락) | compile-wiki/new-topic 절차에 index 갱신 단계 명시. 주기적 `/validate` 시 교차 확인 |
| human-authored 파일에 description 강제로 오류 발생 | validator에서 human-authored는 경고만, 구조용 파일은 검사 제외 |
| description 한국어/무정보화 | AGENTS.md 규칙에 영어·skill-style 명시 + ✅/❌ 예시 |

## 롤백 방법
- description 제거: 각 파일 frontmatter `description:` 라인 삭제 (백필은 title 다음 줄 삽입이라 식별 용이).
- index.md 삭제 + 스키마 문서 4곳의 description/index 관련 추가분 revert.
- 이 변경은 backward compatible — 롤백해도 기존 페이지 동작 영향 없음.

## 검증 방법
- `python3` frontmatter 파싱: 24개 콘텐츠 파일 YAML 정상, llm-compiled 21개 description 보유, 위반 0건 (2026-05-24 실행 완료).
- `/validate` 실행 시 구조용 파일 예외 적용 확인.

## 관련 자료
- 벤치마크 출처: [[CMDS-지식관리-시스템-분석]] (GitHub: johnfkoo951/cmds-system-files)
- 이전 버전 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
