---
description: YouTube URL → 자막 3단계 fallback → inbox/ 저장 (drop-only, 컴파일 분리)
argument-hint: "<YouTube URL>"
allowed-tools: Bash, Read
---

이 커맨드는 `scripts/add-youtube.sh` 의 **얇은 래퍼**다. 자막·메타데이터를 추출해 `inbox/` 에 저장만 한다. **wiki 컴파일은 자동으로 하지 않는다** (사용자가 inbox에서 다듬은 뒤 `raw/` 로 이전해야 비로소 `/compile` 가능). AGENTS.md §13.1 흐름 준수.

## 인자 처리

- `$ARGUMENTS` 가 비어있으면 → 사용 예시를 보여주고 종료
- `$ARGUMENTS` 가 YouTube URL 이 아니면 → 오류 메시지 출력 후 종료 (일반 URL 은 `/add-link` 사용)
- YouTube URL 형식: `youtube.com/watch?v=`, `youtu.be/`

## 실행 절차 (drop-only)

```bash
bash scripts/add-youtube.sh "$ARGUMENTS"
```

스크립트가 출력하는 완료 블록(파일명·크기·경로)을 사용자에게 그대로 보여준다.
실패 시(exit code != 0) 원인 보고 후 중단. 대체 수단으로 WebFetch 사용 금지.

완료 후 **즉시 종료**. 분석/컴파일은 사용자가 inbox에서 다듬은 뒤 별도 워크플로로 진행.

## 필수 준수

- 저장 후 `raw/` 자동 이전·`wiki/` 자동 컴파일 **절대 금지** (사용자가 inbox 다듬기 후 직접 진행)
- `inbox/` 파일명 규약은 스크립트가 강제 — 재명명 금지
- 자막 추출 실패해도 영상 설명·제목 기반 본문은 그대로 저장 (건너뜀 금지)
- 민감정보(API키·개인번호·계약가) 마스킹 필수

## 보고

스크립트가 출력하는 완료 블록을 그대로 보여준 뒤, 한 줄 다음 단계 안내:

> 다음 단계: `inbox/<파일>` 에서 내용 다듬기 → `raw/YYYY/MM/` 로 이전 → `/compile` 로 wiki 화

## 예시

```
/add-youtube https://youtu.be/abc123
/add-youtube https://www.youtube.com/watch?v=abc123
```
