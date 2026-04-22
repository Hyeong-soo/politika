# AGENTS.md

AI 에이전트가 이 저장소를 탐색·쿼리·기여할 때 참고하는 가이드.

## 저장소 구조

```
events/
  political/{category}/{YYYY-MM-DD}_{slug}.{md,jsonl}
  legal/{category}/{YYYY-MM-DD}_{slug}.{md,jsonl}
laws/
  {law_name}.md           # blame 타겟 - 조문 단위 라인
  {law_name}.jsonl        # 조문별 메타
actors/
  politicians.jsonl
  individuals.jsonl
  organizations.jsonl
```

## 자주 쓰는 쿼리

### "이 법 조항 누가 만들었나"

```bash
git blame laws/osha.md
# 각 라인의 마지막 수정 커밋 → author = 발의자 의원
```

### "특정 사건과 관련된 법률은?"

```bash
# 사건의 commit SHA 확인
EVENT_SHA=$(git log --all --grep="김용균" --format="%H" | head -1)

# 그 커밋을 parent로 갖는 후속 커밋 찾기
git log --all --ancestry-path ${EVENT_SHA}..HEAD
```

### "특정 의원의 입법 이력"

```bash
git log --all --author="강은미" --oneline
```

### "특정 법률의 원인 사건들"

```bash
# 법률 커밋의 parent들이 원인 사건
LAW_SHA=$(git log --all --grep="중대재해처벌법" --format="%H" | head -1)
git log -1 --format="%P" "$LAW_SHA"  # parent SHAs
```

### "인과 체인 전체 조회"

```bash
# 특정 커밋까지의 모든 조상 (DAG 역추적)
git log --oneline --ancestry-path <커밋SHA>
```

### "가장 많은 사건을 일으킨 주체"

```bash
git shortlog -sn --all
```

## 기여 프로토콜

에이전트가 Issue/PR을 생성할 때는 `CONTRIBUTING.md`의 플로우를 따르되, 다음을 추가로 준수:

### 커밋 메시지 메타데이터

에이전트가 만든 커밋은 메시지 말미에 표시:

```
...본문...

agent: <agent-name>
agent-version: <version>
confidence: <low|medium|high>
review-required: <true|false>
sources-verified: <count>
```

### 자동 승인 범위

`MAINTAINER_POLICY.md`의 `auto_merge_allowed` 규칙 준수. 요약:

- ✓ 1차 자료 소스 링크 추가
- ✓ 오타/포맷 정리
- ✓ 공식 API 기반 메타데이터 업데이트 (국회 API, 법제처 API)
- ✗ 신규 사건 생성 (draft PR로만)
- ✗ 인과관계 추가/변경 (draft PR로만)
- ✗ author 변경 (draft PR로만)

### Issue Triage

들어온 Issue를 처리할 때:

1. **중복 체크**: 기존 이벤트와 유사도 검사
2. **소스 검증**: URL 접근 가능한지, 신뢰도 있는 매체인지
3. **스키마 변환**: 자연어 제보를 SCHEMA.md 구조로 매핑
4. **관련 이벤트 식별**: `caused_by` 후보 찾기
5. **draft PR 생성**: 위 내용 포함, 인간 리뷰 요청 라벨 부착

### 금지 사항

- 커밋 메시지나 파일 내용에 학습 데이터에서 유추한 "사실"을 출처 없이 넣지 않음
- 재판 진행 중 사건의 author를 특정 개인으로 지정하지 않음
- 한 Issue로 여러 건의 사건을 묶지 않음 (1 issue = 1 event)
