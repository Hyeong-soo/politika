# Maintainer Policy

이 문서는 어떤 변경이 자동 병합 가능하고 어떤 변경이 인간 리뷰를 필요로 하는지 정의합니다.

## 원칙

1. **1차 자료 우선**: 언론 보도보다 판결문/공공데이터/공식 문서 우선.
2. **확정판결 우선**: 미확정 사안은 `pending:` author, `confidence: low|medium`.
3. **투명성**: 모든 편집은 git history로 추적 가능해야 함.
4. **중립성**: 정치 진영 중 한쪽만 다루지 않음. 반대 진영 유사 사안도 같은 기준으로 수록.
5. **수정 가능성**: 틀린 커밋은 `fix` 타입으로 revert/정정 가능. history는 보존.

## 자동 병합 허용

에이전트/봇이 사람 승인 없이 머지 가능한 변경:

- `docs:` 오타 수정, 링크 업데이트
- `meta:` 공식 API 기반 메타데이터 보강 (의안번호, 법률번호, 시행일 등)
- `meta:` 기존 이벤트에 추가 소스 링크 (주요 매체, 중복 확인)
- `chore:` 스크립트, GitHub Actions 유지보수

## 인간 리뷰 필수

다음은 반드시 사람(repo owner 또는 지정 메인테이너)의 명시적 approve가 필요:

- `event:` 신규 정치사건 추가
- `law:` 법률 제정/개정 커밋 (multi-parent 구조 확인)
- `link:` 인과관계 (`caused_by`) 추가/삭제
- author 필드 변경
- `fix:` 기존 커밋 revert
- `schema:` 스키마 변경
- 민감 키워드 포함: 재판 진행 중, 정치인 실명, 특정 기업 과실 주장

## 자동 거부

다음 PR/제보는 자동 거부 (Issue에 사유 코멘트):

- 익명 제보 + 교차 검증 소스 < 2
- 재판 진행 중 사안에 `confidence: high` + 확정 author
- 학습 데이터 추정만으로 작성된 내용 (URL 없음, agent trailer에서 감지)
- 명예훼손 소지 — 실명 + 처벌 주장 + 판결 미확정
- 스팸/도배

## Author 귀속 정책

### 법률 이벤트

- **의원 발의**: primary author = 주발의자, co-authored = 공동발의자
- **정부 발의**: primary author = 소관부처 (예: `org:moel` 고용노동부)
- **위원장 대안**: primary author = 소관 상임위원장

### 정치사건

| 상황 | Default Author |
|---|---|
| 기업 과실 확정판결 | 기업 (`org:<company>`) |
| 개인 형사책임 확정 | 개인 (`individual:<name>`) |
| 공공기관 책임 확정 | 기관 (`org:<agency>`) |
| 구조적/시스템 귀책 | `systemic:<subtype>@politika.local` |
| 재판 진행 중 | `pending:investigation@politika.local` |
| 불기소/무죄 확정 | `systemic:` 또는 피해자 측 관점으로 `advocate:` |

### 논쟁적 귀속

책임 소재에 복수 해석이 성립하는 경우 (예: 세월호 참사):

- primary author는 **직접적·근접 책임자** (예: 운항 주체)
- `Co-authored-by:`로 **확대된 책임 구조** 표시 (예: 감독기관, 당시 정부)
- 논쟁 자체를 `.politika/disputes/{event-id}.md` 파일에 기록

## 소스 신뢰도 등급

- **Tier 1 (official)**: 법제처, 국회 의안정보시스템, 대법원 판결문, 감사원, 국정감사 자료
- **Tier 2 (established press)**: 주요 일간지, 공영방송, 통신사 보도 (복수 매체 교차 확인 권장)
- **Tier 3 (secondary)**: 전문지, 학술 논문, 시민단체 보고서
- **Tier 4 (unverified)**: 블로그, SNS, 익명 제보 — 단독 소스로는 불가

`confidence: high` 기준: Tier 1 ≥ 1개 또는 Tier 2 ≥ 2개.

## Takedown 요청

법적 문제 제기 시 대응:

1. Issue로 요청 접수 (`legal-concern` 라벨)
2. 48시간 내 메인테이너 검토
3. 명예훼손·허위사실 확인 시 즉시 `fix` revert 커밋 + Issue에 사유 기록
4. history는 삭제하지 않음 (audit trail 유지). 단, 개인정보 노출의 경우 `git filter-repo`로 불가피한 rewrite 가능
