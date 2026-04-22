# Contributing

## Issue로 제보하기

기여의 가장 쉬운 방법은 Issue입니다. 템플릿을 따라주세요.

- **신규 사건 제보**: 관련 법률과의 연결, 1차 자료 링크 포함
- **정정 요청**: 기존 이벤트의 사실 오류
- **인과관계 제안**: 사건 A가 법 B의 원인이라는 주장 + 근거
- **author 변경 제안**: 책임 귀속에 대한 이견 + 근거

Issue만 올려주셔도 메인테이너(또는 추후 에이전트)가 검토·반영합니다.

## PR로 직접 기여

### 1. 스키마 준수

- `SCHEMA.md` 필수 필드 누락 없이
- 1차 자료 링크 최소 2개 이상
- `confidence: high`는 공식 출처·판결문 등 확정 자료가 있을 때만

### 2. 커밋 방식

**사건/법령 커밋은 plumbing 사용**. 일반 `git commit`이 아니라:

```bash
# 필요한 파일을 스테이징
git add events/political/labor-safety/2020-10-11_example.md

# tree 만들기
TREE=$(git write-tree)

# parent 지정 (인과관계 있는 선행 이벤트의 SHA)
PARENT=<선행 커밋 SHA>

# 날짜와 author 설정
export GIT_AUTHOR_DATE="2020-10-11T09:00:00+0900"
export GIT_COMMITTER_DATE="2020-10-11T09:00:00+0900"
export GIT_AUTHOR_NAME="책임 주체명"
export GIT_AUTHOR_EMAIL="slug@politika.local"

# 커밋 생성
NEW=$(git commit-tree "$TREE" -p "$PARENT" -m "event(category): 제목

event-id: 2020-10-11_example
...")

# 브랜치 이동
git update-ref refs/heads/your-branch "$NEW"
```

스크립트화된 헬퍼는 `scripts/add_event.py` 참조.

### 3. 금지 사항

- `git commit --amend`로 multi-parent commit 수정 금지 (parent 손실)
- `git merge` (일반) 대신 `commit-tree` 사용
- 재판 진행 중 사건에 `confidence: high`, 확정적 author 부여 금지
- 익명 제보만 근거로 한 author 변경 금지

### 4. 리뷰 기준

- **사실성**: 1차 자료 확인 가능
- **일관성**: 기존 그래프와 모순 없음
- **편향성**: 한쪽 정치 진영에 치우친 author 선택 아닌지
- **법적 안전성**: 명예훼손 소지 점검

## Author 정책 요약

자세한 내용은 `MAINTAINER_POLICY.md`.

| 상황 | Author |
|---|---|
| 법안 — 의원 발의 | 주발의자 + 공동발의자 |
| 법안 — 정부 제출 | 소관 부처 |
| 법안 — 위원장 대안 | 소관 상임위원장 |
| 사건 — 확정판결 있음 | 판결에 따른 책임 주체 |
| 사건 — 재판 중 | `pending:investigation@politika.local` |
| 사건 — 구조적 (시스템 귀책) | `systemic:<subtype>@politika.local` |
| 사건 — 다수 책임 | primary author + `Co-authored-by:` |
