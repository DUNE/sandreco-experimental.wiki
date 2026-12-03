# Quick Start (Windows + Podman Desktop)

Set up a `sandreco` development environment on Windows using **WSL2** and **Podman Desktop**, and build `sandreco` inside the `sand-dev` container.

## Table of Contents

- [1. Environment Overview](#1-environment-overview)
- [2. Prerequisites & Repositories](#2-prerequisites--repositories)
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
- [7. Build & Run Sandreco](#7-build--run-sandreco)
  - [7.1 Dependencies](#71-dependencies)
  - [7.2 Build sandreco](#72-build-sandreco)
  - [7.3 Run sandreco](#73-run-sandreco)
- [8. Sandreco Operations](#8-sandreco-operations)
  - [8.1 Fake-Reco / Fast-Reco](#81-fake-reco--fast-reco)
- [9. Troubleshooting](#9-troubleshooting)

---

## 1. Environment Overview

Source code lives on Windows; compilation and execution happen inside the Linux container.

```mermaid
flowchart LR
    Host["<b>Host (Windows)</b><br/>Source Code • Git • IDE"]
    WSL["<b>WSL2 Layer</b><br/>Podman Engine"]
    Container["<b>Container (sand-dev)</b><br/>CMake • Build - Install (*) • Run"]

    Host <--> WSL <--> Container
```

_( \* ) Build and install directories must live inside the container's native filesystem (e.g. `/home/sand/build`), not on the Windows-mounted NTFS drive (required by `cmake` / `FetchContent` and for I/O performance)._

---

## 2. Prerequisites & Repositories

| Requirement | Action / Verification |
|-------------|-----------------------|
| **OS** | Windows 10 / 11 with **WSL2** enabled. |
| **WSL Update** | Run `wsl --update` and verify with `wsl -l -v` in PowerShell. |
| **Git Access** | Access to [Baltig (`baltig.infn.it/dune`)](https://baltig.infn.it/dune) and [GitHub (`DUNE`)](https://github.com/DUNE). |

**Clone the repositories on Windows** inside your workspace folder (e.g. `C:\WORKSPACE`):

```powershell
mkdir C:\WORKSPACE && cd C:\WORKSPACE
git clone https://baltig.infn.it/dune/sandreco.git    sandreco
git clone https://baltig.infn.it/dune/sand-viewer.git sand-viewer
git clone https://github.com/DUNE/duneanaobj.git      duneanaobj
```

---

## 3. Container Management Application

This guide recommends **Podman Desktop** (open source, daemonless).

### 3.1 Podman Desktop

1. **Install:** Download from [podman-desktop.io](https://podman-desktop.io/). Choose *"Only for me"* or *"Everyone"* and allow public/private network access.
2. **Initialize:** Start Podman Desktop → open **Dashboard** → click **Set Up** if prompted → select **WSL v2** and complete the wizard.
3. **Verify status:** In Podman Desktop (**Dashboard** → **Podman** tab), status must be `RUNNING` *(if `STOPPED`, click **Start**; if `INSTALLED BUT NOT READY`, click **Initialize and Start**)*.  
   *(Optional CLI check in PowerShell)*: `wsl -l -v` → expected: `podman-machine-default   Running   2`.
4. **Test the setup:** Run the example container offered in Podman Desktop.  
   *(Optional CLI check in PowerShell)*: `podman run --rm quay.io/podman/hello:latest`


   > [!CAUTION]
   > **Known issue (`crun: controller 'pids' is not available`):**
   > Affects **WSL 3.0.x (early `6.18.x` kernels)** paired with **Podman `< 6.2.0`** 
   > ([podman#29874](https://github.com), [podman#29909](https://github.com)).
   > **Fix:** Run `wsl --update` (kernel `6.18.58.1+`), upgrade Podman to **`6.2.0+`**,
   > and restart (`podman machine stop && podman machine start`).
   > 
   > <details>
   > <summary>Workaround if you cannot upgrade (disables cgroup limits)</summary>
   >
   > Run inside the Podman Machine (`podman machine ssh`):
   > 
   > ```bash
   > mkdir -p ~/.config/containers/containers.conf.d
   > printf '[containers]\ncgroups = "disabled"\n' > ~/.config/containers/containers.conf.d/cgroups.conf
   > systemctl --user restart podman.socket
   > exit
   > ```
   >
   > Then restart from PowerShell: `podman machine stop && podman machine start`
   > *(Alternative: use the Hyper-V provider instead of WSL. Note: `--rootful` does not fix this.)*
   > 
   > </details>

### 3.2 Other container managers

<details>
<summary>Docker Desktop and Rancher Desktop (not recommended)</summary>

- **Docker Desktop:** Industry standard; commercial license restrictions apply to organizations. See [5.3](#53-other-ways-to-run-the-container) for the run command.
- **Rancher Desktop:** Open source (SUSE). GUI applications do not work properly (Alpine-based VM, limited WSLg integration).

</details>

---

## 4. Pull the `sand-dev` Image

This guide uses the standard CPU-only **`sand-dev-cpu`** variant (recommended for most users; other variants exist in the registry).

Pull via Podman Desktop GUI (**Images** → **Pull**) or PowerShell:

```powershell
podman pull baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
podman images
```

---

## 5. Run the `sand-dev` Container

There are several ways to create and use a development container depending on your workflow. **Using the provided script is recommended**: it creates a single `sand-dev` container that supports both **interactive shell** (with GUI) and **SSH** access, covering all common use cases out of the box.

### 5.1 Recommended Setup (Script: Interactive Shell + SSH)

All commands in this section are executed **from PowerShell on Windows**.

**1. Create the container**

1. **Generate an SSH key** (ECDSA) in your Windows user `.ssh` folder (`C:\Users\<username>\.ssh`):
   ```powershell
   ssh-keygen -t ecdsa -b 256
   ```
   *(Press Enter to accept the default path `$env:USERPROFILE\.ssh\id_ecdsa`).*

2. **Run [`create-sand_dev-container.cmd`](uploads/create-sand_dev-container.cmd)** from your workspace directory (e.g. `C:\WORKSPACE`, replace with your own path):
   ```text
   C:\WORKSPACE\               <- run the script from here
   ├── create-sand_dev-container.cmd
   ├── sandreco/
   ├── sand-viewer/
   └── duneanaobj/
   ```
   ```powershell
   .\create-sand_dev-container.cmd
   ```

After a Windows restart, the container is only stopped: resume it from PowerShell with `podman start sand-dev`.

> [!WARNING]
> Re-running `create-sand_dev-container.cmd` **deletes the existing `sand-dev` container** and everything outside mounted folders (such as `/home/sand/build`).

**2. Connect to the container**

Run these commands **from PowerShell on Windows**:

| Mode | PowerShell Command | Best For |
| :--- | :--- | :--- |
| **Interactive Shell** | `podman exec -it sand-dev bash` | **GUI apps** (e.g. `sand-viewer`) and terminal builds. Exiting does not stop the container. |
| **SSH** | `ssh -p 2222 -i $env:USERPROFILE\.ssh\id_ecdsa root@localhost` | **Remote IDEs** (VS Code, Visual Studio, JetBrains), SCP/SSHFS, and port forwarding. |

Optional shortcut: create or edit `C:\Users\<username>\.ssh\config` (`$env:USERPROFILE\.ssh\config`) with the block below to connect simply via `ssh sand-dev`:

```text
Host sand-dev
  HostName localhost
  User root
  Port 2222
  IdentityFile ~/.ssh/id_ecdsa
```

> [!IMPORTANT]
> Never use `podman attach` or `podman start -ia` on this container (they attach directly to PID 1).

### 5.2 Alternative Manual Setups

<details>
<summary>Manual commands: Podman with GUI, Podman SSH-only, Docker Desktop</summary>

> [!NOTE]
> Replace `C:\WORKSPACE` with your actual local workspace directory path in all commands below.

**Podman, interactive with GUI** *(container stops on exit; restart with `podman start -i sand-dev`)*:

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

**Podman, SSH-only (single folder)**:

```powershell
podman run -it -d `
  -v c:\WORKSPACE\sandreco:/home/sand/sandreco:z `
  -p 2222:22 `
  -e USER_SSH_KEY="(Get-Content env:USERPROFILE\.ssh\id_ecdsa.pub)" `
  --name sand-dev-ssh `
  baltig.infn.it:4567/dune/sand-ci/sand-dev-cpu
```

**Docker Desktop, interactive with GUI**:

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

</details>

---

## 6. Setup an IDE

### 6.1 Visual Studio Code

> [!note]
>
> _Section to be verified._

Install [Visual Studio Code](https://visualstudio.com) on Windows and choose one workflow:

- **Remote - SSH** extension: connect using host `sand-dev` (see [5.2](#52-connect)).
- **Dev Containers** + **Container Tools** extensions: attach to the running container (set _Dev › Containers: Docker Path_ = `podman`).

### 6.2 Other IDE and file tools

<details>
<summary>Visual Studio Community (Full IDE)</summary>

> [!NOTE]
> *Section to be verified.*

1. **Install:** Download [Visual Studio Community](https://microsoft.com) with workload **Linux, Mac, and Embedded development with C++** (English language pack recommended).
2. **Configure SSH Target:**
   - Launch Visual Studio and click **Continue without code** on the start window.
   - Go to **Tools** → **Connection Manager** → **Add...** → Host: `localhost`, Port: `2222`, User: `root`, Auth: Private Key (`id_ecdsa`).
3. **Open Project & Select Target:**
   - Go to **File** → **Open** → **Folder...** and select your local repo *(ignore the initial CMake auto-generation error)*.
   - In the top toolbar, click the first dropdown (showing `Local Machine` / `Localhost`) → **Manage connections...** → **Add** → select your SSH target (`localhost (username=root, port=2222)`).
4. **Configure CMake Build:**
   - Next to the target dropdown in the top toolbar, click the configuration dropdown (showing `x64-Debug`) → **Manage Configurations...** → click **`+`** to add **Linux-GCC-Release** or **Linux-GCC-Debug**.
   - In the scrollable settings panel on the left, set:
     - **Configuration Type:** `Release` *(for Linux-GCC-Release)* or `RelWithDebInfo` *(for Linux-GCC-Debug)*
     - **Remote machine name:** `localhost (username=root, port=2222)`
   - Scroll to the bottom, click **Show advanced settings**, and set:
     - **CMake generator:** `Unix Makefiles`
     - **IntelliSense Mode:** `linux-gcc-x64`

*(Note: Visual Studio syncs sources to `$HOME/.vs` inside the container, where `$HOME` is `/root`).*

</details>


<details>
<summary>SCP/SFTP file transfer</summary>

- **[SSHFS-Win](https://github.com/winfsp/sshfs-win):** Mount the container as a Windows drive, install via `winget install SSHFS-Win.SSHFS-Win` (GUI: [sshfs-win-manager](https://github.com)).
- **[MobaXterm](https://mobaxterm.mobatek.net/):** Supports OpenSSH keys natively (untested).
- **WinSCP:** Not supported out-of-the-box (requires `.ppk` format keys instead of OpenSSH keys).

</details>

---

## 7. Build & Run Sandreco

### 7.1 Dependencies

`duneanaobj` is fetched automatically by CMake's **FetchContent** during configuration.

> [!tip]
>
> **Windows NTFS Performance & Git Fix:** Building on a Windows-mounted NTFS folder (e.g. `/home/sand/sandreco-experimental/build`) is slow and can trigger Git ownership errors during `FetchContent`. Always build inside a native container directory like `/home/sand/build`. If you must build on NTFS, run: `git config --global --add safe.directory '*'`

### 7.2 Build sandreco

Inside the container:

```bash
mkdir -p /home/sand/build && cd /home/sand/build
cmake -S /home/sand/sandreco -B .
cmake --build . --parallel --target install
```

- **Custom install path:** Add `-DCMAKE_INSTALL_PREFIX=/usr/local/` to the `cmake -S ...` command.
- **Alternative build command:** `make -j$(nproc) && make install`.

### 7.3 Run sandreco

_TODO_

---

## 8. Sandreco Operations

### 8.1 Fake-Reco / Fast-Reco

> [!NOTE]
> *Section to be verified.*

_(Temporary until `sand-dev` image is updated)_ Copy the test file from `neutrino-01` into the container:

| Source (`neutrino-01`) | Destination (Container) |
|------------------------|-------------------------|
| `/storage/gpfs_data/neutrino/users/gsantoni/ND_Production_main/workspace/output/productions-full-prod-02-12/run-convert4sandreco/full-events/OVERLAY/0000000/full-events.0000000.OVERLAY.root` | `/usr/local/share/sandreco/data/test/` |

---

## 9. Troubleshooting

<details>
<summary><code>crun: controller 'pids' is not available</code> when starting containers</summary>

Known cgroup delegation bug affecting **WSL 3.0.x (early `6.18.x` kernels)** paired with **Podman `< 6.2.0`** ([podman#29874](https://github.com), [podman#29909](https://github.com)).

- **Recommended fix:** Run `wsl --update` (kernel `6.18.58.1+`), upgrade Podman to **`6.2.0+`**, and restart (`podman machine stop && podman machine start`).
- **Workaround (if you cannot upgrade):** Run inside `podman machine ssh`:
  ```bash
  mkdir -p ~/.config/containers/containers.conf.d
  printf '[containers]\ncgroups = "disabled"\n' > ~/.config/containers/containers.conf.d/cgroups.conf
  systemctl --user restart podman.socket
  exit
  ```
  Then restart from PowerShell: `podman machine stop && podman machine start`.

</details>

<details>
<summary>SSH connection fails: <code>REMOTE HOST IDENTIFICATION HAS CHANGED</code></summary>

Re-running `create-sand_dev-container.cmd` recreates the container and generates a new SSH host key. Remove the old key from Windows `known_hosts`:

```powershell
ssh-keygen -R "[localhost]:2222"
```

</details>

<details>
<summary>DNS / Network failure inside container (e.g. after toggling a VPN)</summary>

WSL2 does not always update DNS settings when a VPN is connected or disconnected while the VM is running. Restart the Podman machine from PowerShell:

```powershell
podman machine stop
podman machine start
```

</details>

<details>
<summary>GUI applications (<code>sand-viewer</code>, ROOT) fail with <code>cannot open display</code></summary>

1. Enter the container via `podman exec -it sand-dev bash` (WSLg GUI forwarding is not active over SSH).
2. If WSLg stopped responding after Windows sleep/hibernation, reset WSL from PowerShell:
   ```powershell
   wsl --shutdown
   podman machine start
   podman start sand-dev
   ```

</details>

<details>
<summary>Reset / Reinstall Podman Machine (or free disk space)</summary>

Clean unused images and build cache without deleting your container:

```powershell
podman image prune -a
```

Completely reset the Podman VM (**deletes all containers and images**):

```powershell
podman machine rm
podman machine init
wsl -l -v
```

*(If Podman was already uninstalled, remove the WSL distro directly with `wsl --unregister podman-machine-default` before reinstalling).*

</details>
