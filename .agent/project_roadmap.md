# 프로젝트 분석 및 추천 로드맵 (Project Analysis & Roadmap)

## 1. 현재 상태 요약 (Current State)
- **주요 기능**:
  - RSS 피드 관리, 유튜브 연동, AI 요약/번역.
  - **사용자 인증 (Devise)**: 회원가입/로그인.
  - **개인화 (Subscription)**: 사용자별 RSS 피드 구독 및 필터링 (`Subscribed` 탭). -> **[완료]**

## 2. 발견된 문제점 및 개선 필요 사항 (Gap Analysis)
1.  **나중에 읽기 (Saved Articles) 개인화 미적용**
    - 현재 `is_saved` 플래그는 `RssArticle` 테이블에 있어 모든 사용자에게 공유됩니다. 이를 사용자별로 분리해야 합니다 (`Bookmark` 모델 필요).
2.  **테스트 커버리지**
    - 핵심 로직에 대한 테스트 코드 보강이 필요합니다.

## 3. 추천 개발 로드맵 (Recommended Roadmap)

### [1단계] 기반 다지기 (Foundation) - *완료*
- AI 요약 기능 완성.
- 사용자 인증 시스템 도입.

### [2단계] 개인화 (Personalization) - *진행 중*
- **사용자별 구독 (User Feeds)**: 완료.
- **나중에 읽기 (Bookmarks)**:
  - 현재 전역 `is_saved`를 사용자별 `Bookmark` 모델로 대체.
  - 스크랩한 뉴스만 모아보는 기능 구현.

### [3단계] 성능 및 안정성 (Performance) - *다음 단계*
- **에러 핸들링 강화**: 외부 API 호출 실패 방어.
- **캐싱 (Caching)**: 반복 쿼리 최적화.

### [4단계] 확장 (Expansion)
- **뉴스레터 자동화**: 개인화된 요약본 발송.
