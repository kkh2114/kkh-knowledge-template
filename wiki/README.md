# wiki/ — 지식 베이스 (Obsidian 볼트)

이 폴더는 **Obsidian 볼트 루트**다. Obsidian 앱에서 이 폴더를 볼트로 지정한다.

## 구조

```
wiki/
├── business/      ← 업무 도메인 (건설·인테리어·공공조달)
├── personal/      ← 개인 도메인 (독서·취향·건강 등)
├── _changelog/    ← 일자별 컴파일·편집 이력
├── .obsidian/     ← Obsidian 설정 (일부는 .gitignore 대상)
└── README.md      ← 이 파일
```

## frontmatter 표준 (AGENTS.md §3 참조)

모든 wiki 페이지는 다음 frontmatter 포함:

```yaml
---
title: "페이지 제목"
description: "English 1-2 sentence LLM hint: what + when to reference"  # llm-compiled·mixed 필수, human-authored 선택
source: llm-compiled              # llm-compiled | human-authored | mixed
# 외부 콘텐츠(유튜브·책·기사 등)일 경우 선택 평탄 필드 추가:
# category: "유튜브"
# channel: "<채널·저자·출판사>"
# url: "<주 URL>"
# upload_date: YYYY-MM-DD
# duration: "<N분 M초>"
domain: business                  # business | personal
tags: [태그1, 태그2]
aliases: [대체명1]
created: 2026-04-23
updated: 2026-04-23
raw_refs:
  - raw/2026/04/....pdf
related: [다른페이지]
model_used: claude-opus-4.x
compile_version: 1
---
```

## 사람+LLM 편집 규칙 (시나리오 ⑤-B)

| source | 의미 | LLM 동작 |
|---|---|---|
| `llm-compiled` | LLM 생성·유지 | 재컴파일 시 **덮어쓰기 가능** |
| `human-authored` | 사람 작성 | **덮어쓰기 절대 금지** |
| `mixed` | 혼합 | `<!-- human -->...<!-- /human -->` 구간은 보존, 나머지 갱신 가능 |

## 링크 규칙

- Obsidian 위키링크 `[[페이지명]]` 사용 (볼트 내부)
- 외부 리소스는 표준 마크다운 `[text](url)` 사용
- 별칭이 있는 페이지는 `[[실제파일명|표시명]]` 형식 권장

## 파일 명명

- **한국어 그대로** 사용 (Obsidian은 한글 파일명 정상 지원)
- 슬래시 대신 `-` 또는 `_` 사용
- 중복 가능성 있는 제목은 도메인/주제 접두사로 분리
  - 예: `공공조달-적격심사.md`, `인테리어-마감재-석재.md`

## Obsidian 플러그인 (시나리오 ⑩-A)

- **Smart Connections** — 로컬 임베딩 기반 관련 노트 추천 (OpenAI 또는 Ollama)
- 설정 파일 `.obsidian/plugins/smart-connections/` 은 볼트별 유지
- `.obsidian/workspace.json` 등 개인 작업 상태는 `.gitignore` 처리됨

## 금지 사항

- API 키 · 비밀번호 등 민감정보 본문 저장
- Obsidian 고유 문법만으로 작성 (다른 마크다운 뷰어에서 깨지지 않도록)
- 업무 민감 문서에 `source: llm-compiled` 사용 시 [[_sensitive|민감정보 취급 규정]] 준수
