---
description: 데이터베이스 마이그레이션 안전하게 실행하기
---

# Safe Database Migration Workflow

데이터베이스 변경은 위험한 작업이므로 신중하게 진행해야 합니다.

1. **마이그레이션 파일 생성**
   - 레일즈 제너레이터 사용: `rails g migration [Name] [field]:[type]`
   - 예: `rails g migration AddSummaryToRssArticles summary:text`

2. **마이그레이션 파일 검토 (필수)**
   - 생성된 파일(`db/migrate/TIMESTAMP_name.rb`)을 열어서 **오타 확인**.
   - `change`, `up`, `down` 메서드가 의도한 대로 작성되었는지 확인.
   // turbo
   - **사용자에게 파일 내용을 보여주고 실행 승인 요청.**

3. **마이그레이션 실행**
   - 승인 후 실행: `rails db:migrate`

4. **검증 (Verification)**
   - `db/schema.rb` 파일이 변경되었는지 확인.
   - Rails Console에서 모델을 로드하여 컬럼이 추가되었는지 확인.
   - 예: `RssArticle.column_names`
