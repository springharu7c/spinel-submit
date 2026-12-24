@echo off
setlocal
if defined SPINEL_DISTRO (
    wsl.exe -d "%SPINEL_DISTRO%" --exec /usr/local/bin/spinel-submit %*
) else (
    wsl.exe --exec /usr/local/bin/spinel-submit %*
)
exit /b %ERRORLEVEL%
