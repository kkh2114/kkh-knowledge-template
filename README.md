# KKH-Knowledge — LLM 지식관리 시스템 템플릿

> Andrej Karpathy의 **LLM Wiki 패턴** 구현체. raw 입력을 LLM이 컴파일해 위키를 만들고,
> 지식 그래프로 관계를 검색하며, 사람과 LLM이 공존하고, 3년 후에도 동작하도록
> 포맷·도구·모델 독립성을 지키는 개인/팀 지식관리 시스템의 **구조 템플릿**이다.

이 저장소에는 **구조(지시서·프롬프트·스크립트·커맨드)만** 있고 지식 데이터는 없다.
클론 후 각자의 지식은 로컬(또는 개인 비공개 포크)에 쌓인다.

## 핵심 원칙 (요약 — 정본은 [AGENTS.md](./AGENTS.md))

1. **raw가 지식의 뿌리** — 지식은 `inbox → 검증 → raw → /compile → wiki` 한 방향으로만 흐른다. wiki를 직접 편집하지 않는다.
2. **모델 독립** — 절차 정본은 `_prompts/`(모델 중립). Claude Code는 `CLAUDE.md`, Gemini 등은 동일 프롬프트를 직접 실행.
3. **검증 가능한 지식만** — 출처(raw_refs) 없는 페이지 금지, 합성 지식(`llm-synthesized`)은 격리.
4. **구조만 푸시** — 이 저장소에는 템플릿 변경만 커밋한다 (.gitignore가 지식 데이터를 기계적으로 차단).

## 구조

```
AGENTS.md            지시서 정본 (모델 중립) — 가장 먼저 읽기
CLAUDE.md            Claude Code 어댑터 (슬래시 커맨드·훅·스킬 연계)
_prompts/            절차 정본 (컴파일·검증·질의 라우터·그래프 등 13종)
scripts/             자동화 (수집·watch·규모 트리거·엔티티 병합 등)
.claude/commands/    Claude Code 슬래시 커맨드 (얇은 래퍼)
.claude/settings.json  SessionStart 훅 (wiki 규모 임계치 알림)
_flow-history/       시스템 진화 이력 (변경 레코드 #0001~ — 왜 이렇게 설계됐는지)
wiki/ raw/ inbox/    지식이 쌓이는 자리 (스켈레톤만 제공, 데이터는 커밋 안 됨)
```

## 시작하기

```bash
git clone https://github.com/kkh2114/kkh-knowledge-template.git my-knowledge
cd my-knowledge
bash scripts/setup.sh         # 도구 점검·설치 자동화 (venv·의존성·그래프)
```

설치 항목별 상세와 선택 기능(watch·Telegram·Desktop MCP·Obsidian)은 **[SETUP.md](./SETUP.md)** 참조.
점검만 하려면 `bash scripts/setup.sh --check`.

Claude Code에서 이 폴더를 열면 준비 끝. 기본 워크플로:

| 하는 일 | 커맨드 |
|---------|--------|
| URL/유튜브를 inbox로 수집 | `/add-link <URL>` · `/add-youtube <URL>` |
| inbox 검토 후 raw로 이전, 위키 컴파일 | `/compile` (그래프 갱신·엔티티 병합까지 자동) |
| 지식에 질문 (구조·관계 자동 라우팅) | `/ask <질문>` |
| frontmatter 검증 / 현황 | `/validate` · `/status` |

전체 커맨드 목록과 트리거 규칙은 [CLAUDE.md](./CLAUDE.md) §2 참조.

## 설계 배경이 궁금하면

- [_flow-history/CHANGELOG.md](./_flow-history/CHANGELOG.md) — 시스템이 왜 지금 모습이 됐는지 (사고·교훈 포함 15개 변경 레코드)
- 참고 계보: Karpathy LLM Wiki 패턴 → 하네스 엔지니어링 → 루프 엔지니어링

## 라이선스·기여

- 팀 내부 사용 기준. 구조 개선은 PR로 — **지식 데이터가 포함된 PR은 받지 않는다.**
