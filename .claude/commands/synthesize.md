---
description: 대화 답변 → 격리 합성 지식(llm-synthesized, 검증 전) 노트 생성
argument-hint: "[답변/주제 + 근거 노트]"
allowed-tools: Read, Glob, Grep, Edit, Write, Bash
---

이 커맨드는 `_prompts/synthesize-from-dialogue.md` 의 **얇은 래퍼**다. 실제 절차·금지사항·출력 포맷은 전부 그 프롬프트를 따른다. Claude Code 고유 문법을 절차에 주입하지 말 것 (모델 독립 원칙).

## 선행 로드 (반드시 순서 유지)

1. `AGENTS.md` 전체 (특히 §3 "합성 지식 격리·비순환", `source: llm-synthesized`)
2. `_prompts/synthesize-from-dialogue.md` 전체 — 이 파일의 `## 절차` 단계를 그대로 실행
3. `wiki/_synthesis/README.md` (격리 구역 규칙)

## 인자 처리

- `$ARGUMENTS` 에 지식화할 답변/주제 + 근거 노트가 주어지면 → 그대로 합성
- 비어 있으면 → 직전 대화 답변을 후보로 제시하고, 근거 노트를 **사용자에게 확인**

## 필수 준수 (오염 방지)

- 저장 위치는 **`wiki/_synthesis/` 격리 구역만**. 정규 wiki(business/personal)에 직접 저장 금지
- frontmatter: `source: llm-synthesized` · `derived_from`(근거, 필수) · `verified: false` · `confidence`
- 본문 상단 `> ⚠️ AI 합성 — 검증 전` 배너
- **비순환**: 다른 합성 노트를 1차 근거로 인용 금지 (근거는 원본으로)
- 원본(`human-authored`/`llm-compiled`) 덮어쓰기 금지 · 자동 승격 금지
- `wiki/_synthesis/README.md` · `wiki/_changelog/YYYY-MM-DD.md` 갱신

## 보고

- 합성 요지 + 근거 매핑 표(주장 → 근거 노트) + 근거 없는 추론 항목 + 승격 방법 안내
