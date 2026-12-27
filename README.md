<div align="center">
  <img src="public/mark.svg" width="88" height="88" alt="Nexus Optimizer">
  <h1>Nexus Optimizer</h1>
  <p>Monitor hardware, review cleanup options and manage power profiles.</p>
  <p><a href="README.md">English (US)</a> · <a href="README.pt-BR.md">Português (Brasil)</a></p>

  <a href="https://github.com/sleeepbr/nobara-optimizer/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/sleeepbr/nobara-optimizer?include_prereleases&amp;label=latest%20release&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/sleeepbr/nobara-optimizer/total?label=downloads&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/sleeepbr/nobara-optimizer?label=stars&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <a href="https://github.com/sleeepbr/nobara-optimizer/issues"><img alt="Issues" src="https://img.shields.io/github/issues/sleeepbr/nobara-optimizer?label=issues&amp;style=flat-square&amp;labelColor=141518&amp;color=efc578"></a>
  <img alt="Windows 10 / 11 · Nobara Linux" src="https://img.shields.io/badge/Windows_10_%C2%B7_11-Nobara_Linux-efc578?style=flat-square&amp;labelColor=141518">

  <p><a href="https://github.com/sleeepbr/nobara-optimizer/releases/tag/v2.0.0-alpha.1"><img alt="Download the alpha v2.0.0-alpha.1" src="https://img.shields.io/badge/Download-v2.0.0--alpha.1-efc578?style=for-the-badge&amp;labelColor=141518&amp;logo=github&amp;logoColor=efc578"></a></p>

**[Windows x64 · EXE](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64-setup.exe)** · **[Windows x64 · MSI](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64_en-US.msi)** · [All releases](https://github.com/sleeepbr/nobara-optimizer/releases)

</div>

[![Nexus Optimizer dashboard](docs/images/dashboard.png)](docs/images/dashboard.png)

> [!IMPORTANT]
> **v2.0.0-alpha.1 · Alpha** — Windows installers are available. Nobara desktop support is experimental. Start in dry run and review every change.

## What is Nexus Optimizer?

Nexus Optimizer brings hardware monitoring, cleanup and power settings into one desktop app. Start with the dashboard, inspect a proposed change, then simulate it before deciding whether to apply it. The interface supports US English and Brazilian Portuguese.

Previously known as **Nobara Optimizer**, the project started as a Bash and KDialog utility for KDE Plasma. The [original edition](docs/nobara-optimizer.md) remains available with its own installer, diagnostics and reports.

## Features

### Implemented in the alpha

| Area | What you can do |
| --- | --- |
| Dashboard & hardware | Track CPU, RAM and disk usage, uptime, CPU frequency and recent activity. Inspect GPU usage, dedicated memory, drivers and temperatures where available. |
| System Cleaner | Review eligible files by category or individually. Compare the estimated size with the logical size of deleted files. |
| Gaming | Inspect available power profiles and the ten processes using the most memory. On Windows, review Game Mode. |
| Windows tools | List stopped automatic services, current-user Appx packages and recognized startup entries. A stopped service alone does not establish a fault. |
| History & settings | Export the activity log as JSON, switch themes and languages, adjust notifications and pause or change the monitoring interval. |

Missing readings appear as unavailable. On Windows, GPU utilization reflects the busiest engine across adapters, while dedicated memory usage is summed. The displayed model and driver identify the first adapter. GPU polling waits at least 20 seconds between requests.

### Experimental changes

These actions are implemented and can change your system. Review each selection in **Dry run** first.

- **Cleanup** considers regular files at least seven days old, directly inside the folders below. Select up to 200 items per batch. Logical file sizes can differ from the disk space recovered.
- **Power profiles** use `powercfg` on Windows and `powerprofilesctl` on Nobara. Performance profiles can increase heat and power draw. No FPS gain is guaranteed.
- **Windows settings** cover Game Mode, transparency, background access for UWP apps and supported current-user `Run` entries with a recognized `StartupApproved` state. Background restrictions can delay notifications.
- **Debloat** allows removal only for eligible Microsoft packages listed below. Other packages stay protected. Removing an app may delete its local data.

<details>
<summary>Cleanup paths and removable package IDs</summary>

| OS | Temporary files | Cache |
| --- | --- | --- |
| Windows | `%LOCALAPPDATA%\Temp\*.tmp` | `%LOCALAPPDATA%\D3DSCache\*.bin` |
| Nobara | `~/.local/state/nobara-optimizer/tmp/probe.????????` | `~/.cache/thumbnails/normal/*.png` |

- `Microsoft.MicrosoftSolitaireCollection`
- `Microsoft.BingWeather`
- `Microsoft.ZuneMusic`
- `Microsoft.ZuneVideo`

</details>

## Screenshots

Select a screenshot to view it at its original resolution (1440 × 900).

<table>
  <tr>
    <td align="center" width="50%">
      <strong>Hardware monitor</strong><br>
      <a href="docs/images/hardware.png"><img src="docs/images/hardware.png" alt="Hardware monitor" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>System cleaner</strong><br>
      <a href="docs/images/cleaner.png"><img src="docs/images/cleaner.png" alt="System cleaner" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Gaming optimization</strong><br>
      <a href="docs/images/gaming.png"><img src="docs/images/gaming.png" alt="Gaming optimization" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Windows settings</strong><br>
      <a href="docs/images/windows.png"><img src="docs/images/windows.png" alt="Windows settings" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Debloat · Optional apps</strong><br>
      <a href="docs/images/debloat.png"><img src="docs/images/debloat.png" alt="Debloat · Optional apps" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Startup manager</strong><br>
      <a href="docs/images/startup.png"><img src="docs/images/startup.png" alt="Startup manager" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <strong>Backup and restore</strong><br>
      <a href="docs/images/backups.png"><img src="docs/images/backups.png" alt="Backup and restore" width="100%"></a>
    </td>
    <td align="center" width="50%">
      <strong>Activity logs</strong><br>
      <a href="docs/images/activity.png"><img src="docs/images/activity.png" alt="Activity logs" width="100%"></a>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <strong>About Nexus Optimizer</strong><br>
      <a href="docs/images/about.png"><img src="docs/images/about.png" alt="About Nexus Optimizer" width="50%"></a>
    </td>
  </tr>
</table>

## Compatibility and requirements

| Platform | Status | Runtime dependencies |
| --- | --- | --- |
| Windows 10 / 11 x64 | Alpha · EXE and MSI available | WebView2, Windows PowerShell and the Windows tools used by each feature |
| Nobara Linux | Experimental · build from source | WebKitGTK 4.1 and Bash. Profiles require a compatible power service. GPU details depend on `lspci`, DRM and sysfs. |

The desktop app checks for Nobara by distribution ID. Other Linux distributions and macOS are outside the supported targets. This alpha has no established minimum CPU, RAM or disk capacity.

## Installation

### Windows

1. Choose **one** x64 installer from the [alpha release](https://github.com/sleeepbr/nobara-optimizer/releases/tag/v2.0.0-alpha.1). The filenames use the internal version `2.0.0`.
2. Run the [EXE setup](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64-setup.exe) or the [MSI package](https://github.com/sleeepbr/nobara-optimizer/releases/download/v2.0.0-alpha.1/Nexus.Optimizer_2.0.0_x64_en-US.msi) and follow the installer prompts.
3. Open **Nexus Optimizer** as a regular user. Confirm that **Dry run** is active before reviewing a change.

### Nobara Linux

This alpha ships Windows installers only. To use the desktop edition on Nobara, follow the build instructions below and choose **either** the AppImage or the RPM. From the repository root, replace the example filename with the generated one.

**AppImage**

```bash
cd src-tauri/target/release/bundle/appimage
chmod +x "./Nexus.AppImage"
"./Nexus.AppImage"
```

**RPM**

```bash
cd src-tauri/target/release/bundle/rpm
sudo dnf install "./nexus.rpm"
```

For the classic KDE edition, follow the [Nobara Optimizer guide](docs/nobara-optimizer.md). The root-level `install.sh` installs only that edition.

## Development and builds

The desktop uses **Tauri 2**, **Rust** and **sysinfo** with PowerShell and Bash adapters. The interface uses **React**, **TypeScript**, **Vite**, **Tailwind CSS** and **Lucide**.

Use Git, Node.js 24 with npm and stable Rust with Cargo to match the [build workflow](.github/workflows/desktop.yml). On Windows, install the Visual Studio C++ build tools and Windows SDK. On Nobara, install the development packages for WebKitGTK 4.1, OpenSSL, librsvg and AppIndicator, plus a C++ compiler, `patchelf` and RPM build tools.

```sh
git clone --branch v2.0.0-alpha.1 https://github.com/sleeepbr/nobara-optimizer.git
cd nobara-optimizer
npm ci
npm run tauri dev
```

This checks out the alpha tag. For ongoing development, use the [development branch](https://github.com/sleeepbr/nobara-optimizer/tree/feature/windows-support) instead. Running `npm run dev` alone starts the web interface without the native backend.

### Checks

```sh
npm test
npm run build
cargo test --locked --manifest-path src-tauri/Cargo.toml
```

### Packages

Run the corresponding command on the target OS. Output goes to `src-tauri/target/release/bundle/`. The manual GitHub Actions workflow uploads build artifacts without publishing a release.

```sh
# Windows
npm run tauri build -- --bundles nsis,msi

# Nobara Linux
npm run tauri build -- --bundles appimage,rpm
```

## Safety, privacy and recovery

> [!WARNING]
> **Nexus cannot undo file deletion or app removal.** Back up important data before applying changes.

1. **Preview.** Each launch starts in dry run. Select items and choose **Review**. Simulations write to local history without applying the selected changes.
2. **Apply.** Switch to live changes, review the values and confirm. Rust checks the selection against the current inventory and records the previous values. A failure stops the batch. Earlier changes may remain.
3. **Restore.** In **Backup & Restore**, select a successful reversible operation. Restoration requires the current state to match the recorded result. On Windows, create system restore points manually in System Protection if enabled. Windows may request elevation.

**Local records.** Activity Logs shows the path to `activity.json` and exports JSON to Downloads. A SHA-256 checksum helps detect accidental corruption. If an entry remains `pending` after an interruption, verify the system state before retrying. Remove private paths, names and identifiers before sharing logs.

## Roadmap

Planned work, subject to change.

- [ ] Validate installation, removal and recovery across Windows 10 and 11.
- [ ] Test AppImage and RPM packages on Nobara before distribution.
- [ ] Expand sensor coverage and document multi-GPU behavior.
- [x] Publish the dashboard and feature gallery in both READMEs.

## Contributing

[Report a bug](https://github.com/sleeepbr/nobara-optimizer/issues/new) with the version, OS, reproduction steps, expected behavior and redacted error messages. Include your desktop session on Linux and whether dry run was active. For [pull requests](https://github.com/sleeepbr/nobara-optimizer/pulls), describe the affected platforms and checks performed. Use mocks for tests that would modify a real system.

No license file is included in this alpha.

---

<div align="center">

Created by <strong><a href="https://github.com/sleeepbr">sleepbr</a></strong> · Independent project unaffiliated with the Nobara Project

</div>
