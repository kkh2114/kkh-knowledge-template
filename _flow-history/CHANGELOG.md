# Flow Changelog — KKH-Knowledge 워크플로우 변경 타임라인

> 시간순 인덱스 (최신이 위). 한 줄 요약만 기재. 상세는 `changes/` 참조.

## 2026

- **2026-07-17** · 그래프 엔티티 병합 후처리 — 파일별 노드 ID로 인한 파편화를 갱신 때마다 자동 통합 (`scripts/merge-graph-entities.py`, graphify-update Step 8.5). 실측: 컴포넌트 26→14, 루프↔하네스 미연결→9홉. 상세: [changes/0015-2026-07-17-entity-merge-postprocess.md](changes/0015-2026-07-17-entity-merge-postprocess.md)
- **2026-07-17** · 지식 질의 라우터(/ask) — 질문을 자동 분류해 구조(본문)·관계(그래프)·하이브리드 검색으로 라우팅. 위키 주제 질문이면 자동 적용(과잉 발동 금지 규칙 포함). 상세: [changes/0014-2026-07-17-knowledge-query-router.md](changes/0014-2026-07-17-knowledge-query-router.md)
- **2026-07-17** · wiki 규모 임계치 알림 훅 — 세션 시작 시 페이지 300개·index 150줄 도달 점검, 도달 시 CMDS 보류 선택지(index 분할·STATIC/DYNAMIC·precedence 등) 자동 안내 (7일 스누즈). 상세: [changes/0013-2026-07-17-scale-trigger-hook.md](changes/0013-2026-07-17-scale-trigger-hook.md)
- **2026-07-17** · /compile 에 지식 그래프 증분 갱신 통합 — wiki 변경 시 컴파일 마지막 단계로 `/graphify-update` 자동 실행 (스킵·실패 격리 규칙 포함). 수동 그래프 갱신 단계 소멸. + graphify-update.md 사문화 경로 복구. 상세: [changes/0012-2026-07-17-compile-graphify-integration.md](changes/0012-2026-07-17-compile-graphify-integration.md)
- **2026-07-17** · ⭐ **근본 원칙 명문화 — raw 가 지식의 뿌리, wiki 직접 수정 금지**. AGENTS.md Essential **0번**(최상단) + §0.1 신설: 지식은 `inbox → 검증 → raw → compile → wiki` **한 방향**으로만 흐르고 `wiki/**/*.md` 는 직접 편집하지 않는다. 보호 우선순위 `raw > wiki > graph`. compile-wiki 금지사항·CLAUDE.md §7 에도 배치. 계기: 강의안을 wiki 에서 직접 v1→v6 수정해 **raw 근거·changelog 가 통째로 누락된 사고**. 상세: [changes/0011-2026-07-17-raw-as-root-no-direct-wiki-edit.md](changes/0011-2026-07-17-raw-as-root-no-direct-wiki-edit.md)
- **2026-06-06** · raw/ 하위 폴더 명문화 — AGENTS.md §1에 `raw/inbox/`(legacy) 명시 + 빈 `raw/archive/` 삭제 + 사문화 참조 2곳 정리. 상세: [changes/0008-2026-06-06-raw-subfolder-cleanup.md](changes/0008-2026-06-06-raw-subfolder-cleanup.md)
- **2026-06-05** · 합성 지식 격리(source: llm-synthesized + wiki/_synthesis/ + derived_from·verified + 비순환 규칙). 대화 답변의 원본 오염·왜곡·순환 방지. 상세: [changes/0007-2026-06-05-synthesized-knowledge-quarantine.md](changes/0007-2026-06-05-synthesized-knowledge-quarantine.md)
- **2026-06-05** · 외부 콘텐츠 frontmatter 평탄화(YouTube 우선) — `youtube:` 중첩 → `category`·`channel`·`url`·`upload_date`·`duration` 평탄 필드. Obsidian Properties UX 개선. 상세: [changes/0006-2026-06-05-flatten-external-content-fields.md](changes/0006-2026-06-05-flatten-external-content-fields.md)
- **2026-06-04** · inbox/raw 분리 — inbox(편집 가능 staging)를 raw(확정·불변)에서 떼어내 사용자 의도대로 정렬. /add-youtube drop-only 전환. 상세: [changes/0005-2026-06-04-inbox-raw-separation.md](changes/0005-2026-06-04-inbox-raw-separation.md)
- **2026-06-04** · 재사용 분류(reuse_type: lesson/playbook/asset/decision) 도입 + extract-reuse 프롬프트·카탈로그. 완성 프로젝트 지식 자산화. 상세: [changes/0004-2026-06-04-reuse-classification.md](changes/0004-2026-06-04-reuse-classification.md)
- **2026-05-24** · validator index 교차 점검 + AGENTS.md Essential 섹션 + changelog 서사화. 상세: [changes/0003-2026-05-24-validator-crosscheck-essential-changelog.md](changes/0003-2026-05-24-validator-crosscheck-essential-changelog.md)
- **2026-05-24** · description 필드 표준 편입 + index.md 카탈로그 도입 (CMDS 벤치마크 반영). 상세: [changes/0002-2026-05-24-description-field-and-index.md](changes/0002-2026-05-24-description-field-and-index.md)
- **2026-04-23** · v1 초기 빌드 — KKH-Knowledge 시스템 구축. 상세: [changes/0001-2026-04-23-initial-system.md](changes/0001-2026-04-23-initial-system.md)

## 버전 인덱스

| 버전 | 도입일 | 핵심 특징 | 스냅샷 |
|------|--------|----------|--------|
| v1 (현재) | 2026-04-23 | raw→wiki→graph 파이프라인, 10개 슬래시 커맨드 | [snapshots/v1.md](snapshots/v1.md) |
