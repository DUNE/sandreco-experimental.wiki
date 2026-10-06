@echo off
setlocal EnableDelayedExpansion

rem ------------------------------------------------------------------
rem create-sand_dev-container.cmd
rem Improved: validation, quoting, safer podman invocation, helpful messages
rem ------------------------------------------------------------------

echo.
echo ================= HOW TO CONNECT =================
echo.
echo Container is started DETACHED. Never attach to PID 1.
echo Golden rules:
echo   - Do NOT use: podman attach
echo   - Do NOT use: podman start -ia
echo   - Use:       podman exec -it sand-dev bash
echo   - SSH and exec sessions are independent
echo.
echo --------------------------------------------------
echo.
echo Method 1 - Direct SSH
echo   ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
echo   # No password should be required; authentication via SSH key.
echo.
echo Method 2 - SSH via config (recommended)
echo   Add to %USERPROFILE%\.ssh\config:
echo.
echo     Host sand-dev
echo       HostName localhost
echo       User root
echo       Port 2222
echo       IdentityFile %USERPROFILE%\.ssh\id_ecdsa
echo       PubkeyAuthentication yes
echo.
echo   Then connect simply with:
echo     ssh sand-dev
echo.
echo Method 3 - Interactive shell (SAFE)
echo   podman exec -it sand-dev bash
echo   # Exiting this shell will NOT stop the container.
echo.
echo ==================================================
echo.

rem -- Preflight checks
where podman >nul 2>&1
if errorlevel 1 (
    echo ERROR: podman not found in PATH. Install podman and re-run.
    endlocal
    exit /b 2
)

if not exist "%USERPROFILE%\.ssh\id_ecdsa.pub" (
    echo ERROR: SSH public key not found: %USERPROFILE%\.ssh\id_ecdsa.pub
    echo Create one with: ssh-keygen -t ecdsa -f "%USERPROFILE%\.ssh\id_ecdsa" -N ""
    endlocal
    exit /b 3
)

rem Read SSH public key (single-line) safely
set "SSH_KEY="
for /f "usebackq delims=" %%A in ("%USERPROFILE%\.ssh\id_ecdsa.pub") do (
    set "SSH_KEY=%%A"
)

if "!SSH_KEY!"=="" (
    echo ERROR: failed to read SSH public key.
    endlocal
    exit /b 4
)

rem Remove existing container name (if any) to avoid conflicts (ignore errors)
podman rm -f sand-dev >nul 2>&1

echo Running container (detached)...
rem Use -d only (detached). Do not use -it with -d.
podman run -d ^
  --name sand-dev ^
  -p 2222:22 ^
  -e "USER_SSH_KEY=!SSH_KEY!" ^
  -v "/mnt/wslg/.X11-unix:/tmp/.X11-unix:Z" ^
  -v "/mnt/wslg:/mnt/wslg:Z" ^
  -e "DISPLAY=:0" ^
  -e "WAYLAND_DISPLAY=wayland-0" ^
  -e "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir" ^
  -e "PULSE_SERVER=/mnt/wslg/PulseServer" ^
  -v "c:\:/mnt/c:z" ^
  -v "%CD%\sand-viewer:/home/sand/sand-viewer:z" ^
  -v "%CD%\duneanaobj:/home/sand/duneanaobj:z" ^
  -v "%CD%\sandreco-experimental:/home/sand/sandreco-experimental:z" ^
  -v "%WINDIR%\system32\drivers\etc:/etc-host:ro" ^
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu >nul 2>&1

if errorlevel 1 (
    echo ERROR: failed to start podman container.
    endlocal
    exit /b 5
)

echo Container started as 'sand-dev'.
echo Connect examples:
echo   SSH:  ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
echo   Exec:  podman exec -it sand-dev bash
echo.
endlocal
exit /b 0
