---
description: 새로운 기능 개발을 위한 표준 절차
---

# New Feature Development Workflow

체계적이고 안전한 기능 개발을 위한 절차입니다.

1. **계획 수립 (Planning)**
   - 요구사항 분석.
   - `task.md` 작성: 해야 할 일을 작은 단위로 쪼개기.
   - `implementation_plan.md` 작성: 어떤 파일을 수정하고 어떤 구조로 만들지 설계. **(사용자 승인 필수)**

2. **구현 (Implementation)**
   - [Model] 데이터베이스 변경이 필요하면 `safe-db-migration` 워크플로우 따르기.
   - [Job] 백그라운드 작업이 필요하면 Job 생성.
   - [Service] 비즈니스 로직은 Service에 구현 (`rails-service-pattern` 스킬 참고).
   - [Controller] 요청 처리 및 응답 연결.
   - [View] UI 구현 (Turbo Stream 등 활용).

3. **검증 (Verification)**
   - 로컬 서버에서 기능 테스트.
   - 로그(`log/development.log`) 확인.
   - 필요 시 `rails console`에서 데이터 확인.

4. **마무리**
   - `task.md` 완료 표시.
   - 사용자에게 결과 보고.
