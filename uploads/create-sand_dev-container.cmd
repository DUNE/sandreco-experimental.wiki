@echo off
setlocal EnableDelayedExpansion

echo.
echo ================================================================
echo  sand-dev container
echo ================================================================
echo  Starts the sand-dev container detached, with SSH on port 2222.
echo.
echo  Run this script from a directory containing:
echo    sandreco-experimental\
echo    sand-viewer\
echo    duneanaobj\
echo.
echo  -------------------- How to connect --------------------
echo.
echo  Connect with:
echo    podman exec -it sand-dev bash
echo    ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
echo.
echo  Optional SSH config: %USERPROFILE%\.ssh\config
echo    Host sand-dev
echo      HostName localhost
echo      User root
echo      Port 2222
echo      IdentityFile %USERPROFILE%\.ssh\id_ecdsa
echo.
echo  Then simply: ssh sand-dev
echo.
echo  Do not use "podman attach" or "podman start -ia".
echo ================================================================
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

rem -- Check that the three project folders are in the current directory
set "MISSING="
for %%D in (sandreco-experimental sand-viewer duneanaobj) do (
    if not exist "%CD%\%%D\" set "MISSING=!MISSING! %%D"
)
if defined MISSING (
    echo.
    echo ERROR: missing in !CD!:!MISSING!
    echo.
    echo REMINDER: run this script from a directory that contains these folders:
    echo.
    echo   WORKDIR\                  ^<-- run the script from here
    echo   +-- sandreco-experimental\
    echo   +-- sand-viewer\
    echo   +-- duneanaobj\
    echo.
    endlocal
    exit /b 6
)

rem -- Remove an existing container with the same name (ignore errors)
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
  -v "%CD%\sand-viewer:/home/sand/sand-viewer:z" ^
  -v "%CD%\duneanaobj:/home/sand/duneanaobj:z" ^
  -v "%CD%\sandreco-experimental:/home/sand/sandreco-experimental:z" ^
  -v "%WINDIR%\system32\drivers\etc:/etc-host:ro" ^
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu >nul

if errorlevel 1 (
    echo.
    echo ERROR: failed to start the container ^(see the podman error above^).
    echo.
    echo If you see "crun: controller 'pids' is not available":
    echo   podman machine ssh
    echo   mkdir -p ~/.config/containers/containers.conf.d
    echo   printf '[containers]\ncgroups = "disabled"\n' ^> ~/.config/containers/containers.conf.d/cgroups.conf
    echo   systemctl --user restart podman.socket
    echo   exit
    echo   podman machine stop
    echo   podman machine startssh 
    echo.
    endlocal
    exit /b 5
)

echo Container 'sand-dev' started.
echo.
echo Connect with:
echo   podman exec -it sand-dev bash
echo   ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
echo   ssh sand-dev
echo.
endlocal
exit /b 0
