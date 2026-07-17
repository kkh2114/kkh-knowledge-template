# _prompts/ — 재사용 프롬프트 템플릿 (모델 독립)

이 폴더의 모든 템플릿은 **plain markdown** 이며 Claude/Gemini/GPT/Codex 어느 것에서든 그대로 복사·실행 가능해야 한다.

## 작성 규칙

1. 특정 모델 고유 문법 금지
   - ❌ Claude `<thinking>` 태그
   - ❌ OpenAI function calling JSON 스키마
   - ❌ Gemini 멀티모달 전용 문법
2. 모든 경로 변수는 `$KKH_*` 환경변수 참조 (예: `$KKH_RAW`, `$KKH_WIKI`)
3. 템플릿 상단에 `## 입력`, `## 절차`, `## 출력` 3섹션 필수
4. 한국어 사용자 대화 전제

## 인덱스

| 파일 | 용도 | Claude Code 대응 커맨드 |
|---|---|---|
| [compile-wiki.md](./compile-wiki.md) | raw/ 변경분을 wiki로 컴파일 | `/compile` |
| [extract-reuse.md](./extract-reuse.md) | 완성 프로젝트 → 재사용 지식(lesson/playbook/asset/decision) 추출 | `/extract-reuse` |
| [synthesize-from-dialogue.md](./synthesize-from-dialogue.md) | 대화 답변 → 격리 합성 지식(llm-synthesized, 검증 전) | `/synthesize` |
| [validate-frontmatter.md](./validate-frontmatter.md) | wiki frontmatter 스키마 검증 | `/validate` |
| [collect-links-from-obsidian.md](./collect-links-from-obsidian.md) | Obsidian 메모의 외부 링크 수집 | `/collect-links` |
| [status-report.md](./status-report.md) | 최근 활동 요약 | `/status` |
| [new-topic.md](./new-topic.md) | 새 wiki 페이지 신규 생성 | (직접 실행) |
| [rename-move.md](./rename-move.md) | 페이지 rename/move 시 링크 갱신 | (직접 실행) |

## 타 모델 사용 절차

```
1. _prompts/<해당파일>.md 전체 복사
2. 대상 모델 채팅창에 붙여넣기
3. `## 입력` 섹션 하단에 실제 입력 추가
4. 모델 응답 확인 후 wiki/ 수동 반영
```
