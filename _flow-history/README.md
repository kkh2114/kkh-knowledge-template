# Flow History Wiki

> KKH-Knowledge 시스템의 워크플로우 변경 이력을 추적하는 전용 공간.
> **회고용·롤백용·차기 프로젝트 참고용**으로 설계되었다.

## 이 위키를 언제 열어보는가

- 이 시스템이 어떻게 개선되어 왔는지 **되돌아볼 때**
- 이전 버전으로 **롤백**하거나 그 내용·범위를 확인할 때
- 비슷한 지식관리 시스템을 **새로 만들 때** 설계 참고
- `CLAUDE.md`·`_prompts/`·`scripts/` 변경 전 기존 동작 확인

**일반 운영 작업(컴파일·수집·그래프 생성) 시에는 열 필요 없다.**

## 구성

```
_flow-history/
├── README.md           ← 이 파일 (위키 진입점)
├── CHANGELOG.md        ← 시간순 타임라인 (한 줄 인덱스)
├── changes/            ← 변경 단위별 상세 기록
│   └── NNNN-YYYY-MM-DD-slug.md
└── snapshots/          ← 버전별 전체 상태 포인터
    └── v[N].md
```

## 네비게이션

| 목적 | 경로 |
|------|------|
| 최근 변경 한눈에 보기 | [CHANGELOG.md](CHANGELOG.md) |
| 특정 변경 상세 | [changes/](changes/) |
| 버전별 스냅샷 | [snapshots/](snapshots/) |

## 변경 레코드 템플릿

[changes/TEMPLATE.md](changes/TEMPLATE.md)

→ 상세 절차: [_prompts/flow-change-protocol.md](../_prompts/flow-change-protocol.md)
