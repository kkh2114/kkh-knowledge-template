# new-topic — 새 wiki 페이지 신규 생성

> raw 없이, 사용자 아이디어·대화에서 직접 wiki 페이지를 시작할 때 사용.

## 입력

1. 주제 (한국어 제목 후보)
2. 도메인 (`business` | `personal`)
3. 초안 내용 또는 키워드
4. 관련 페이지 (있으면)

## 절차

### 1. 중복 확인
- `wiki/<domain>/` 내 동일·유사 제목 검색
- 중복이면 사용자에게 알림 → 병합 / 별도 생성 / 취소 선택

### 2. slug 결정
- 한국어 제목 그대로 사용 (공백은 `-`)
- 예: "공공조달 적격심사" → `공공조달-적격심사.md`

### 3. 파일 생성
경로: `wiki/<domain>/<slug>.md`

frontmatter:
```yaml
---
title: "공공조달 적격심사"
description: "English 1-2 sentence LLM hint: what it covers + when to reference."
source: llm-compiled           # 또는 human-authored (사용자 작성 의도면)
domain: business
tags: [공공조달, 적격심사]
aliases: []
created: 2026-04-23
updated: 2026-04-23
raw_refs: []
related: []
model_used: claude-opus-4.x
compile_version: 1
---
```

### 4. 본문 스켈레톤
```markdown
# 공공조달 적격심사

## 개요
<1~2문장 요약>

## 핵심 내용
- <항목 1>
- <항목 2>

## 관련 개념
- [[연관페이지]]

## 참고
- (raw 파일이 생기면 raw_refs 에 추가)
```

### 5. 관련 페이지 상호링크 제안
- `related` 필드에 연관 페이지 지정
- 연관 페이지 본문에도 이 페이지 `[[링크]]` 삽입 제안

### 6. changelog + 인덱스
- `wiki/_changelog/YYYY-MM-DD.md` 에 "신규: wiki/..." 기록
- `wiki/index.md` 카탈로그의 해당 도메인 그룹에 한 줄 추가 + 상단 "현황" 카운트 갱신

## 출력
- 신규 `wiki/**/*.md` 파일 1개
- `_changelog/` append
- 사용자에게 파일 경로 + 다음 단계 안내

## 금지
- 사용자 확인 없는 중복 생성
- `source: human-authored` 를 LLM이 임의로 설정 (사용자가 명시 요청한 경우만)
