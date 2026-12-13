@echo off
rem Cuaderno - Spanish A1.1 learning platform. Runs only on this computer (http://127.0.0.1:8000).
setlocal
cd /d "%~dp0"

if not exist ".venv\Scripts\python.exe" (
  echo [1/3] Creating Python environment...
  py -3.13 -m venv .venv 2>nul || py -3 -m venv .venv || python -m venv .venv
  if errorlevel 1 ( echo Python 3.11+ is required: https://www.python.org/downloads/ & pause & exit /b 1 )
  ".venv\Scripts\python.exe" -m pip install --upgrade pip >nul
  ".venv\Scripts\python.exe" -m pip install -r backend\requirements.txt
  if errorlevel 1 ( echo Installing Python packages failed. & pause & exit /b 1 )
)

if not exist "frontend\dist\index.html" (
  echo [2/3] Building the interface...
  where npm >nul 2>nul || ( echo Node.js is required to build the interface once: https://nodejs.org/ & pause & exit /b 1 )
  pushd frontend
  if not exist "node_modules" call npm install
  call npm run build
  if errorlevel 1 ( popd & echo Building the interface failed. & pause & exit /b 1 )
  popd
)

echo [3/3] Starting on http://127.0.0.1:8000  (close this window to stop)
start "" /b cmd /c "timeout /t 3 >nul & start http://127.0.0.1:8000"
cd backend
"..\.venv\Scripts\python.exe" -m uvicorn app.main:app --host 127.0.0.1 --port 8000
pause
