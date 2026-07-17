# collect-links-from-obsidian — Obsidian 메모의 외부 링크를 inbox/로 수집

> 시나리오 ⑦-B: 자동 감지 비활성. 이 프롬프트로 수동 트리거.

## 입력

- `$KKH_WIKI` (Obsidian 볼트) 내 최근 편집된 `.md` 파일
- (선택) 수집 기간 (기본: 최근 7일)

## 절차

### 1. 대상 선정
- `wiki/**/*.md` 중 `updated >= (오늘 - 7일)` 인 파일
- 또는 사용자 지정 파일 목록

### 2. 외부 링크 추출
각 파일 본문에서:
- 표준 마크다운 링크 `[text](https?://...)` 패턴 매칭
- 내부 위키링크 `[[...]]` 는 제외
- 중복 URL 제거 (이미 `inbox/` 또는 `raw/inbox/`(legacy) 에 있으면 skip)

### 3. 본문 수집 여부 확인
- 사용자에게 URL 목록 제시 → 수집할 URL 선택 (체크박스 형식)
- 수집 대상 URL만 다음 단계 진행

### 4. 본문 다운로드 (모델별 선택)
- **Claude Code + WebFetch**: 직접 가져오기 가능
- **Gemini CLI + 웹 도구**: 동등 기능 사용
- **도구 없음**: 사용자에게 수동 복사 요청

### 5. inbox/ 에 저장
각 URL에 대해:
```
inbox/YYYYMMDD-<slug>.md
```
파일 frontmatter:
```yaml
---
source_url: "https://..."
source_date: 2026-04-23
ingested_at: 2026-04-23
original_format: html
referenced_in: wiki/business/공공조달-적격심사.md
---
```
본문: 본문 텍스트 추출 (광고·네비게이션 제거)

### 6. 보고
- 추출된 URL 수, 수집된 파일 수, 건너뛴 URL (이유 포함)
- inbox/ 경로 요약

## 출력

- `inbox/*.md` 신규 파일
- 수집 보고서 (사용자에게 markdown 출력)

## 금지

- 로그인 필요 페이지·유료 콘텐츠 자동 우회
- robots.txt 위반 수집
- 수집한 본문을 wiki에 즉시 반영 (반드시 `/compile` 별도 단계 거침)
- 사용자 선택 없이 전체 URL 일괄 수집
