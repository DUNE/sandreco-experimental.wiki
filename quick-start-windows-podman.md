# Quick Start (Windows + Podman Desktop)

How to set up a `sandreco` development environment on Windows with **WSL2** and
**Podman Desktop**, and build `sandreco` inside a `sand-dev` container.

## Table of Contents
- [1. Environment Overview](#1-environment-overview)
- [2. Prerequisites](#2-prerequisites)
- [3. Container Management Application](#3-container-management-application)
  - [3.1 Podman Desktop](#31-podman-desktop)
  - [3.2 Other container managers](#32-other-container-managers)
- [4. Pull the `sand-dev` Image](#4-pull-the-sand-dev-image)
- [5. Run the `sand-dev` Container](#5-run-the-sand-dev-container)
  - [5.1 Create the container](#51-create-the-container)
  - [5.2 Connect](#52-connect)
  - [5.3 Other ways to run the container](#53-other-ways-to-run-the-container)
- [6. Setup an IDE](#6-setup-an-ide)
  - [6.1 Visual Studio Code](#61-visual-studio-code)
  - [6.2 Other IDE and file tools](#62-other-ide-and-file-tools)
 - [7. Sandreco](#7-sandreco)
  - [7.1 Download sandreco](#71-download-sandreco)
  - [7.2 Dependencies](#72-dependencies)
  - [7.3 Build sandreco](#73-build-sandreco)
  - [7.4 Run sandreco](#74-run-sandreco)
- [8. Sandreco operations](#8-sandreco-operations)
  - [8.1 Fake-Reco / Fast-Reco](#81-fake-reco--fast-reco)

---

## 1. Environment Overview

Three layers: host, WSL2 machine, container.

```
Host (Windows)
  ├─ source code, Git
  └─ editor (e.g. VS Code)
        ↕
WSL2 layer (runs the Podman machine)
        ↕
Container (sand-dev)
  ├─ cmake
  ├─ build folders (*)
  ├─ build
  └─ install
```

Source code lives on Windows. Build and execution happen inside the container.

(*) required by `cmake` to run FetchContent.

---

## 2. Prerequisites

- Windows 10 / 11
- WSL2 installed and working
- Access to baltig.infn.it

Update and check WSL (PowerShell):

```powershell
wsl --update
wsl -l -v
```

---

## 3. Container Management Application

This guide recommends **Podman Desktop** (open source, daemonless).

### 3.1 Podman Desktop

Download and install from https://podman-desktop.io/. During installation, choose
"Only for me" or "Everyone" and allow access to public and private networks.

**Setup**

1. Start Podman Desktop and open the Dashboard.
2. If you see "Podman needs to be set up", click "Set Up" and install Podman.
3. In the wizard select **WSL v2** and complete the installation.

**Check status**

In the Dashboard (Podman tab), `Expected status` should be `RUNNING`.
From PowerShell, `wsl -l -v` should list:

```
podman-machine-default    Running    2
```

If the status is `STOPPED`, start the machine. If it is `INSTALLED BUT NOT READY`,
initialize and start it.

**Test the setup**

Run the example container offered by Podman Desktop, or from PowerShell:

```powershell
podman run --rm quay.io/podman/hello:latest
```

If it fails with `crun: controller 'pids' is not available`, apply the workaround below.

> **⚠️ Temporary workaround (added 2026-10-06): `crun: controller 'pids' is not available`**
>
> If containers fail to start with this error, you are hitting a known regression in recent WSL
> releases (kernel 6.18.x, observed with Podman 6.1.3). Older WSL/Podman versions may not show it,
> and it should disappear once a fixed release is out. Remove this note when that happens.
> Upstream: [podman #29909](https://github.com/podman-container-tools/podman/issues/29909),
> [#29874](https://github.com/podman-container-tools/podman/issues/29874).
>
> Workaround (disables cgroup resource limits, fine for local development):
>
> ```powershell
> podman machine ssh
> ```
>
> Inside the Podman Machine:
>
> ```bash
> mkdir -p ~/.config/containers/containers.conf.d
> printf '[containers]\ncgroups = "disabled"\n' > ~/.config/containers/containers.conf.d/cgroups.conf
> systemctl --user restart podman.socket
> exit
> ```
>
> ```powershell
> podman machine stop
> podman machine start
> ```
>
> Alternatives: `podman machine stop`, then `podman machine set --rootful`, then
> `podman machine start`; or the Hyper-V provider instead of WSL.

**Reset Podman**

If you need to reinstall Podman Desktop, reset the machine too. This deletes all containers and images.

```powershell
podman machine rm
podman machine init
wsl -l -v
```

If Podman was already uninstalled, `podman machine rm` is not available: remove the distro with
`wsl --unregister podman-machine-default` instead, then reinstall Podman Desktop and complete the setup above.

### 3.2 Other container managers

<details>
<summary>Docker Desktop and Rancher Desktop (not the recommended path)</summary>

- **Docker Desktop**: industry standard; license restrictions apply to organizations.
  Its container command is in [5.3](#53-other-ways-to-run-the-container).
- **Rancher Desktop**: open source (SUSE). GUI applications do not work correctly
  (Alpine-based VM, limited WSLg integration).

</details>

---

## 4. Pull the `sand-dev` Image

Several image variants exist; this guide uses the CPU-only `sand-dev-cpu`.

```powershell
podman pull baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
podman images
```

Or from the Podman Desktop GUI: **Images** → **Pull**, enter
`baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu`.

---

## 5. Run the `sand-dev` Container

One script creates a single container that you can use in two ways:

- **Interactive shell** (`podman exec`): needed for GUI applications (e.g. `sand-viewer`).
- **SSH**: for tools that connect remotely, such as VS Code Remote-SSH, Visual Studio
  (see [6.2](#62-visual-studio-community)), JetBrains remote development, file transfer
  (SCP/SFTP/SSHFS) and port forwarding to services running in the container.

The script uses Podman. Docker users: see [5.3](#53-other-ways-to-run-the-container).

### 5.1 Create the container

**1. Generate an SSH key** (ECDSA), producing `id_ecdsa` and `id_ecdsa.pub` in `%USERPROFILE%\.ssh`:

```powershell
ssh-keygen -t ecdsa -b 256
```

**2. Run the script** [`create-sand_dev-container.cmd`](uploads/create-sand_dev-container.cmd) from a
directory that contains the three project folders (it stops with a reminder otherwise):

```
WORKDIR/                    <- run the script from here
├── create-sand_dev-container.cmd
├── sandreco-experimental/
├── sand-viewer/
└── duneanaobj/
```

```powershell
.\create-sand_dev-container.cmd
```

> **⚠️ Re-running the script deletes the existing `sand-dev` container** and everything outside
> the mounted folders (e.g. a build in `/home/sand/build`). After a Windows restart the container
> is only stopped: use `podman start sand-dev`.

### 5.2 Connect

```powershell
# Interactive shell (GUI applications work here; exiting does NOT stop the container)
podman exec -it sand-dev bash

# SSH (no password: key authentication)
ssh -p 2222 -i $env:USERPROFILE\.ssh\id_ecdsa root@localhost
```

For a shorter command, add this to `~/.ssh/config` and use `ssh sand-dev`:

```
Host sand-dev
  HostName localhost
  User root
  Port 2222
  IdentityFile ~/.ssh/id_ecdsa
```

Never use `podman attach` or `podman start -ia` on this container (they attach to PID 1).

### 5.3 Other ways to run the container

<details>
<summary>Manual commands: Podman with GUI, Docker Desktop, SSH-only</summary>

All examples share `c:\WORKSPACE` with the container.

**Podman, interactive with GUI** (the container stops when you exit: restart with
`podman start -i sand-dev`, remove with `podman rm sand-dev`):

```powershell
podman run -it `
  -v c:\WORKSPACE:/mnt/d:z `
  -v /mnt/wslg/.X11-unix:/tmp/.X11-unix `
  -v /mnt/wslg:/mnt/wslg `
  -e DISPLAY=:0 `
  -e WAYLAND_DISPLAY=wayland-0 `
  -e XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir `
  -e PULSE_SERVER=/mnt/wslg/PulseServer `
  --name sand-dev `
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

**Docker Desktop, interactive with GUI** (Rancher Desktop: GUI does not work, see
[3.2](#32-other-container-managers)):

```powershell
docker run -it `
  -v c:\WORKSPACE:/mnt/d:z `
  -v /run/desktop/mnt/host/wslg/.X11-unix:/tmp/.X11-unix `
  -v /run/desktop/mnt/host/wslg:/mnt/wslg `
  -e DISPLAY=:0 `
  -e WAYLAND_DISPLAY=wayland-0 `
  -e XDG_RUNTIME_DIR=/mnt/wslg/runtime-dir `
  -e PULSE_SERVER=/mnt/wslg/PulseServer `
  --name sand-dev `
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

**Podman, SSH-only with a single folder** (after generating the key as in 5.1; connect as in 5.2,
using `sand-dev-ssh` as the host name):

```powershell
podman run -it -d `
  -v c:\WORKSPACE\sandreco-experimental:/home/sand/sandreco-experimental:z `
  -p 2222:22 `
  -e USER_SSH_KEY="$(Get-Content $env:USERPROFILE\.ssh\id_ecdsa.pub)" `
  --name sand-dev-ssh `
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

</details>

---

## 6. Setup an IDE

### 6.1 Visual Studio Code

_This section needs to be verified._

Install [Visual Studio Code](https://code.visualstudio.com/) on the host (Windows).
There are two ways to work inside the container:

- **Remote - SSH** extension: connect to the container over SSH (host `sand-dev`, see [5.2](#52-connect)).
- **Dev Containers** and **Container Tools** extensions: attach to the running container.
  Setting: *Dev › Containers: Docker Path* = `podman`.

### 6.2 Other IDE and file tools
<details>
<summary>Visual Studio Community (Full IDE)</summary>

> ⚠️ *Section to be verified.*

#### 1. Installation
1. Download [Visual Studio Community](https://visualstudio.microsoft.com/free-developer-offers/).
2. Select the workload: **Linux, Mac, and Embedded development with C++** (under *Other sets and tools*).
3. Recommended Language Pack: **English**.

#### 2. SSH Connection Configuration
1. Run Visual Studio and click **Continue without Code** on the start window.
2. Go to **Tools** → **Connection Manager** → **Add...**
3. Configure the SSH target:
   - **Host Name:** `localhost`
   - **Port:** `2222`
   - **Username:** `root`
   - **Authentication Type:** Private Key (use the `id_ecdsa` file generated in step 5.1).

#### 3. Opening the Project and CMake
1. Open the local source folder: **File** → **Open** → **Folder...**
2. *Note:* Ignore the automatic CMake generation that starts and fails.
3. In the Standard Toolbar, open the **Target System** selector → select **Localhost** or go **Manage connections...** → **Add**, select the SSH target

#### 4. Build Configuration
1. Next to the Target System, open the **Configuration** selector (e.g., *x64-Debug*) and add a new configuration (**Linux-GCC-Release** or **Linux-GCC-Debug**).
2. In the scrollable options panel on the left, set:
   - **Configuration Type:** `Release` (for Linux...Release) or `RelWithDebInfo` (for Linux...Debug).
   - **Remote machine name:** `localhost (username=root, port=2222)`.
3. Scroll to the bottom, click **Show advanced settings**, and set:
   - **CMake generator:** `Unix Makefiles`
   - **IntelliSense Mode:** `linux-gcc-x64`

> ℹ️ **Important Notes:**
> * Visual Studio will copy and sync sources to the remote server in the `$HOME/.vs` folder (including build and default install folders).
> * For `sand-dev-cpu`, `$HOME` is `/root`.
</details>


<details>
<summary>SCP/SFTP file transfer</summary>

Optional: transfer files between the host and the container over SSH, with a client that
supports OpenSSH key authentication.

- WinSCP does not work (it needs PuTTY-format keys, not OpenSSH keys).
- MobaXterm should work (not tested).
- Mount the container as a Windows drive with [SSHFS-Win](https://github.com/winfsp/sshfs-win)
  (`winget install SSHFS-Win.SSHFS-Win`); the GUI
  [sshfs-win-manager](https://github.com/evsar3/sshfs-win-manager) helps with configuration.

</details>
---

## 7. Sandreco

### 7.1 Download `sandreco`

Clone on the host:

```powershell
git clone https://baltig.infn.it/dune/sandreco-experimental.git
```

### 7.2 Dependencies

`duneanaobj` (CAF-like output objects, hosted at https://github.com/DUNE/duneanaobj.git) is
installed automatically by CMake's **FetchContent** during configuration.

**Windows note:** FetchContent runs `git` inside the container and can fail if the build
directory is on an NTFS-mounted volume (such as `/home/sand/sandreco-experimental/build`).
Build in a Unix directory instead, e.g. `/home/sand/build` (recommended). If you really need
to build on NTFS, mark the directory as safe for Git:

```bash
git config --global --add safe.directory '*'
```

### 7.3 Build sandreco

Inside the container, from `/home/sand`:

```bash
mkdir build && cd build
cmake -S .. -B .
cmake --build . --parallel --target install
```

Optional install prefix: add `-DCMAKE_INSTALL_PREFIX=/usr/local/` to the `cmake` configure command.

Alternative build, from the build directory: `make -j$(nproc) && make install`.

### 7.4 Run sandreco

TODO

---

## 8. Sandreco operations

### 8.1 Fake-Reco / Fast-Reco

1. Switch `sandreco` to a branch containing fake-reco.
2. Rebuild `sandreco`.

**Fake-Reco test files (temporary, to be removed once the `sand-dev` image is updated)**

Copy this file from neutrino-01:

```
/storage/gpfs_data/neutrino/users/gsantoni/ND_Production_main/workspace/output/productions-full-prod-02-12/run-convert4sandreco/full-events/OVERLAY/0000000/full-events.0000000.OVERLAY.root
```

to:

```
/usr/local/share/sandreco/data/test/
```
