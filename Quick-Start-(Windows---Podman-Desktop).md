# Quick Start (Windows + Podman Desktop)

This guide describes how to set up a `sandreco` development environment on Windows
using **WSL2** and **Podman Desktop**, and how to build `sandreco` inside a `sand-ci` container.

---
## Table of Contents
- [1. Development Environment Overview](#1-development-environment-overview)
- [2. Prerequisites](#2-prerequisites)
- [3. Install a Container Management Application](#3-install-a-container-management-application)
  - [3.1 Podman Desktop Installation and Setup](#31-podman-desktop-installation-and-setup)
- [4. Pull `sand-dev` Image](#4-pull-sand-dev-image)
- [5. Run the `sand-dev` container](#5-run-the-sand-dev-container)
  - [5.1 Start the Container — GUI Method](#51-start-the-container--gui-method)
  - [5.2 SSHAccess (detached container)](#52-sshaccess-detached-container)
  - [5.3 Both interactive and SSH](#53-both-interactive-and-ssh)
- [6. Setup an IDE](#6-setup-an-ide)
  - [6.1 Visual Studio Code](#61-visual-studio-code)
  - [6.2 Visual Studio Community](#62-visual-studio-community)
- [7. Sandreco](#7-sandreco)
  - [7.1 Download sandreco](#71-download-sandreco)
  - [7.2 Dependencies](#72-dependencies)
  - [7.3 Build sandreco](#73-build-sandreco)
  - [7.4 Run sandreco](#74-run-sandreco)
- [8. Sandreco operations](#8-sandreco-operations)
  - [8.1 Fake-Reco / Fast-Reco](#81-fake-reco--fast-reco)



## 1. Development Environment Overview

The development environment consists of three layers (host, WSL machine, Container). each layers servers a specific purpose, as shown below:

```
Host (Windows)
  ├─ source code
  ├─ Git
  └─ editor (i.e. VS Code)
        ↕
WLS layer (run the Podman machine)
        ↕
Container (sand-dev)
  ├─ cmake
  ├─ build folders (*)
  ├─ build
  └─ install 
```

Source code lives on Windows.
Build and execution are inside the container.

(*) required by `cmake` to run FetchContent.

---

## 2. Prerequisites

- Windows 10 / 11
- WSL2 installed and working
- Access to baltig.infn.it

*How to Update WSL*

Open PowerShell and run:

```powershell
wsl --update
```

Verify that WSL2 is enabled:

```powershell
wsl -l -v
```

## 3. Install a Container Management Application

A list of popular container management applications for Windows includes:

- Podman Desktop: an open-source, and daemonless tool by Red Hat.
- Rancher Desktop: an open-source tool by SUSE. GUI applications may not work correctly due to limited WSLg integration.
- Docker Desktop: industry-standard tool. License restrictions apply for organizations.

This guide recommends **Podman Desktop**.

### 3.1 Podman Desktop Installation and Setup

Download and install Podman Desktop for Windows:

https://podman-desktop.io/

During installation:
- Choose "Only for me" or "Everyone"
- Allow access to public and private networks

**Setup**

1. Start Podman Desktop
2. Look at the Dashboard tab
3. If you see "Podman needs to be set up", click "Set Up"
4. When prompted, install Podman
5. In the setup wizard:
   - Select WSL v2
   - Complete the installation
6. Return to Podman Desktop and finish setup

**Check Podman status**

Run Podman Desktop, look at the Dashboard, bottom tab (Podman tab):
 -  `Expected status` should be `RUNNING`

You can also check that the podman machine is running from PowerShell by running `wsl -l -v` , the expected output should be
 ```
 podman-machine-default    Running    2
 ```

**Troubleshooting**

If `Expected status` in the Dashboard is
- `STOPPED` → Run Podman
- `INSTALLED BUT NOT READY` → Initialize and start

**Uninstalling and Reinstalling Podman Desktop**

If you need to reinstall Podman Desktop, you may also need to reset the Podman machine. This process will remove all containers and images associated with the Podman environment.

To fully reset Podman Desktop, open PowerShell and run:

```powershell
# WARNING: This will delete all Podman containers and images.
wsl --unregister podman-machine-default
podman machine rm
podman machine init
wsl -l -v
```

After running these commands, restart Podman Desktop and complete the setup as described above.

---

## 4. Pull `sand-dev` Image

You need to download a `sand-dev` container image before you can start a development container. Several image variants are available; this guide uses the CPU-only version `sand-dev-cpu`. 

### 4.1 Using Podman Desktop

**Option 1: Using the Command Line**

Open a terminal (PowerShell, Command Prompt, or WSL) and run:

```bash
podman pull baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

After the pull completes, verify the image is available:

```bash
podman images
```

**Option 2: Using the Podman Desktop GUI**

1. Open Podman Desktop.
2. Go to the **Images** tab.
3. Click the **Pull** button.
4. Enter the image name:  
  `baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu`
5. Click **Pull** and wait for the image to download.
6. The image should now appear in your Images list.

---

## 5. Run the `sand-dev` container

In this development model, you share one or more folders between the host and the container.

The examples in this section use `c:\WORKSPACE` as the shared directory between the host and the container.

Some examples of how to start the container are provided below. Depending on your preferred workflow, you can choose between:

- **Method 1:** Start the container interactively with GUI.
- **Method 2:** Start the container in detached mode and connect via SSH.
- **Method 3:** Both SSH and interactive access. GUI applications works only in interactive mode.


#### 5.1 Start the Container — GUI Method

**Podman Desktop**

Open Podman Desktop and run the following command in PowerShell:

```powershell
podman run -it \
  -v c:\WORKSPACE:/mnt/d:z \
  -v /mnt/wslg/.X11-unix:/tmp/.X11-unix \
  -v /mnt/wslg:/mnt/wslg \
  -e DISPLAY=:0 \
  -e WAYLAND_DISPLAY=wayland-0 \
  -e XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir \
  -e PULSE_SERVER=/mnt/wslg/PulseServer \
  --name sand-dev \
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```
Once exited, the container will stop. You can restart it with:

```powershell
podman start -i sand-dev
```

You can also remove the container with:

```powershell
podman rm sand-dev
```


For comparison, here are equivalent commands for other container management applications:

**Docker Desktop**

```bash
docker run -it \
  -v c:\WORKSPACE:/mnt/d:z \
  -v /run/desktop/mnt/host/wslg/.X11-unix:/tmp/.X11-unix \
  -v /run/desktop/mnt/host/wslg:/mnt/wslg \
  -e DISPLAY=:0 \
  -e WAYLAND_DISPLAY=wayland-0 \
  -e XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir \
  -e PULSE_SERVER=/mnt/wslg/PulseServer \
  --name sand-dev \
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

**Rancher Desktop**
Rancher Desktop: GUI applications do not work correctly
(Alpine-based VM, no full WSLg integration).


### 5.2 SSHAccess (detached container)

Generate a SSH key with ECDSA algorithm:

```
ssh-keygen -t ecdsa -b 256
-> file id_ecdsa and id_ecdsa.pub
```

Run the container in detached mode with port 2222 mapped to container's port 22:

```
 podman run -it -d `
 -v c:\WORKSPACE\sandreco-experimental:/home/sand/sandreco-experimental:z `
   -p 2222:22 `
   -e USER_SSH_KEY="$(Get-Content $env:USERPROFILE\.ssh\id_ecdsa.pub)" `
   --name sand-dev-ssh `
   baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

How to connect via SSH:

**option 1**

```Powershell
  $ ssh -p 2222 -i %USERPROFILE%\.ssh\id_ecdsa root@localhost
```
Note: password should not be required, you are authenticated with your key.

**option 2**

Add these lines to  %USERPROFILE%\.ssh\config
 
```
   Host sand-dev-ssh
     HostName localhost
     User root
     Port 2222
     IdentityFile  %USERPROFILE%\.ssh\id_ecdsa
     PubkeyAuthentication yes
```

then, connect with 
```
  $ ssh sand-dev-ssh
```

### 5.2 Both interactive and SSH

If you want both interactive and SSH access, run the container in **detached mode** with an interactive terminal. 

Use the provided script `create-sand_dev-container.cmd` below.

This script is intended to be run from a PowerShell terminal in Windows in the directory containing  `sandreco-experimental`, `sand-viewer` and `duneanaobj` folders.

```powershell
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
```

You can then connect to the container interactively with:

```powershell
podman exec -it sand-dev /bin/bash
```

You can also connect via SSH as described in section 5.2.


## 6. Setup an IDE

Integrated DEvelopment Environment (IDE) can be configured to work with the `sand-dev` container.

### 6.1 Visual Studio Code

_This section needs to be verified._

**Installation**

Install [Visual Studio Code](https://visualstudio.microsoft.com/it/free-developer-offers/) on the host computer (Windows).

Suggested extensions:
- Container Tools
- Dev Containers

Dev Containers setting:

Dev › Containers: Docker Path = podman

**How-to**

### 6.2 Visual Studio Community

_This section needs to be verified._

**Installation**

Install [Visual Studio Community](https://visualstudio.microsoft.com/it/free-developer-offers/) on the host (Windows).

Installation options:
- Workloads → Other sets and tools → Linux, Mac, and Embedded development with C++
- Language Pack -> disable your language and choose English (recommeded) 

**Edit/Build the project with Visual Studio Community**

i) Run Visual Studio Community

ii) open the source folder in a new project.
 
    File -> Open -> Folder ... select the project folder

    A CMake generation automatically starts in the Output window 
    and eventually fails, please ignore. 

iii) Set a Target System (SSH Connection to `sand-dev` container)

     In the Standard Toolbar there is a select box with the Target System (usually Local Machine) -> open the select box ad choose "Manage connections.." -> Add

Configure an SSH target:
- Host Name: localhost
- Port: 2222
- Username: root
- Authentication Type: Private Key
- Private Key File: select the file containng the id_ecdsa private key generated before

iv) Set the Configuration
    add a new configuration: Linux-GCC-Release or Linux-GCC-Debug, 
    set the configuration in this way:
    
    go to the end of the page: click advanced and set *CMake generator* 
    to *Unix Makefiles*.
 

**SCP/SFTP remote connection to SAND-DEV container (optional)**

To transfer files between the host and the `sand-dev` container, you can use SCP or SFTP clients that support SSH key authentication.

- WinSCP cannot work (requires Putty generated keys not OpenSSH keys)
- MobaXterm ok (not tested)
- mount the `sand-dev` to windows, with WinSSH   https://github.com/winfsp/sshfs-win  that can be installed by command line with
  ```Powershell
  winget install SSHFS-Win.SSHFS-Win 
  ```
  Use a GUI https://github.com/evsar3/sshfs-win-manager to configure the mount.



---


## 7. Sandreco


### 7.1 Download `sandreco`

Clone `sandreco-experimental` by running git on the host.

The 

```bash
git clone https://baltig.infn.it/dune/sandreco-experimental.git
```

---

### 7.2 Dependencies

#### duneanaobj

`duneanaobj` is required to format CAF-like objects into the `sandreco` output files.
It is hosted at [https://github.com/DUNE/duneanaobj.git](https://github.com/DUNE/duneanaobj.git).

The current version of `sandreco-experimental` automatically installs `duneanaobj` using the CMake's **FetchContent** Module during the CMake configuration step.

**Note for Windows users:** 
FetchContent requires  `git` running inside the `sand-dev` container. You may encounter CMake errors if the build directory is mounted on an NTFS volume. According to this Quick Start Guide, this situation occurs if you build in a directory such as:

```
/home/sand/sandreco-experimental/build/...
```

To avoid these issues, you can choose one of the following options:
 - **Build in a Unix filesystem**, for example `/home/sand/build` (recommended).

 - **Build in an NTFS-mounted directory**, but explicitly mark the directory as _safe_ for Git.

  - **Configure the Git user** used inside the container so that Git can operate correctly on the mounted volume.
 
### 7.3 Build sandreco

For Windows users, it is strongly recommended to build in a Unix directory inside the container, such as `/home/sand/build`. See  [7.2 Dependencies](#72-dependencies) for details.


```bash
# Go to /home/sand (recommended when running the container on Windows)
mkdir build
cd build
cmake -S .. -B .
cmake --build . --parallel --target install
```

Optional install prefix:

```bash
cmake -S .. -B . -DMAKE_INSTALL_PREFIX=/usr/local/
```

Alternative build:

```bash
cd build
make -j$NPROC
make install
```

---

### 7.3 Run sandreco

TODO

---

---

## 8. SANDRECO operations

## 8.1 Fake-Reco / Fast-Reco

- Switch sandreco to a branch containing fake-reco
- Rebuild sandreco

---

**Fake-Reco Test Files (Temporary)**

This will be removed once the sand-dev image is updated.

Copy the following file from neutrino-01:

```
/storage/gpfs_data/neutrino/users/gsantoni/ND_Production_main/workspace/output/productions-full-prod-02-12/run-convert4sandreco/full-events/OVERLAY/0000000/full-events.0000000.OVERLAY.root
```

To:

```
/usr/local/share/sandreco/data/test/
```

---
