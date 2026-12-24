@echo off
setlocal
pushd "%~dp0" || exit /b 1
if defined SPINEL_DISTRO (
    wsl.exe -d "%SPINEL_DISTRO%" --exec bash ./setup.sh
) else (
    wsl.exe --exec bash ./setup.sh
)
set "RESULT=%ERRORLEVEL%"
popd
if not "%RESULT%"=="0" echo Setup failed. See the output above.
exit /b %RESULT%
