# 0003 validator 교차 점검 + Essential 섹션 + changelog 서사화

## 메타
- **번호**: 0003
- **일시**: 2026-05-24
- **변경자**: 김길호 (Claude Opus 4.7 세션)
- **영향 범위**: major (AGENTS.md + `_prompts/` 절차 변경, 하위 호환 유지)
- **이전 버전**: v1
- **새 버전**: v1 (절차 보강, breaking 아님)

## 동기 (Why)

[[CMDS-지식관리-시스템-분석]] 개선안의 나머지 quick win + 0002 후속 보강. 0002에서 `index.md`를 도입했으나 *index와 실제 파일의 drift를 잡을 장치*가 없었다. 또한 AGENTS.md에 Essential(Post-Compact) 섹션이 없어 긴 세션·압축 후 핵심 원칙(raw 불변·human-authored 보호 등) 망실 위험이 있었고, `_changelog`는 "무엇을 했다"만 기록해 사고로부터 학습하지 못했다.

## 변경 내용 (What)

### 수정된 파일

| 파일 | 변경 요약 |
|------|----------|
| `_prompts/validate-frontmatter.md` | 6단계 "index.md 교차 점검" 추가 (인덱스 누락·유령 항목·카운트 불일치 → 경고). 출력 예시 보강 |
| `AGENTS.md` | §0과 §1 사이에 "Essential (Post-Compact)" 8개 핵심 규칙 박스 신설 |
| `wiki/_changelog/README.md` | "서사화(사고·교훈 기록)" 절 추가 — 사고/원인/재발방지 3줄 포맷 |
| `_prompts/compile-wiki.md` | 7단계에 사고 발생 시 서사화 3줄 기록 지침 추가 |

### 변경 전 (v1, 0002 직후)
- index.md drift 감지 수단 없음 (수동 확인만).
- AGENTS.md에 압축 생존용 핵심 규칙 요약 없음.
- `_changelog`는 액션 나열만, 사고/교훈 기록 관행 없음.

### 변경 후 (v1, 절차 보강)
- `/validate`가 index ↔ 파일 양방향 교차 점검 (경고).
- AGENTS.md Essential 8항목 — 압축 후에도 안전 규칙 유지.
- `_changelog` 서사화 포맷 표준화 + compile 절차에 편입.

## 기대 효과
- **index 신뢰성↑** — 자동 갱신이 빠져도 `/validate`가 drift를 잡아냄 (2차 그물).
- **긴 세션 안전성↑** — 컨텍스트 압축 후에도 raw 불변·human-authored 보호 등 핵심 규칙 생존.
- **자기학습** — 사고/원인/재발방지 누적으로 같은 실수 반복 감소.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 교차 점검이 false positive (구조용 파일 오탐) | validator가 `index.md`·README·`_changelog`·`_*` 참조 문서를 예외/구분 처리 |
| Essential 섹션이 본문과 중복·표류 | Essential은 요약만, 각 항목에 §번호로 정본 연결 (단일 소스 유지) |
| 서사화가 평범한 컴파일까지 과하게 적용 | "비자명한 결정·사고 때만" 명시 |

## 롤백 방법
- validate-frontmatter.md 6단계 삭제, AGENTS.md Essential 박스 삭제, _changelog/README 서사화 절 삭제, compile-wiki 7단계 추가분 revert.
- 모두 backward compatible — 롤백해도 기존 동작 영향 없음.

## 검증 방법
- `/validate` 실행 시 교차 점검 동작 + 구조용 파일 예외 확인.
- AGENTS.md Essential 8항목이 §본문과 일치하는지 점검.

## 관련 자료
- 선행 변경: [changes/0002-2026-05-24-description-field-and-index.md](0002-2026-05-24-description-field-and-index.md)
- 벤치마크 출처: [[CMDS-지식관리-시스템-분석]]
- 이전 버전 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
