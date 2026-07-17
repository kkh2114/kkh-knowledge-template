# _synthesis — 합성 지식 격리 구역

> **용도**: AI 대화로 여러 지식을 연결·추론해 만든 **2차 지식**(`source: llm-synthesized`)을 정규 wiki와 분리해 모아 두는 격리 구역. 검증 전까지 원본(business/personal)과 섞이지 않게 한다. 원본 오염·왜곡·순환(모델 붕괴)을 막는 안전장치다.
>
> 규칙 정본: AGENTS.md §3 "합성 지식 격리·비순환". 생성 절차: `_prompts/synthesize-from-dialogue.md` (또는 `/synthesize`).

## 이 구역의 페이지가 지켜야 할 것
- `source: llm-synthesized` · `derived_from:`(근거 노트, 필수) · `verified: false`(기본) · `confidence:`
- 본문 상단 배너: `> ⚠️ AI 합성 — 검증 전.`
- **비순환**: 다른 합성 노트를 1차 근거로 인용하지 않는다. 근거는 원본(`llm-compiled`/`human-authored`)으로.
- **불가침**: 원본 파일을 수정·덮어쓰지 않는다.

## 승격 (검증 후)
사람이 검증하면 `verified: true` 로 올리고, 정규 지식으로 쓸 경우 `wiki/<domain>/` 로 이동 + `source` 를 `human-authored`(또는 `mixed`)로 상향한다. `derived_from` 은 추적성을 위해 유지.

## 목록
> `/synthesize` 로 합성 노트를 만들 때마다 아래에 `[[노트]] — 한줄 (verified: true/false)` 추가.

- [[graphify-옵시디언-검증커맨드-Q&A]] — Graphify 역할·Obsidian 그래프와의 관계, /validate 정체, 하네스 내력, wiki→graph 데이터 흐름, /graphify-query 추가 (2026-06-25 문답) (verified: false)
- [[개인-조직-지식인프라-확장-로드맵]] — 개인 공장 → MCP로 조직 공유 인프라 확장(템플릿 배포·출력 레이어·MCP 판단기준) 3단계 로드맵 (2026-06-29 문답) (verified: false)
- [[MCP-원격지식서버-구축가이드]] — 원격서버 보관+목록 노출+온디맨드 다운로드·캐시 표출 MCP 구축 상세 설계(도구 API·구축단계·보안·검증) (2026-06-29 요청) (verified: false)
- [[MCP-구축-실습-따라하기]] — 초보자 STEP 0~7 따라하기(GitHub 원격→Python FastMCP 서버→목록/다운로드/캐시→Claude Desktop 등록). 코드는 공식 SDK 근거 (2026-06-29 요청) (verified: false)
- [[TOC-사업적용-프로세스청사진]] — 제약이론을 건설·인테리어·공공조달 사업 + 프로세스 청사진(드럼-버퍼-로프·스루풋 게이트·5단계 루프)에 적용한 시사점 (2026-07-04 문답) (verified: false)
