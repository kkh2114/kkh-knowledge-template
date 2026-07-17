# CLAUDE.md — Claude Code 전용 부록

> 이 문서는 **[`AGENTS.md`](./AGENTS.md)** 를 확장한다. 충돌 시 AGENTS.md가 우선. 여기에는 Claude Code 고유 기능(Skills, MCP, 슬래시 커맨드)만 기술한다. 다른 모델(Gemini/GPT/Codex)로 교체 시 이 문서는 **무시**되고 AGENTS.md만으로 작동해야 한다.

---

## 1. Claude Code 진입 절차

1. `AGENTS.md` 전체 로드 (필수)
2. `./_prompts/` 내 템플릿 인덱스 확인
3. `.env` 로드 (경로 변수: `KKH_ROOT`, `KKH_INBOX`, `KKH_RAW`, `KKH_WIKI`, `KKH_GRAPH`, `KKH_PROMPTS`)
4. 사용자 요청 유형 판단 → §2 슬래시 커맨드 매핑

---

## 2. 슬래시 커맨드 (Claude Code 전용)

> 이 커맨드들은 Claude Code 실행 환경 전용이다. 다른 CLI에서는 해당 프롬프트(`_prompts/`)를 직접 실행한다.

| 커맨드 | 동작 | 관련 프롬프트 |
|---|---|---|
| `/compile` | `raw/` 변경분을 wiki로 컴파일 | `_prompts/compile-wiki.md` |
| `/compile <path>` | 특정 raw 파일 한 개만 컴파일 | `_prompts/compile-wiki.md` |
| `/extract-reuse <path>` | 완성 프로젝트 → 재사용 지식(lesson/playbook/asset/decision) 추출 | `_prompts/extract-reuse.md` |
| `/synthesize` | 대화 답변 → 격리 합성 지식(llm-synthesized, 검증 전) | `_prompts/synthesize-from-dialogue.md` |
| `/validate` | wiki 전체 frontmatter 검증 | `_prompts/validate-frontmatter.md` |
| `/collect-links` | Obsidian 메모의 외부 링크를 inbox/로 수집 | `_prompts/collect-links-from-obsidian.md` |
| `/add-link <URL>` | URL 1개 → inbox/ (웹·YouTube 자동 분기, **drop-only**) | `scripts/add-link.sh`, `scripts/add-youtube.sh` |
| `/add-youtube <URL>` | YouTube URL → 자막 3단계 fallback → inbox/ 저장 (**drop-only**, 컴파일 분리) | `scripts/add-youtube.sh` |
| `/graphify` | Graphify 스킬 호출 (wiki 50+ 축적 후) | (skill: graphify) |
| `/graphify-update` | wiki/ 그래프 증분 갱신 (캐시 활용, 신규 파일만 재추출) | `.claude/commands/graphify-update.md` |
| `/graphify-query <질문>` | 지식 그래프에 질문 → 관계 기반 답변 (query/path/explain) | `_prompts/graphify-query.md` |
| `/ask <질문>` | 질문 자동 분류 → 구조(본문)·관계(그래프)·하이브리드 검색 라우팅 | `_prompts/knowledge-query.md` |
| `/status` | 최근 변경·컴파일 현황 요약 | `_prompts/status-report.md` |
| `/new-topic <주제> [domain]` | raw 없이 새 wiki 페이지 생성 | `_prompts/new-topic.md` |
| `/rename-move <old> <new>` | wiki 페이지 이동 + 위키링크 일괄 갱신 | `_prompts/rename-move.md` |

> 모든 커맨드는 `.claude/commands/*.md` 에 등록되어 있으며, 각 파일은 `_prompts/` (또는 `scripts/`) 의 얇은 래퍼다. 절차·금지사항 수정은 `_prompts/` 에서만 하면 모든 모델에 동시 반영된다.

---

## 3. 하네스 스킬 연계

이 프로젝트는 하네스 패턴(Planner → Generator → Evaluator → Chairman)으로 구축된다.
Claude Code 환경에서 다음 스킬을 활용한다:

| 스킬 | 역할 | 위치 |
|---|---|---|
| `harness-designer-workspace` | 상위 메타 설계 (Layer 1) | 전역 |
| `cartesian-review` | Evaluator PASS 후 5렌즈 최종 검증 | 전역 |
| `graphify` | wiki 축적 후 관계 그래프 생성 | 전역 |

**타 모델 사용 시**: 이 스킬들은 무시되고, 동등한 수작업 절차를 사용자가 수동 진행한다.

---

## 4. MCP 사용 방침

- MCP 서버(`context7`, `playwright`, `kipris` 등)는 **조사·검증 용도로만** 사용
- MCP 호출 결과를 wiki에 저장 시 반드시 `source: llm-compiled` + `raw_refs`에 URL·쿼리 기록
- MCP 자체에 **wiki 데이터 저장 금지** (외부 서비스 중단 시 손실 방지)

---

## 5. watch 스크립트 (fswatch)

### 5.1 위치
```
scripts/watch.sh            ← fswatch 구동 스크립트 (Step 6 Generator에서 생성)
scripts/notify-compile.sh   ← 디바운스 후 알림 출력
```

### 5.2 구동
```bash
# 터미널에서 수동 실행
./scripts/watch.sh

# 또는 Claude Code 세션에서
bash scripts/watch.sh
```

### 5.3 동작 요약
- `fswatch -l $KKH_WATCH_DEBOUNCE $KKH_RAW` 로 raw/ 감시
- 변경 감지 시 `osascript` 알림 + 콘솔 메시지
- **자동 LLM 호출 금지**. 사용자가 `/compile` 결정

> 상세 스크립트는 Step 6에서 생성.

---

## 6. Claude 고유 최적화

### 6.1 장문 컨텍스트 활용
- 1M 컨텍스트(Opus 4.7)일 때만 wiki 전체를 한 컨텍스트에 올려 구조 리팩터 수행
- 일반 세션에서는 관련 파일만 선택적 로드 (토큰 절약)

### 6.2 Sub-agent 활용
- 컴파일·검증·리뷰는 `Explore`, `code-analyzer` 등 전용 subagent로 분리
- 메인 컨텍스트 오염 최소화

### 6.3 Prompt Caching
- `_prompts/` 템플릿은 자주 재사용 → Claude Code가 자동 캐싱하도록 템플릿 상단에 고정 헤더 배치

---

## 7. 금지 사항 (Claude 한정 보강)

- **`wiki/**/*.md` 를 Edit/Write 로 직접 수정 금지** ⭐ — AGENTS.md §0.1 "raw 가 지식의 뿌리". 고칠 내용은 `inbox/` 초안 → 사용자 검증 → `raw/` 이전 → `/compile`. 기존 raw 는 불변이므로 보강 시 **새 raw 파일 추가**. 구조용 파일(README·index·`_changelog`·재사용 카탈로그)은 컴파일 절차의 일부라 예외. 그 외 직접 수정이 꼭 필요하면 **사용자에게 이유를 말하고 승인**받을 것
- Claude Artifact에 wiki 저장 금지 (데이터는 `wiki/*.md` 파일에만)
- `CLAUDE.md`에 기술된 Claude 고유 문법을 `_prompts/` 템플릿에 혼입 금지
- Claude 모델 버전 업데이트 시 AGENTS.md 수정 불필요. 이 문서만 갱신

---

## 8. 자동 호출 스킬 트리거

아래 조건 중 하나라도 해당하면 다른 작업 전에 즉시 Skill 도구를 호출한다.

### add-youtube (자동 호출)
- 트리거 1: 사용자가 `/add-youtube` 로 시작하는 메시지를 보낼 때
- 트리거 2: 사용자 메시지에 YouTube URL(`youtu.be/` 또는 `youtube.com/watch`) 만 포함되고 다른 의도(질문·분석 요청 등)가 없을 때

```
→ Skill 도구 호출: skill: "add-youtube", args: "<URL>"
```

**다른 작업보다 먼저, 설명 없이 즉시 실행한다.**

### knowledge-query (자동 적용)
- 트리거: 사용자 메시지가 **위키 지식에 대한 질문**이고(질문의 개념이 `wiki/index.md` 주제와 겹침), 다른 작업 의도(컴파일·수집·수정·설정 등)가 없을 때
- 동작: `_prompts/knowledge-query.md` 라우팅 절차를 적용해 구조·관계·하이브리드 검색으로 답변
- **과잉 발동 금지**: 작업 지시("컴파일해줘", "수정해줘"), 일반 대화, 코드·시스템 질문에는 발동하지 않는다. 위키 질문인지 애매하면 "위키에서 찾아볼까요?" 한 줄로 확인 후 진행

---

## 9. 플로우 변경 추적 (선별 기록)

"주요 운영 시스템의 변화"가 있을 때만 기록한다. 일반 컴파일·수집·그래프 작업은 기록 불필요.

**기록 대상**: `CLAUDE.md`·`AGENTS.md` 핵심 원칙, `_prompts/` 절차·규칙, `scripts/` 핵심 로직, `.claude/commands/` 흐름 변경.  
**기록 불필요**: 문구 정정, 포맷팅, wiki 페이지 생성, raw 파일 추가.

| 용도 | 참조 파일 |
|------|----------|
| 변경 기록 절차·판단 기준 | → [`_prompts/flow-change-protocol.md`](./_prompts/flow-change-protocol.md) |
| 변경 이력 위키 진입점 | → [`_flow-history/README.md`](./_flow-history/README.md) |

---

## 10. 참조
- 상위 지시서: [AGENTS.md](./AGENTS.md)
