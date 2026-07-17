# wiki/_changelog/ — 컴파일·편집 이력

일자별로 wiki의 생성·갱신·삭제·건너뜀 이력을 기록한다.

## 파일 명명

```
YYYY-MM-DD.md
예: 2026-04-23.md
```

하루 1파일. 여러 번 컴파일해도 같은 날짜 파일에 append.

## 엔트리 형식

```markdown
## HH:MM <액션>
- 신규: wiki/business/공공조달-적격심사.md
- 갱신: wiki/business/입찰.md (compile_version 2→3)
- 건너뜀: wiki/business/계약서작성법.md (source=human-authored)
- 대기: raw/inbox/20260423-....pdf → 분류 모호 (사용자 확인 필요)

**raw_refs**:
- raw/2026/04/공고-001.pdf
- raw/2026/04/공고-001.txt

**model_used**: claude-opus-4.x
**compile_duration**: 00:00:42
**warnings**: 1 (민감정보 감지 - wiki/business/입찰.md 라인 42)
```

## 서사화 (사고·교훈 기록) — 2026-05-24 추가

단순 "무엇을 했다" 를 넘어, **비자명한 결정이나 사고가 있었을 때** 아래 3줄을 함께 기록한다 ([[CMDS-지식관리-시스템-분석|CMDS 벤치마크]] 교훈). 평범한 컴파일엔 불필요.

```markdown
**사고/결정**: <무슨 일 — 예: 같은 주제 페이지 2개 중복 생성>
**원인**: <왜 발생 — 예: index.md 미확인 후 신규 생성>
**재발 방지**: <다음에 어떻게 막나 — 예: /compile 전 index.md 먼저 조회>
```

→ 이 기록이 쌓이면 시스템이 자기 실수로부터 학습한다. 운영 시스템(지시서·프롬프트·스크립트)의 major 변경은 `_changelog` 가 아니라 `_flow-history/` 에 상세 레코드.

## 액션 종류

- `컴파일` : `/compile` 실행
- `rename` : 파일 이동·이름 변경
- `validate` : `/validate` 실행 결과
- `manual-edit` : 사람이 직접 편집 (source=human-authored 신규·수정)

## 자동 vs 수동

- LLM이 자동 기록: 컴파일·rename·validate
- 사람이 기록: human-authored 생성·편집 (권장이지만 필수 아님)

## 목적

1. 변경 이력 추적 (git log 보완)
2. LLM 동작 감사
3. 민감정보 감지·마스킹 기록
4. 장기 유지보수 시 "무엇이 언제 생겼는지" 확인
