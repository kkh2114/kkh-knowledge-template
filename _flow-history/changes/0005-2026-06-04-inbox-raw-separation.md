# 0005 inbox/raw 분리 — 편집 가능 staging과 확정·불변 영역 분리

## 메타
- **번호**: 0005
- **일시**: 2026-06-04
- **변경자**: 김길호 (Claude Opus 4.7 세션)
- **영향 범위**: major (디렉토리 구조 + 운영 흐름 변경, 하위 호환 유지)
- **이전 버전**: v1
- **새 버전**: v1 (기능 보강, breaking 아님)

## 동기 (Why)

요청서의 원래 의도는 *"inbox에 자료 투입 → 충분히 다듬기 → raw로 이전 → wiki 컴파일"* 인데, 실제 구현은 `inbox/`가 `raw/`의 *하위 폴더*로 존재해 다음 모순이 있었다:

- `AGENTS.md §1·§11.2`: `raw/` 수정·삭제 절대 금지
- `AGENTS.md §13.1`: 자료를 `raw/inbox/`에 곧장 투입
- 결과: **들어오는 순간부터 "수정 금지" 영역** → 다듬을 자리가 시스템에 없음. 사용자가 묵시적으로 규칙을 어겨야만 워크플로가 동작.

스크립트(`add-link.sh`·`add-youtube.sh`·`telegram_bot.py`)도 모두 `raw/inbox/`로 직접 떨어뜨려 사용자의 다듬기 단계를 우회. `/add-youtube` 커맨드는 한 술 더 떠서 *수집 → 분석 → 컴파일*을 한 번에 실행해 다듬기 단계를 완전히 건너뛰었다.

→ "수집 = 곧 확정"이라는 거꾸로 된 흐름. 원래 의도(편집 → 확정 → 컴파일 3단 게이트)로 정렬.

## 변경 내용 (What)

### 신규 구조
```
프로젝트 루트/
├── inbox/      ← NEW. 수집·편집 staging. 사용자가 자유롭게 다듬는 영역
├── raw/        ← 확정·불변. inbox에서 다듬어 이전된 자료만
│   ├── inbox/  ← legacy (기존 자료 보존). 새 자료는 여기 안 씀
│   └── archive/
├── wiki/
└── ...
```

### 수정된 파일 (총 17개)

| 파일 | 변경 요약 |
|------|----------|
| `inbox/` | **신규** 폴더 + `.gitkeep` |
| `.env`·`.env.example` | `KKH_INBOX="${KKH_ROOT}/inbox"` 추가 |
| `scripts/add-link.sh` | `INBOX="$KKH_INBOX"` 로 전환, 헤더·메시지 갱신 |
| `scripts/add-youtube.sh` | 동일 패턴 |
| `scripts/telegram_bot.py` | `INBOX_PATH = "inbox"` |
| `scripts/setup_telegram.sh` | 워크플로 안내 갱신 |
| `scripts/README.md` | 표·워크플로 라인 갱신 |
| `AGENTS.md` | §1 디렉토리/폴더 역할에 `inbox/` 추가, §6 외부링크, §13.1 4단계 흐름, Essential 1번 inbox/raw 분리 |
| `CLAUDE.md` | §1.3 경로 변수에 `KKH_INBOX`, §2 슬래시 표 3행 갱신 |
| `.claude/commands/add-link.md` | drop-only 명시 + 다음 단계 안내 |
| `.claude/commands/add-youtube.md` | **거동 변경**: 통합 래퍼(수집+분석+컴파일) → drop-only |
| `.claude/commands/compile.md` | `inbox 포함` 문구 제거 (inbox는 compile 소스 아님) |
| `.claude/commands/collect-links.md` | 경로 갱신 |
| `.claude/commands/status.md` | inbox·raw 별도 카운트 + legacy 안내 |
| `.agents/skills/source-command-status/SKILL.md` | status.md 와 동기화 |
| `_prompts/collect-links-from-obsidian.md` | 경로·중복체크 갱신 |
| `_prompts/status-report.md` | 폴더 통계·경고·샘플 출력 갱신 |
| `_prompts/add-youtube-analyze.md` | 입력 경로 `raw/<YYYY>/<MM>/` (raw/inbox legacy 호환) |
| `_prompts/extract-reuse.md` | 입력 경로 예시 갱신 |
| `_prompts/flow-change-protocol.md` | 수집 입력물 경로 갱신 |

### 변경 전 (v1, ~2026-06-03)
- `inbox/`는 `raw/inbox/`로 raw 내부에 위치 → 즉시 "수정 금지" 영역
- 스크립트 5개 모두 `$KKH_RAW/inbox`에 직접 투입
- `/add-youtube`가 수집 + 분석 + 컴파일을 한 번에 자동 실행 (다듬기 단계 우회)
- AGENTS.md §13.1: 3단계 (투입·추출·마스킹)

### 변경 후 (v1, 2026-06-04~)
- `inbox/`가 프로젝트 루트로 독립 → 자유 편집 영역
- 스크립트 5개 전부 `$KKH_INBOX`에 투입
- `/add-youtube`는 drop-only. 분석·컴파일은 사용자가 다듬은 뒤 별도 실행
- AGENTS.md §13.1: 4단계 (투입 → 추출 → 마스킹 → **raw 이전**)
- Essential 1번이 "raw 불변" → "inbox(편집)/raw(불변) 분리"로 격상

## 기대 효과

- **워크플로 정합화**: 사용자 의도(편집 → 확정 → 컴파일)와 시스템 동작이 일치.
- **다듬기 공간 확보**: inbox에서 슬러그·민감정보·내용 보강을 마음껏. raw는 진짜 불변.
- **/add-youtube 사고 예방**: 어설픈 자막·미정리 raw가 자동으로 wiki에 들어가 오염되는 일 차단.
- **모델 독립성 보존**: 변경은 모두 경로·문구·절차 수준. 모델 고유 문법 없음.

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 기존 `raw/inbox/` 자료의 정합성 | 그대로 보존(legacy). 새 자료만 `inbox/` 사용. wiki `raw_refs`는 기존 경로 유효 |
| 사용자가 두 inbox(신·legacy) 혼동 | `/status`·`/validate` 가 legacy `raw/inbox/` 잔존을 경고로 안내. 점진 마이그레이션 |
| `/add-youtube` 거동 변경 충격 | description·body 모두 "drop-only" 명시 + 다음 단계 안내 메시지. 자동 컴파일은 의도적으로 제거 |
| inbox → raw 수동 이전 부담 | 권장 경로(`raw/YYYY/MM/`) 명시. 추후 `promote-to-raw.sh` 헬퍼 검토 가능 (이번 범위 외) |
| 기존 자료 raw_refs 경로 깨짐 | `raw/inbox/*` 경로 그대로 유지. 새 자료부터 신규 경로 |

## 롤백 방법

- `.env`·스크립트의 `KKH_INBOX` 흔적 제거, `INBOX="$KKH_RAW/inbox"` 복원
- `inbox/` 폴더 내용 `raw/inbox/`로 이동 후 삭제
- AGENTS.md §1·§6·§13.1·Essential 1번, CLAUDE.md §1·§2 되돌리기
- `.claude/commands/`·`_prompts/`·`SKILL.md` 의 본 변경분 revert
- git: 이 변경 직전 커밋으로 reset (단일 세션 변경이라 깔끔)

## 검증 방법

- `grep -rn "raw/inbox" {scripts,_prompts,.claude/commands,AGENTS.md,CLAUDE.md}` — legacy 호환 안내문 외에 미정합 잔존 없는지
- 새 자료를 `bash scripts/add-link.sh "<url>"` 으로 받았을 때 `inbox/` 에 저장되는지
- `_flow-history/snapshots/v1.md` 는 *과거 스냅샷* 이므로 의도적으로 갱신하지 않음 (historical)

## 관련 자료

- 사용자 지적: 2026-06-04 세션 — "로직이 현재는 거꾸로 작용하고 있는 것 같아"
- 선행 변경: 0004 (재사용 분류) — 이번 변경은 그 위에 얹는 흐름 정합화
- 이전 버전 스냅샷: [snapshots/v1.md](../snapshots/v1.md)
