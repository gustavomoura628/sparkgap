@echo off
rem Start sparkgap and open it in the browser. Extra arguments go to server.py (for example --data-dir DIR).
rem Close this window, or press Ctrl+C, to stop it.
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 "%~dp0server.py" --open %*
) else (
  python "%~dp0server.py" --open %*
)
if errorlevel 1 pause
