---
description: Rails 프로젝트의 Service Object 패턴 작성 가이드
---

# Rails Service Object Pattern

이 프로젝트는 비즈니스 로직을 Controller에서 분리하기 위해 Service Object 패턴을 사용합니다.

## 기본 구조

모든 서비스 클래스는 `app/services` 디렉토리에 위치하며, 단일 책임 원칙(SRP)을 따릅니다.

```ruby
# app/services/example_service.rb
class ExampleService
  def initialize(params)
    @params = params
  end

  def call
    # 실행 로직
    perform_action
  rescue StandardError => e
    handle_error(e)
  end

  private

  def perform_action
    # ...
  end
end
```

## 사용법 (Controller)

Controller에서는 서비스를 호출하고 결과에 따라 응답만 처리합니다.

```ruby
def create
  result = ExampleService.new(params).call
  
  if result.success?
    redirect_to @resource, notice: '성공'
  else
    render :new, alert: '실패'
  end
end
```

## 주요 원칙
1. 서비스는 **상태를 가지지 않도록(Stateless)** 설계합니다.
2. `call`, `perform`, `execute` 등 일관된 진입 메서드 이름을 사용합니다.
3. 복잡한 쿼리나 외부 API 호출은 여기서 처리합니다.
