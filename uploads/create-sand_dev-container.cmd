@echo off
setlocal EnableDelayedExpansion

rem ------------------------------------------------------------------
rem create-sand_dev-container.cmd
rem Starts the sand-dev container detached, with SSH on port 2222.
rem Run it from a directory containing the folders listed in PROJECT_DIRS.
rem ------------------------------------------------------------------

set PROJECT_DIRS=sandreco-experimental sand-viewer duneanaobj

rem Build one mount flag per project folder:
rem   -v "%CD%\<dir>:/home/sand/<dir>:z"
set PROJECT_MOUNTS=
for %%D in (%PROJECT_DIRS%) do (
    set PROJECT_MOUNTS=!PROJECT_MOUNTS! -v "%CD%\%%D:/home/sand/%%D:z"
)

echo.
echo sand-dev container: detached, SSH on port 2222.
echo Run this script from a directory containing:
for %%D in (%PROJECT_DIRS%) do echo   %%D\
echo.

rem -- Preflight checks
where podman >nul 2>&1
if errorlevel 1 (
    echo ERROR: podman not found in PATH.
    endlocal
    exit /b 2
)

if not exist "%USERPROFILE%\.ssh\id_ecdsa.pub" (
    echo ERROR: SSH public key not found: %USERPROFILE%\.ssh\id_ecdsa.pub
    echo Create one with: ssh-keygen -t ecdsa -f "%USERPROFILE%\.ssh\id_ecdsa" -N ""
    endlocal
    exit /b 3
)

set "SSH_KEY="
for /f "usebackq delims=" %%A in ("%USERPROFILE%\.ssh\id_ecdsa.pub") do set "SSH_KEY=%%A"

if "!SSH_KEY!"=="" (
    echo ERROR: failed to read SSH public key.
    endlocal
    exit /b 4
)

rem -- Check project folders
set "MISSING="
for %%D in (%PROJECT_DIRS%) do (
    if not exist "%CD%\%%D\" set "MISSING=!MISSING! %%D"
)

if defined MISSING (
    echo ERROR: missing in !CD!:!MISSING!
    echo.
    echo REMINDER: run this script from a directory containing:
    for %%D in (%PROJECT_DIRS%) do echo   %%D\
    echo.
    endlocal
    exit /b 6
)

rem -- Remove an existing container with the same name
podman rm -f sand-dev >nul 2>&1

echo Starting container sand-dev (detached)...
rem Only stdout is hidden: podman errors stay visible.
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
  !PROJECT_MOUNTS! ^
  -v "%WINDIR%\system32\drivers\etc:/etc-host:ro" ^
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu >nul

if errorlevel 1 (
    echo.
    echo ERROR: failed to start the container ^(see the podman error above^).
    echo.
    rem TEMP: remove this hint once the WSL/Podman cgroup regression is fixed upstream
    echo If you see "crun: controller 'pids' is not available":
    echo   podman machine ssh
    echo   mkdir -p ~/.config/containers/containers.conf.d
    echo   printf '[containers]\ncgroups = "disabled"\n' ^> ~/.config/containers/containers.conf.d/cgroups.conf
    echo   systemctl --user restart podman.socket
    echo   exit
    echo.
    endlocal
    exit /b 5
)

echo.
echo Container 'sand-dev' started.
echo.
echo Connect with:
echo   podman exec -it sand-dev bash
echo   ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
echo.
echo Optional SSH config (%USERPROFILE%\.ssh\config), then just: ssh sand-dev
echo   Host sand-dev
echo     HostName localhost
echo     User root
echo     Port 2222
echo     IdentityFile %USERPROFILE%\.ssh\id_ecdsa
echo.
echo Do not use "podman attach" or "podman start -ia".
echo.

endlocal
exit /b 0
