@echo off
echo [YoutubeFeed] 윈도우용 통합 실행기를 시작합니다...

:: 1. 웹 서버 실행 (새 창)
start "Rails Server" cmd /k "ruby bin/rails server"

:: 2. CSS 빌드 실행 (새 창)
start "Tailwind CSS" cmd /k "ruby bin/rails tailwindcss:watch"

:: 3. 백그라운드 작업 실행 (새 창)
start "Background Jobs" cmd /k "bundle exec rake win:start"

echo 모든 프로세스가 각각의 새 터미널 창에서 시작되었습니다.
echo 각 창의 로그를 확인하세요. 종료하려면 각 창을 닫으면 됩니다.
pause
