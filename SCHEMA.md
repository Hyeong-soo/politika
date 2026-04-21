# Schema

## Event 기본 구조

모든 이벤트 파일은 `.md` (사람용) + `.jsonl` (에이전트/쿼리용) 페어로 작성.

### 파일명 컨벤션

```
events/political/{category}/{YYYY-MM-DD}_{slug}.md
events/legal/{category}/{YYYY-MM-DD}_{slug}.md
```

- `YYYY-MM-DD`: 사건 발생일 또는 법령 시행일
- `slug`: 영어 소문자 + 하이픈

## JSONL 필드

### 공통 (political_event / legal_event)

| 필드 | 타입 | 필수 | 설명 |
|---|---|---|---|
| `id` | string | ✓ | 파일명과 동일 (날짜_슬러그) |
| `type` | `political_event` \| `legal_event` | ✓ | |
| `subtype` | string | ✓ | `industrial_accident`, `enactment`, `amendment` 등 |
| `date.edtf` | string | ✓ | EDTF 형식 (`2018-12-11`, `2018`, `2018?`) |
| `date.precision` | `day` \| `month` \| `year` | ✓ | |
| `title_ko` | string | ✓ | 한국어 제목 |
| `title_en` | string | | 영어 제목 |
| `summary` | string | ✓ | 1-2 문단 요약 |
| `actors` | Actor[] | ✓ | 관련 인물/조직 |
| `caused_by` | string[] | | parent 이벤트 id 목록 (Git parent와 동기화) |
| `causes` | string[] | | 이 이벤트가 촉발한 후속 이벤트 |
| `sources` | Source[] | ✓ | 1차 자료 링크 |
| `tags` | string[] | | |
| `confidence` | `low` \| `medium` \| `high` | ✓ | |
| `status` | `draft` \| `finalized` \| `disputed` | ✓ | |

### Legal Event 추가 필드

| 필드 | 타입 | 필수 | 설명 |
|---|---|---|---|
| `law.name` | string | ✓ | 법률명 |
| `law.law_number` | string | ✓ | 법률 제XX호 |
| `law.bill_number` | string | | 의안번호 |
| `law.assembly_term` | number | | 국회 대수 |
| `law.enactment_type` | `new` \| `full_amendment` \| `partial_amendment` \| `repeal` | ✓ | |
| `effective_date.edtf` | string | | 시행일 (공포일과 다른 경우) |
| `articles_affected` | string[] | | 영향받은 조문 |

### Actor

```json
{
  "ref": "politician:kang-eunmi",
  "role": "primary_proposer"
}
```

**ref 네임스페이스**:
- `politician:` — 정치인
- `individual:` — 일반 개인 (피해자, 증언자 등)
- `org:` — 조직/기업/기관
- `group:` — 집단 (특정 노조, 시민단체 등)

**role 예시**:
- `primary_proposer`, `co_proposer` (법안)
- `victim`, `perpetrator`, `employer_principal`, `employer_subcontractor` (사건)
- `witness`, `whistleblower` (증언)
- `decision_maker`, `enforcement_agency` (집행)

### Source

```json
{
  "type": "official",
  "url": "https://www.law.go.kr/...",
  "publisher": "법제처",
  "date": "2021-01-26"
}
```

**type**: `official` | `news` | `ruling` | `report` | `academic` | `primary_record`

## 커밋 컨벤션

### Type

- `event` — 정치사건 추가
- `law` — 법률 제정/개정
- `fix` — 오류 정정
- `link` — 인과관계 수정
- `meta` — 메타데이터 업데이트
- `schema` — 스키마 변경
- `docs` — 문서 업데이트
- `chore` — 인프라/스크립트

### 메시지 형식

```
<type>(<category>): <한국어 제목>

<본문: 요약 및 맥락>

event-id: <id>
date: <사건일/시행일>
caused-by: <parent ids, comma-separated>
sources: <url, url>
confidence: <low|medium|high>
```

### Author 정책

**Legal events**:
- Git author = 주발의자 의원
- `Co-authored-by:` trailer = 공동발의자

**Political events**:
- Git author = 책임 귀속 주체 (사업주, 기관 등)
- 미확정 시: `pending:investigation@politika.local`
- 정책은 `MAINTAINER_POLICY.md` 참조

### 날짜 정책

- **events/ 하위 파일을 수정하는 커밋**: `GIT_AUTHOR_DATE` = `GIT_COMMITTER_DATE` = 사건 발생일
- **laws/ 하위 파일을 수정하는 커밋**: 법령 시행일
- **docs, schema, chore 등 메타 커밋**: 실제 커밋 시점 그대로

## 인과관계 (DAG)

Git parent 관계가 곧 인과관계.

- **일반 이벤트**: 단일 parent (시간순 직전 메인 줄기)
- **사건 → 입법 수렴**: 법률 커밋이 관련 사건 커밋들을 parent로 (octopus merge)
- **다중 원인**: 여러 parent 허용

구현은 `git commit-tree -p <parent> -p <parent> ...` 사용. 일반 `git merge`의 octopus 제약을 피하기 위함.
