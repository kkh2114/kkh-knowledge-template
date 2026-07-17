# [0007] 합성 지식 격리(llm-synthesized) — 대화 답변의 원본 오염 방지

## 메타
- **번호**: 0007
- **일시**: 2026-06-05
- **변경자**: 김길호 (Claude Code 세션)
- **영향 범위**: major (비파괴·추가형 — 기존 스키마/페이지 호환 유지)
- **이전 버전**: v1
- **새 버전**: v1 (기능 추가, 버전 유지)

## 동기 (Why)

AI 대화로 여러 지식을 연결·추론해 만든 답변을 다시 노트로 넣으면, **파생(2차) 지식이 원본 지식과 섞여 오염·왜곡**될 위험이 있다. 구체적 실패 모드: 출처 소실, 순환 오염(합성물을 다시 근거로 써 오차가 복리 증폭 = 모델 붕괴), 환각 세탁, 뉘앙스 왜곡. 이를 막기 위해 **출처 등급 분리 + 물리적 격리 + 비순환 규칙**을 도입한다.

## 변경 내용 (What)

### 수정된 파일

| 파일 | 변경 요약 |
|------|----------|
| `AGENTS.md` | source 에 `llm-synthesized` 추가 · frontmatter 에 `derived_from`/`verified`/`confidence` · §3 "합성 지식 격리·비순환" 신설 · Essential #9 · §14.2 라우팅 행 |
| `scripts/validate_frontmatter.py` | `ALLOWED_SOURCE` 에 llm-synthesized · llm-synthesized 규칙(derived_from·verified·_synthesis 위치) · `verified` 불리언 검증 · `derived_from` 리스트 검증 |
| `_prompts/synthesize-from-dialogue.md` | **신규**. 대화 답변 → 격리 합성 노트(근거추적·비순환·승격게이트). 모델 독립 |
| `_prompts/README.md` | 인덱스에 synthesize 행 |
| `wiki/_synthesis/README.md` | **신규**. 격리 구역 진입점·규칙·승격 절차 |
| `wiki/index.md` | 합성 격리 구역 안내 1줄 |
| `CLAUDE.md` | `/synthesize` 커맨드 행 |
| `.claude/commands/synthesize.md` | **신규**. synthesize-from-dialogue 얇은 래퍼 (로컬) |
| `_flow-history` | 0007 레코드 + CHANGELOG |

### 변경 전 (v1)
- 출처 등급: human-authored / llm-compiled / mixed. 대화 합성물을 담을 등급·격리·근거추적 장치 없음.

### 변경 후 (v1+)
- `source: llm-synthesized` + `wiki/_synthesis/` 격리 + `derived_from`(필수)·`verified:false`(기본) + **비순환 규칙**(합성물을 1차 근거로 불가) + 검증·승격 게이트.

## 기대 효과

- 파생 지식이 원본 행세를 못 함 → 오염·왜곡·순환 차단.
- 출처·검증 상태가 메타데이터로 추적 가능 → 환각 세탁 방지.
- 검증된 것만 정규 지식으로 승격 → 본진 품질 보존.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 합성물이 검증 없이 정규 지식화 | _synthesis 격리 + verified:false 기본 + 자동 승격 금지 |
| 합성물 순환 인용 | 비순환 규칙(§3) + 프롬프트 금지사항 명시 |
| 격리구역에 死藏(검증 안 됨) | 주기적 승격 리뷰 권장(향후 status/lint 연계) |
| 마찰 증가 | 재사용 가치 있는 답변만 합성(YAGNI) |

## 롤백 방법

- 신규 파일 3개(`_prompts/synthesize-from-dialogue.md`, `wiki/_synthesis/README.md`, `.claude/commands/synthesize.md`) 삭제
- `AGENTS.md`·validator·`_prompts/README.md`·`CLAUDE.md`·`wiki/index.md` 추가분 되돌리기
- git: 이 커밋 revert (직전은 WIP 격리 스냅샷)

## 검증 방법

- `source: llm-synthesized` + `wiki/_synthesis/` 페이지를 validator가 통과시키는지, derived_from 누락 시 경고하는지 확인
- `/synthesize` 실행 → _synthesis/ 에 derived_from·verified:false·경고배너 노트 생성 + 정규 wiki 미오염 확인
- 합성 노트를 근거로 한 재합성 시도가 비순환 규칙으로 거부되는지 확인

## 관련 자료

- 정의·규칙: AGENTS.md §3 "합성 지식 격리·비순환", Essential #9
- 절차: `_prompts/synthesize-from-dialogue.md`
- 격리 구역: `wiki/_synthesis/README.md`
