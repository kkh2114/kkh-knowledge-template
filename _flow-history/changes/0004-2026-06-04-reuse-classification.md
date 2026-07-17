# [0004] 재사용 분류(reuse_type) 도입 — 완성 프로젝트 지식 자산화

## 메타
- **번호**: 0004
- **일시**: 2026-06-04
- **변경자**: 김길호 (Claude Code 세션)
- **영향 범위**: major (비파괴·추가형 — 기존 페이지/스키마 호환 유지)
- **이전 버전**: v1
- **새 버전**: v1 (기능 추가, 버전 유지)

## 동기 (Why)

기존 wiki는 **주제별(domain×topic)** 로만 조직돼, "완성된 프로젝트에서 다음 업무에 또 쓸 알맹이"(교훈·절차·자산·의사결정)를 명시적으로 꺼낼 축이 없었다. 별도 벤치마크 시스템(프로젝트 재사용 전용 볼트)의 Lessons/Playbooks/Assets/Decisions 분류가 이 빈틈을 메우는 것으로 확인되어, 그 분류 철학을 KKH-Knowledge에 **frontmatter 필드 방식(최소침습)** 으로 이식한다.

## 변경 내용 (What)

### 수정된 파일

| 파일 | 변경 요약 |
|------|----------|
| `AGENTS.md` | §3 frontmatter 스키마에 `reuse_type` 선택 필드 추가 + `### reuse_type 필드` 정의 절 + §14.2 라우팅 표에 추출 행 추가 |
| `_prompts/extract-reuse.md` | **신규**. 완성 프로젝트 raw → lesson/playbook/asset/decision 후보 도출(사용자 확정) → 컴파일. 모델 독립 |
| `_prompts/README.md` | 인덱스에 extract-reuse 행 추가 |
| `wiki/_재사용-카탈로그.md` | **신규**. reuse_type 교차 분류 카탈로그(MOC) |
| `wiki/index.md` | 상단에 재사용 카탈로그 링크 1줄 추가 |
| `CLAUDE.md` | §2 슬래시 커맨드 표에 `/extract-reuse` 행 추가 |
| `.claude/commands/extract-reuse.md` | **신규**. `_prompts/extract-reuse.md` 얇은 래퍼 |

### 변경 전 (v1)
- frontmatter 분류 축: `domain`(business/personal) + 주제 폴더 + `tags`. 재사용 유형 축 없음.

### 변경 후 (v1+)
- 선택 필드 `reuse_type`(lesson|playbook|asset|decision)으로 재사용 지식을 domain 교차 분류.
- `/extract-reuse`(또는 `_prompts/extract-reuse.md`)로 완성 프로젝트에서 4종 추출.
- `wiki/_재사용-카탈로그.md`가 reuse_type별 진입점.

## 기대 효과

- 끝난 프로젝트의 재사용 알맹이를 "다음에 또 쓸 것" 단위로 즉시 검색·적용 가능.
- 기존 주제별 wiki와 공존(교차 분류) — 일반 페이지는 영향 없음.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| reuse_type 남용으로 일반 페이지까지 태깅 | 정의에 "일반 페이지엔 붙이지 않음(값 없음=일반)" 명시 |
| 카탈로그·index 동기화 누락 | extract-reuse 절차 6단계에 카탈로그·index·changelog 갱신 강제 |
| 모델 종속 문법 혼입 | extract-reuse.md를 `_prompts/`(모델 독립)에 두고 커맨드는 얇은 래퍼 |

## 롤백 방법

- 신규 파일 3개(`_prompts/extract-reuse.md`, `wiki/_재사용-카탈로그.md`, `.claude/commands/extract-reuse.md`) 삭제
- `AGENTS.md`·`_prompts/README.md`·`CLAUDE.md`·`wiki/index.md` 의 해당 추가분 되돌리기
- git: 이 커밋 revert (직전 커밋은 WIP 격리 스냅샷)

## 검증 방법

- `reuse_type` 이 들어간 페이지를 `validate_frontmatter.py` 가 거부하지 않는지(선택 필드) 확인
- `/extract-reuse <프로젝트>` 실행 → 후보 도출→확정→4종 페이지 생성→카탈로그·index 반영 확인
- 타 모델에서 `_prompts/extract-reuse.md` 복붙 실행 시 동일 절차 수행되는지(모델 독립)

## 관련 자료

- 정의: AGENTS.md §3 `reuse_type 필드`
- 추출 절차: `_prompts/extract-reuse.md`
- 카탈로그: `wiki/_재사용-카탈로그.md`
- 분류 철학 원천: 프로젝트 재사용 전용 볼트(Lessons/Playbooks/Assets/Decisions)
