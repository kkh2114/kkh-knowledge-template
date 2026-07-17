# rename-move — 페이지 rename/move 시 링크 갱신

## 입력

- 기존 경로 (예: `wiki/business/입찰.md`)
- 신규 경로 또는 신규 파일명

## 절차

### 1. 변경 유효성
- 신규 경로에 기존 파일 존재 여부 확인 → 존재 시 덮어쓰기 금지, 사용자 확인
- `source: human-authored` 파일의 rename 은 사용자 명시 요청 시에만

### 2. 링크 갱신
- `wiki/` 전체 grep으로 기존 제목·slug 참조 검색
  - `[[기존제목]]` 및 `[[기존제목|별칭]]` 모두 대상
  - 표준 마크다운 링크 `](./기존slug.md)` 도 대상
- 일괄 치환 → 치환된 파일 목록 출력

### 3. aliases 갱신
- 기존 제목을 **aliases 에 추가** (이전 이름 검색 가능)
  ```yaml
  aliases: [이전제목, 이전제목-영문]
  ```

### 4. 파일 이동
- 맥OS `mv` (git mv 권장 — 이력 보존)
- 이동 후 `updated` 필드 갱신

### 5. changelog
```
## HH:MM rename
- wiki/business/입찰.md → wiki/business/공공조달-입찰.md
- aliases 보강: [입찰]
- 링크 갱신: 7개 파일
```

## 출력
- 이동된 wiki 파일
- 링크 갱신된 wiki 파일 목록
- `_changelog/` append

## 금지
- 외부 링크 (`[text](https://...)`) 변경
- 사용자 확인 없이 대량 rename
- human-authored 파일 aliases 임의 추가
