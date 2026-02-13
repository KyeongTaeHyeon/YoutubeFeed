---
description: 프로젝트 상태를 분석하고 향후 개발 로드맵을 제안하는 스킬
---

# Project Analysis & Roadmap Skill

이 스킬은 현재 프로젝트의 구조, 데이터 모델, 기능을 분석하여 부족한 점을 찾고 향후 개발 방향을 제안하는 데 사용합니다.

## 분석 절차 (Analysis Process)

1.  **도메인 이해 (Domain Understanding)**
    - `db/schema.rb`: 데이터 모델 및 관계 파악.
    - `config/routes.rb`: URL 구조 및 제공 기능 파악.
    - `app/models/`: 핵심 비즈니스 로직 및 유효성 검사 규칙 파악.

2.  **아키텍처 및 로직 분석 (Architecture & Logic)**
    - `app/services/`: 비즈니스 로직 분리 수준 확인.
    - `app/jobs/`: 백그라운드 작업 활용 여부 확인.
    - `app/controllers/`: 컨트롤러의 비대함(Skinny Controller) 여부 체크.

3.  **갭 분석 (Gap Analysis)**
    - **인증/인가**: Devise 등의 인증 시스템 구축 여부.
    - **테스트**: `test/` 또는 `spec/` 디렉토리의 테스트 커버리지 확인.
    - **성능**: N+1 문제 가능성, 인덱스 누락 여부.
    - **UI/UX**: Turbo Stream 활용도, 반응형 디자인 여부.

4.  **제안 보고서 작성 (Report Generation)**
    - 현재 상태 요약.
    - 발견된 문제점 또는 개선 필요 사항.
    - **추천 개발 로드맵** (우선순위별 정렬).
    - 구체적인 실행 계획 (파일 단위).

## 사용 예시 프롬프트
"현재 프로젝트 상태를 분석하고, 다음에 어떤 기능을 개발하면 좋을지 추천해줘."
"코드베이스를 분석해서 리팩토링이 필요한 부분을 알려줘."
