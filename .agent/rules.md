# User Rules for YoutubeFeed Project

1. **언어 (Language)**
   - 모든 대화와 설명은 **반드시 한국어**로 합니다.
   - 코드 내 주석도 한국어로 작성하는 것을 권장합니다.

2. **안전성 및 승인 (Safety & Approval)**
   - **DB 마이그레이션 (`rails db:migrate`)**, **파일 삭제**, **대규모 코드 수정**은 반드시 수행 전 사용자의 명확한 **승인**을 받습니다.
   - 명령어를 실행하기 전, 해당 명령어가 어떤 영향을 미치는지 미리 설명합니다.

3. **코드 스타일 및 아키텍처 (Code Style)**
   - 비즈니스 로직은 Controller나 Model에 뚱뚱하게 넣지 말고, **Service Object** (`app/services`)로 분리합니다.
   - 긴 처리는 **Background Job** (`app/jobs`)을 사용합니다 (Solid Queue 사용 중).
   - UI 업데이트는 **Turbo Stream**을 적극 활용하여 SPA 같은 경험을 제공합니다.

4. **작업 방식 (Workflow)**
   - 작업을 시작하기 전 `task.md`와 `implementation_plan.md`를 통해 계획을 먼저 수립하고 공유합니다.
   - 구현 후에는 반드시 검증(테스트 또는 수동 확인) 절차를 거칩니다.
