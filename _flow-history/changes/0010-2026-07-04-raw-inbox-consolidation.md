# 0010 raw/inbox legacy → raw/YYYY/MM 통합

## 메타
- **번호**: 0010
- **일시**: 2026-07-04
- **변경자**: 김길호 (Claude Code 세션)
- **영향 범위**: major (디렉토리 계약 변경 + 45개 페이지 참조 수정)
- **이전 버전**: v9
- **새 버전**: v10

## 동기 (Why)

`raw/inbox/` 는 0005에서 "legacy, 경로 그대로 보존"으로 남겨졌으나, 실질적으로 raw 시스템의 일부(불변 원본)였다. 루트 `inbox/`(현재 staging)와 이름이 겹쳐 혼동을 유발했고, 옛 Obsidian 설정 찌꺼기(약 13M)까지 안고 있었다. raw 를 날짜별 단일 체계(`raw/YYYY/MM/`)로 통일해 혼동을 없앤다.

## 변경 내용 (What)

### 이동·정리
| 대상 | 처리 |
|------|------|
| `raw/inbox/*.md` 23개 | 파일명 날짜로 `raw/YYYY/MM/` 편입 (2021/01·2025/09·2025/11·2026/01·2026/04·2026/05), 날짜 없는 3개는 `raw/misc/` |
| 45개 wiki 페이지 `raw/inbox/...` 참조 | 새 경로로 일괄 수정 (23개 콘텐츠 파일) |
| 본문 언급 2건 (n8n·MCP의 "raw/inbox/" 개념) | 현재 `inbox/` 로 정정 |
| 찌꺼기 `.obsidian`(11M)·`.smart-env`·`.smtcmp_json_db`·`_templates`·vector_db.tar.gz | 제거 |
| `raw/inbox/` 폴더 | 완전 제거 |
| `AGENTS.md §1` | 디렉토리 계약 갱신 (raw/inbox 항목 → raw/YYYY/MM·misc 통합 명시) |

### 보존 (의도적으로 안 고침)
- `_changelog/*` 의 `raw/inbox/...` 언급 = 당시 컴파일 사실의 **역사 기록**. 그대로 둔다.

## 기대 효과
- raw 가 날짜별 단일 체계로 통일 → inbox(현재)/raw(확정) 혼동 제거.
- 13M 찌꺼기 제거로 저장소 경량화.

## 리스크 및 완화
| 리스크 | 완화 |
|--------|------|
| 참조 깨짐 | 이동 후 콘텐츠 페이지 raw_ref 잔여 0 검증 (역사기록·1건 기삭제 제외) |
| 되돌리기 | git 이력으로 파일 이동·수정 복원 가능 |

## 미해결 (별도 처리 필요)
- `wiki/personal/llm-wiki-패턴.md` 의 `raw/inbox/20260421-link-llm-wiki.md` 참조 = **원본이 세션 전 이미 삭제됨**(git D). 이동 불가한 dangling ref. 사용자 결정 대기(제거 / git 복원 후 편입).

## 검증 방법
- `grep -rn "raw/inbox/" wiki --include="*.md"` → 콘텐츠 페이지 잔여 없음(위 1건·`_changelog` 역사기록 제외).
- 이동 타깃 23개 전부 존재 확인.

## 관련 자료
- 선행: 0005 (inbox/raw 분리)
