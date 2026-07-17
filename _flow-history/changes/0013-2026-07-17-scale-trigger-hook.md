# [0013] wiki 규모 임계치 알림 훅 — CMDS 보류 항목 재검토 트리거

## 메타
- **번호**: 0013
- **일시**: 2026-07-17
- **변경자**: 김길호 / Claude (Claude Code 세션)
- **영향 범위**: major (세션 시작 흐름에 자동 점검 추가)
- **이전 버전**: v1
- **새 버전**: v1 (버전 상승 없음)

## 동기 (Why)

- 사용자 요구: "규모가 커지면 내가 잊을 수 있으니 일정 규모가 트리거가 되어
  추가 반영 선택지를 알림해주는 훅을 설정해줘"
- CMDS 벤치마크(#0002 관련)에서 규모 대비책 일부(STATIC/DYNAMIC 마커, index 분할,
  precedence·token-estimate)를 "규모 커지면 재검토"로 보류했는데, 그 재검토 시점을
  사람의 기억에 의존하면 잊힌다 → 기계 트리거로 전환.

## 변경 내용 (What)

### 수정된 파일

| 파일 | 변경 요약 |
|------|----------|
| `scripts/check-scale-trigger.sh` | **신설** — wiki .md 페이지 수(기본 300)·index.md 줄 수(기본 150) 임계치 점검. 도달 시 사용자 알림(systemMessage) + 보류 선택지 4종을 모델 컨텍스트로 주입(additionalContext). 7일 스누즈(.claude/.scale-notify-state). 임계치는 KKH_SCALE_* 환경변수로 조정 |
| `.claude/settings.json` | SessionStart 훅 등록 (기존 permissions 보존, hooks 블록 추가) |

### 변경 전 (v1)
- 보류 항목 재검토 시점이 문서(위키 §5 로드맵)에만 존재 — 사람이 기억해야 발동.

### 변경 후 (v1)
- 이 프로젝트에서 Claude Code 세션을 시작할 때마다 규모를 점검(무출력·1초 미만),
  임계치 도달 시에만 알림 + 선택지 안내. 도달 후에도 7일에 1회만 알림.

## 기대 효과
- 규모 문제 대비책이 "잊힐 수 있는 문서"에서 "자동 발동하는 트리거"로 이동
- 미달 시 완전 침묵이라 평소 세션에 소음 없음

## 리스크 및 완화

| 리스크 | 완화 방안 |
|--------|----------|
| 임계치가 부정확 (159→300은 추정) | KKH_SCALE_* 환경변수로 즉시 조정 가능 |
| 매 세션 알림 피로 | 7일 스누즈 상태 파일 |
| 훅 실패가 세션 시작을 막음 | 스크립트가 어떤 경우에도 exit 0 (미달·오류 시 침묵) |

## 롤백 방법
- `.claude/settings.json`에서 hooks.SessionStart 블록 제거 + `scripts/check-scale-trigger.sh` 삭제

## 검증 방법 (실측 완료)
- 현재 규모(159페이지)에서 무출력·exit 0 확인
- `KKH_SCALE_PAGE_TRIGGER=10`으로 강제 발동 시 JSON(systemMessage+additionalContext) 정상 출력 확인
- 스누즈: 발동 직후 재실행 시 무출력 확인
- `jq -e`로 settings.json 훅 스키마 유효 확인

## 관련 자료
- 근거 위키: `wiki/personal/CMDS-지식관리-시스템-분석.md` §5 로드맵
- 이전 관련 변경: [0002-2026-05-24-description-field-and-index.md](./0002-2026-05-24-description-field-and-index.md)
