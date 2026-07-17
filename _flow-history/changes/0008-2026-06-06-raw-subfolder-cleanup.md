# 0008 raw/ 하위 폴더 명문화 + archive 삭제

## 메타
- **번호**: 0008
- **일시**: 2026-06-06
- **변경자**: 김길호 (Claude Opus 4.7 세션)
- **영향 범위**: minor (문서 명문화 + 빈 폴더 삭제 + 사문화된 참조 2건 정리)
- **이전 버전**: v1
- **새 버전**: v1 (정합화)

## 동기 (Why)

사용자 지적 — *"현재 raw 하부에 archive랑 inbox가 있는데 이것은 수정 안 해도 되는 거니?"*

점검 결과 정합성 어긋남 발견:

| 폴더 | 상태 | 문제 |
|---|---|---|
| `raw/inbox/` | 24개 .md 파일(legacy) | 0005 결정으로 보존하기로 했지만 AGENTS.md §1 디렉토리 트리에 미언급 → 미래의 LLM·사람 혼란 가능 |
| `raw/archive/` | **빈 폴더** | AGENTS.md §1에 언급 없음. 한 번도 사용 안 됨. `_prompts/collect-links-from-obsidian.md` 와 `.claude/commands/collect-links.md` 2곳에서 "중복 체크 대상"으로 잔존 참조 |

→ 최소 정리: 문서 명문화 + 빈 사문화 폴더 삭제 + 참조 정리.

## 변경 내용 (What)

### 수정된 파일 (총 4개) + 삭제 1건

| 파일/폴더 | 변경 |
|---|---|
| `AGENTS.md` §1 디렉토리 트리 | `raw/inbox/ ← legacy (0005 이전 수집물)` 한 줄 추가 |
| `AGENTS.md` §1 폴더 역할 엄수 | raw 항목에 "`raw/inbox/` (legacy, 24개 .md 보존 중) — 25개 wiki `raw_refs` 가 참조 중이므로 경로 그대로 보존" 명시 |
| `_prompts/collect-links-from-obsidian.md` | 중복 체크 대상에서 `raw/archive/` 제거 |
| `.claude/commands/collect-links.md` | 동일 |
| `raw/archive/` 폴더 | **삭제** (빈 폴더, 사용 이력 없음) |

### 변경 전
```
raw/
├── README.md
├── archive/     ← 빈 폴더, 사문화
└── inbox/       ← 24개 legacy 자료 (문서 미언급)
```
AGENTS.md §1 디렉토리 트리에는 raw/만 표시. 내부 구조는 코드 grep 해야 발견.

### 변경 후
```
raw/
├── README.md
└── inbox/       ← legacy. AGENTS.md §1·§1폴더역할에 명시
```
AGENTS.md §1 트리에 `raw/inbox/` legacy 명시. 폴더 역할 엄수 절에 *왜 보존하는지*(25개 wiki raw_refs 참조)까지 적힘.

## 기대 효과

- **혼란 제거** — "raw 안에 왜 inbox가 또 있지?" 의문이 문서에서 즉시 해소.
- **빈 폴더 정리** — `raw/archive/` 가 미래 LLM·사람에게 "있는 줄 알았는데 비어있는 사문화 영역"으로 오해될 여지 제거.
- **참조 정합** — 코드 2곳의 archive 참조 제거로 grep 결과 noise 감소.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 미래에 archive 영역이 다시 필요해질 수 있음 | 0008 레코드에 *왜 삭제했는지*(0회 사용·빈 폴더) 명시. 향후 필요 시 새 의미 부여하며 재도입 가능 |
| `raw/inbox/` legacy 가 우발적으로 옮겨질 위험 | AGENTS.md §1 폴더 역할에 "*경로 그대로 보존*" 명시. 25개 wiki raw_refs 가 참조 중임을 근거로 못 박음 |

## 롤백 방법

- `mkdir raw/archive/` 로 빈 폴더 복원
- `_prompts/collect-links-from-obsidian.md` 와 `.claude/commands/collect-links.md` 의 archive 참조 라인 revert
- AGENTS.md §1 디렉토리 트리·폴더 역할의 legacy 명시 라인 제거

## 검증 방법

- `ls raw/` → `README.md` + `inbox/` 만 표시 (archive 없음) ✅ 실행 완료
- `grep -rn "raw/archive" scripts/ _prompts/ AGENTS.md CLAUDE.md .claude/commands/` → 0건 (legacy 안내 외 잔존 없음)
- 25개 wiki 페이지의 `raw_refs: - raw/inbox/...` 경로는 그대로 유효 (수정 안 함)

## 관련 자료

- 사용자 지적: 2026-06-06 세션
- 선행 변경: 0005 (inbox/raw 분리) — 이 변경은 그때 미처 명문화하지 않은 잔여 정합성 보강
- 이전 버전 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
