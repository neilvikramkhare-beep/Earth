@echo off
setlocal
set "SCRIPT_DIR=%~dp0"
set "PYTHON_CMD=python"
where python >nul 2>nul
if errorlevel 1 (
    where py >nul 2>nul
    if errorlevel 1 (
        echo Error: Python 3.9 or later is required to run Earth.
        exit /b 9009
    )
    set "PYTHON_CMD=py -3"
)
%PYTHON_CMD% "%SCRIPT_DIR%backend.py" %*
set "EXIT_CODE=%ERRORLEVEL%"
endlocal & exit /b %EXIT_CODE%
