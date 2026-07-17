---
description: URL 한 개를 inbox/ 로 추가 (웹 본문 추출 또는 YouTube 자막) — drop-only
argument-hint: "<URL>"
allowed-tools: Bash, Read
---

이 커맨드는 `scripts/add-link.sh` 와 `scripts/add-youtube.sh` 의 **얇은 래퍼**다. 본문 추출·메타데이터·파일명 규약은 두 스크립트를 그대로 따른다 (AGENTS.md §6, §13.1: inbox 투입 → 다듬기 → raw 이전 → /compile).

## 인자 처리

- `$ARGUMENTS` 가 비어있으면 → 사용 예시를 보여주고 종료
- `$ARGUMENTS` 가 `http://` 또는 `https://` 로 시작하는 URL 1개 → 아래 분기
- 여러 URL/비-URL 이 섞여있으면 → 사용자에게 확인 후 진행 (임의 처리 금지)

## 분기 규칙

- URL 이 `youtube.com/watch` 또는 `youtu.be/` 를 포함 → `bash scripts/add-youtube.sh "<URL>"`
- 그 외 일반 웹 URL → `bash scripts/add-link.sh "<URL>"`

두 스크립트 모두 자체적으로 검증·추출·저장·알림을 수행하므로, Claude 는 **스크립트 출력(stdout/stderr)을 그대로 사용자에게 전달**한다. 추가 가공·재요약 금지.

## 필수 준수

- `inbox/YYYYMMDD-<type>-<slug>.md` 파일명 규약은 스크립트가 강제 — 재명명 금지
- 저장 후 `raw/` 이전·`wiki/` 자동 컴파일 **금지**. 사용자가 inbox에서 다듬은 뒤 직접 `raw/` 로 이전, 별도로 `/compile` 실행
- 로그인 필요 페이지·유료 콘텐츠에서 추출이 실패해도 우회 시도 금지
- 스크립트가 실패하면 원인(네트워크/의존성/URL) 을 보고하고 종료. 대체 수단으로 `WebFetch` 를 쓰지 말 것 (본문 추출 품질·frontmatter 규약 불일치)

## 보고

스크립트가 출력하는 완료 블록(파일명·크기·단어수·경로)을 그대로 보여준 뒤, 한 줄 다음 단계 안내:

> 다음 단계: `inbox/<파일>` 에서 내용 다듬기 → `raw/YYYY/MM/` 로 이전 → `/compile` 로 wiki 화

## 예시

```
/add-link https://blog.site.kr/post/123
/add-link https://youtu.be/abc123
```
