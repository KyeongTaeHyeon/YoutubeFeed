---
description: Google Gemini API 연동 및 사용 가이드
---

# Gemini API Integration Skill

이 프로젝트는 `AiSummaryService` 등을 통해 Google Gemini API를 사용합니다.

## 설정 (Configuration)

API 키는 환경 변수 `GEMINI_API_KEY`로 관리됩니다.
`httparty` 젬을 사용하여 REST API를 호출합니다.

## 요청 구조 (Request Structure)

Gemini 1.5/2.0 Flash 모델을 주로 사용합니다.

```ruby
base_uri 'https://generativelanguage.googleapis.com/v1beta'

body = {
  contents: [{
    parts: [{ text: "프롬프트 내용" }]
  }]
}.to_json
```

## 에러 처리 (Error Handling)

- 429 (Too Many Requests): 할당량 초과 시 재시도 로직이나 사용자 알림이 필요합니다.
- 500 (Server Error): 일시적인 오류일 수 있습니다.

## 새로운 기능을 추가할 때
1. `AiSummaryService`와 같은 스타일로 별도의 서비스 클래스를 만듭니다.
2. 프롬프트 엔지니어링을 통해 원하는 출력 형식을 명확히 지시합니다.
3. 응답 시간이 길 수 있으므로 반드시 **ActiveJob** (`perform_later`)으로 비동기 처리합니다.
