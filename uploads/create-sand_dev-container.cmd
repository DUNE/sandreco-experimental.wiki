@echo off
setlocal EnableDelayedExpansion

:: ================================================================
:: create-sand_dev-container.cmd
::
:: Starts the sand-dev container detached, with SSH on port SSH_PORT.
:: Put this script in a directory containing the folders listed in
:: PROJECT_DIRS, then run it (double-click works).
::
:: Installs or starts what is missing: Git, Podman, WSL, Podman
:: machine, SSH key, container image. Missing project folders are
:: cloned. Adds "ssh sand-dev" to .ssh\config.
:: ================================================================

set PROJECT_DIRS=sandreco-experimental sand-viewer duneanaobj

:: Missing folders are cloned from GIT_BASE/FOLDER.git
:: A URL_FOLDER variable overrides the URL for a FOLDER outside GIT_BASE.
set GIT_BASE=https://github.com/DUNE
set URL_sand-viewer=https://baltig.infn.it/dune/sand-viewer.git

set CONTAINER_NAME=sand-dev
set CONTAINER_IMAGE=baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
set SSH_PORT=2222
set SSH_KEY_FILE=%USERPROFILE%\.ssh\id_ecdsa_sand_dev

:: 1 = also mount the whole C: drive as /mnt/c, 0 = do not
set MOUNT_C=1

:: 1 = install Podman Desktop, 0 = do not
set INSTALL_DESKTOP=1

:: ================================================================

set "RC=0"
set "PAUSE_AT_END="
echo %cmdcmdline% | find /i "%~nx0" >nul && set "PAUSE_AT_END=1"
cd /d "%~dp0"

echo.
echo sand-dev container: detached, SSH on port %SSH_PORT%.
echo Project folders expected in %CD%:
for %%D in (%PROJECT_DIRS%) do echo   %%D\
echo.

:: -- Podman ------------------------------------------------------

rem Test by running it: "where" can find files that are not runnable.
if exist "%ProgramFiles%\RedHat\Podman\podman.exe" set "PATH=%PATH%;%ProgramFiles%\RedHat\Podman"
if exist "%LOCALAPPDATA%\Programs\Podman\podman.exe" set "PATH=%PATH%;%LOCALAPPDATA%\Programs\Podman\podman.exe"

podman --version >nul 2>&1
if not errorlevel 1 goto have_podman

where winget >nul 2>&1
if errorlevel 1 set "RC=2" & set "MSG=podman not found and winget is not available. Install Podman from https://podman.io" & goto :die

echo Podman not found. Installing with winget...
winget install --id Podman.CLI -e --accept-source-agreements --accept-package-agreements

rem The new PATH is not visible in this window yet
if exist "%ProgramFiles%\RedHat\Podman\podman.exe" set "PATH=%PATH%;%ProgramFiles%\RedHat\Podman"
if exist "%LOCALAPPDATA%\Programs\Podman\podman.exe" set "PATH=%PATH%;%LOCALAPPDATA%\Programs\Podman\podman.exe"

podman --version >nul 2>&1
if errorlevel 1 set "RC=2" & set "MSG=Podman is not working. Close this window and run the script again." & goto :die

:have_podman

:: -- Podman Desktop ----------------------------------------------

if %INSTALL_DESKTOP% == 1 (
    rem Test by running it: where can find files that are not runnable.
    if not exist "%ProgramFiles%\RedHat\Podman Desktop\Podman Desktop.exe" (
        if not exist "%LOCALAPPDATA%\Programs\Podman Desktop\Podman Desktop.exe" (
            echo Podman Desktop not found. Installing with winget...
            winget install -e --id RedHat.Podman-Desktop
        )
    )
)

:have_podman_desktop

:: -- WSL and Podman machine --------------------------------------

rem Silent test: a failure here is the expected answer, not an error.
podman info >nul 2>&1
if not errorlevel 1 goto backend_ok

wsl --status >nul 2>&1
if not errorlevel 1 goto wsl_ok

echo WSL not found. Installing...
wsl --install --no-distribution
if errorlevel 1 set "RC=11" & set "MSG=WSL install failed. Run this script once as Administrator." & goto :die
echo.
echo WSL installed. Restart Windows, then run this script again.
goto :end

:wsl_ok

set "HAS_MACHINE="
for /f %%A in ('podman machine list --noheading 2^>nul') do set "HAS_MACHINE=1"

if defined HAS_MACHINE goto machine_ok
echo Creating Podman machine. This can take a few minutes...
podman machine init
if errorlevel 1 set "RC=7" & set "MSG=podman machine init failed." & goto :die

:machine_ok

echo Starting Podman machine...
podman machine start

rem Errors stay visible here.
podman info >nul
if errorlevel 1 set "RC=7" & set "MSG=Podman backend is unavailable. Check: podman machine list" & goto :die

:backend_ok

:: -- SSH key -----------------------------------------------------

if exist "%SSH_KEY_FILE%.pub" goto key_ok 

where ssh-keygen >nul 2>&1
if errorlevel 1 set "RC=3" & set "MSG=ssh-keygen not found. Enable the Windows OpenSSH Client feature." & goto :die

if not exist "%USERPROFILE%\.ssh" mkdir "%USERPROFILE%\.ssh"

if exist "%SSH_KEY_FILE%" (
    ssh-keygen -y -f "%SSH_KEY_FILE%" > "%SSH_KEY_FILE%.pub"
) else (
    echo Generating SSH key...
    ssh-keygen -q -t ecdsa -f "%SSH_KEY_FILE%" -N ""
)

if not exist "%SSH_KEY_FILE%.pub" set "RC=3" & set "MSG=Could not create the SSH public key." & goto :die

:key_ok

set "SSH_KEY="
for /f "usebackq delims=" %%A in ("%SSH_KEY_FILE%.pub") do set "SSH_KEY=%%A"

if "!SSH_KEY!"=="" set "RC=4" & set "MSG=Failed to read the SSH public key." & goto :die

:: -- Project folders ---------------------------------------------

set "MISSING="
for %%D in (%PROJECT_DIRS%) do (
    if not exist "%CD%\%%D\" set "MISSING=!MISSING! %%D"
)

if not defined MISSING goto projects_ok

echo Missing project folders:!MISSING!

where git >nul 2>&1
if not errorlevel 1 goto have_git

where winget >nul 2>&1
if errorlevel 1 set "RC=12" & set "MSG=git not found and winget is not available. Install Git from https://git-scm.com" & goto :die

echo Git not found. Installing with winget...
winget install --id Git.Git -e --accept-source-agreements --accept-package-agreements
if errorlevel 1 set "RC=12" & set "MSG=Git install failed." & goto :die

rem The new PATH is not visible in this window yet
if exist "%ProgramFiles%\Git\cmd\git.exe" set "PATH=%PATH%;%ProgramFiles%\Git\cmd"

where git >nul 2>&1
if errorlevel 1 set "RC=12" & set "MSG=Git installed. Close this window and run the script again." & goto :die

rem Commit with Linux line endings, never convert on checkout
git config --global core.autocrlf input

:have_git

for %%D in (%MISSING%) do (
    set "URL=%GIT_BASE%/%%D.git"
    if defined URL_%%D set "URL=!URL_%%D!"
    echo Cloning %%D from !URL!
    git clone !URL! "%CD%\%%D"
    if errorlevel 1 (
        set "RC=13"
        set "MSG=Clone failed: %%D"
        goto :die
    )
)

:projects_ok

for %%D in (%PROJECT_DIRS%) do (
    if not exist "%CD%\%%D\.git" echo WARNING: %%D is not a Git repository.
)

set PROJECT_MOUNTS=
for %%D in (%PROJECT_DIRS%) do (
    set PROJECT_MOUNTS=!PROJECT_MOUNTS! -v "%CD%\%%D:/home/sand/%%D:z"
)

set "C_MOUNT="
if "%MOUNT_C%"=="1" set C_MOUNT=-v "c:\:/mnt/c:z"

:: -- Container ---------------------------------------------------

rem -i: no error if the container does not exist, real errors stay visible.
podman rm -f -i %CONTAINER_NAME% >nul

rem The SSH port must be free. After removing the container it can
rem take a few seconds to be released, so retry before giving up.
set "TRIES=0"

:port_check

netstat -ano | findstr /r /c:":%SSH_PORT% .*LISTENING" >nul
if errorlevel 1 goto port_ok
set /a TRIES+=1
if !TRIES! lss 10 timeout /t 1 /nobreak >nul & goto port_check

echo Port %SSH_PORT% is used by:
netstat -ano | findstr /r /c:":%SSH_PORT% .*LISTENING"
set "RC=9" & set "MSG=Port %SSH_PORT% is already in use. Change SSH_PORT in this script." & goto :die

:port_ok

podman image exists %CONTAINER_IMAGE%
if not errorlevel 1 goto image_ok

echo Pulling image %CONTAINER_IMAGE%
podman pull %CONTAINER_IMAGE%
if errorlevel 1 set "RC=10" & set "MSG=Image pull failed. Check network or VPN access to baltig.infn.it" & goto :die

:image_ok

echo Starting container %CONTAINER_NAME% (detached)...
rem Only stdout is hidden: podman errors stay visible.
podman run -d ^
  --name %CONTAINER_NAME% ^
  -p %SSH_PORT%:22 ^
  -e "USER_SSH_KEY=!SSH_KEY!" ^
  -v "/mnt/wslg/.X11-unix:/tmp/.X11-unix:Z" ^
  -v "/mnt/wslg:/mnt/wslg:Z" ^
  -e "DISPLAY=:0" ^
  -e "WAYLAND_DISPLAY=wayland-0" ^
  -e "XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir" ^
  -e "PULSE_SERVER=/mnt/wslg/PulseServer" ^
  !C_MOUNT! ^
  !PROJECT_MOUNTS! ^
  -v "%WINDIR%\system32\drivers\etc:/etc-host:ro" ^
  %CONTAINER_IMAGE% >nul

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
    set "RC=5"
    goto :end
)

set "RUNNING="
for /f %%A in ('podman inspect -f "{{.State.Running}}" %CONTAINER_NAME% 2^>nul') do set "RUNNING=%%A"
if /i not "%RUNNING%"=="true" set "RC=8" & set "MSG=Container was created but is not running. See: podman logs %CONTAINER_NAME%" & goto :die

:: -- SSH client setup --------------------------------------------

rem Forget the old host key, add the host alias if missing.
ssh-keygen -R "[localhost]:%SSH_PORT%" >nul 2>&1

set "SSH_CONFIG=%USERPROFILE%\.ssh\config"
set "HAS_HOST="
if exist "%SSH_CONFIG%" findstr /b /i /c:"Host %CONTAINER_NAME%" "%SSH_CONFIG%" >nul && set "HAS_HOST=1"

if defined HAS_HOST goto host_ok
>>"%SSH_CONFIG%" echo.
>>"%SSH_CONFIG%" echo Host %CONTAINER_NAME%
>>"%SSH_CONFIG%" echo     HostName localhost
>>"%SSH_CONFIG%" echo     User root
>>"%SSH_CONFIG%" echo     Port %SSH_PORT%
>>"%SSH_CONFIG%" echo     IdentityFile "%SSH_KEY_FILE%"
echo Added host %CONTAINER_NAME% to %SSH_CONFIG%

:host_ok

:: -- Done --------------------------------------------------------

echo.
echo Container '%CONTAINER_NAME%' started.
echo.
echo NOTE: your project folders are mounted from Windows, so git and
echo       builds are slower than on a native Linux disk. In return,
echo       your sources stay on Windows and survive container re-creation.
echo       Anything written outside %PROJECT_DIRS% is lost when the
echo       container is re-created.
echo.
echo If Git reports "dubious ownership" inside the container, run:
echo   git config --global --add safe.directory PATH_OF_THE_REPOSITORY
echo.
echo Do not use "podman attach" or "podman start -ia".
echo.
echo Connect with (either):
echo   ssh %CONTAINER_NAME%
echo   podman exec -it %CONTAINER_NAME% bash
echo   ssh -p %SSH_PORT% -i "%SSH_KEY_FILE%" root@localhost
echo.

goto :end

:die
echo.
echo ERROR: !MSG!

:end
echo.
if defined PAUSE_AT_END pause
endlocal & exit /b %RC%
