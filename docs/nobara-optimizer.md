# Nobara Optimizer v1.0.0

[← Nexus Optimizer](../README.md) · [English](nobara-optimizer.md) · [Português](nobara-optimizer.pt-BR.md)

This guide covers the classic Bash and KDialog edition. Its menus are in Brazilian Portuguese.

Nobara Optimizer brings routine Linux maintenance, hardware diagnostics and gaming environment checks together in one lightweight Bash + KDialog application. It is intended to reduce repetitive terminal work after installation.

## Features

| Feature | What it offers |
| --- | --- |
| System maintenance | Selective DNF cache and archived journal cleanup; optional unused user Flatpak runtime removal |
| Gaming diagnostics | GPU, driver, Mesa, Vulkan, GameMode and power profile checks |
| Power profiles | Request performance mode and restore the saved previous profile when supported |
| Hardware and storage | CPU, RAM, temperatures, services, TRIM status and optional read-only LVM/SMART reports |
| Activity history | Local reports with command output, errors, duration and free-space changes |
| Desktop integration | KDE dialogs and a per-user application launcher |

## Quick start

Download and extract the [v1.0.0 source archive](https://github.com/sleeepbr/nobara-optimizer/archive/refs/tags/v1.0.0.zip), or clone the repository with Git:

```bash
git clone --branch v1.0.0 https://github.com/sleeepbr/nobara-optimizer.git
cd nobara-optimizer
```

Review the [requirements](#requirements) and scripts before running them. Then, as a regular user:

```bash
bash nobara-optimizer.sh --dry-run
bash install.sh
```

The first command lists actions only. The installer creates `~/.local/share/nobara-optimizer/` and a launcher in `~/.local/share/applications/`. Answer the desktop shortcut prompt or pass `--desktop` or `--no-desktop` to the installer. Existing destinations block installation. Uninstall before reinstalling.

Open **Nobara Optimizer** from the applications menu. Check the executable path before trusting a desktop shortcut. To run directly from the source directory, use `bash nobara-optimizer.sh`.

> [!WARNING]
> Cleanup operations permanently remove selected data. Performance mode can increase heat and power usage. No FPS improvement is guaranteed. Never run the entire application as root.

## Requirements

- Use a regular account in a Plasma session with D-Bus, KDialog with progress dialogs, one of `qdbus-qt6`, `qdbus6` or `qdbus`, and `flock`.
- Use Bash 4+ and standard GNU/Linux tools including coreutils, awk, grep, sed, findutils, util-linux, procps-ng and systemd. Uninstallation uses `cmp` from diffutils. The optional desktop shortcut uses `xdg-user-dir` or falls back to `$HOME/Desktop`.
- Administrative actions require `pkexec` and a Polkit authentication agent. The scripts look for `dnf`, `journalctl`, `pvs`, `lvs` and `smartctl` specifically under `/usr/bin/`.
- Other feature dependencies include `flatpak`, `lspci`, `sensors`, `rpm`, `gamemoded`, `vulkaninfo` and `powerprofilesctl` with a compatible power service. Missing tools can cause skipped actions or errors. The installer does not install dependencies.

## Using the menus

| Menu | What happens |
| --- | --- |
| Otimização segura | After confirmation, clears downloaded DNF packages and vacuums archived journal files older than 30 days. Checks TRIM status and resource usage. |
| Otimização personalizada | Select individual actions from the preset, unused user Flatpak runtimes or old application samples matching `tmp/probe.????????` with `find -mtime +7`. |
| Gaming Mode | Checks GPU and driver, Mesa RPMs, Vulkan, GameMode and power profiles. **Ativar desempenho** saves `balanced` or `power-saver` and requests `performance` if available. **Restaurar perfil anterior** restores the saved profile. |
| Diagnóstico completo | Reports kernel, CPU, RAM, temperatures, failed units, processes, services, mounts, TRIM and gaming checks. Choose **Não** for basic diagnostics or **Sim** to include read-only LVM and SMART queries. |
| Histórico de otimizações | Opens local reports, newest first, with command output, errors, duration and free space changes. |

## Distribution compatibility

These are code-based estimates for v1.0.0. No distribution has been verified end to end. The scripts check commands, not distribution identity.

| Distribution | Assessment | Reason |
| --- | --- | --- |
| Nobara Linux with KDE Plasma | Potentially compatible (intended target) | Designed for Plasma, DNF, RPM, systemd and Polkit. Check optional tools locally. |
| Fedora KDE Plasma Desktop | Potentially compatible | Similar desktop and package stack. Check KDialog, Qt D-Bus tools and administrative paths. |
| [Fedora Workstation](https://fedoraproject.org/workstation/) | Partially compatible | GNOME users need KDE dialog and Qt D-Bus tools. DNF and RPM checks may work. |
| [Bazzite](https://docs.bazzite.gg/General/FAQ/) | Partially compatible | The KDE image may support diagnostics. DNF cache cleanup does not manage image deployments. Avoid the preset. |
| [Ultramarine Linux](https://wiki.ultramarine-linux.org/en/release/errata/) | Potentially compatible with KDE Plasma | Fedora-style DNF/RPM stack. Other desktops may lack the GUI tools. |
| Arch Linux | Unsupported | Plasma may run the interface, but there is no pacman integration or equivalent package query. |
| Ubuntu | Unsupported | No APT/dpkg integration. KDE tools are also required. |
| Linux Mint | Unsupported | APT/dpkg and Cinnamon do not provide the expected RPM package checks and Plasma toolset by default. |
| Windows 10/11 (including WSL as a Windows optimizer) | Unsupported | Requires Linux desktop and package-management tools; it does not optimize the Windows host. |
| macOS | Unsupported | Does not provide the expected Linux system and packaging tools. |

## Safety and limitations

- Never run as root. Review each Polkit request, including separate disk queries. Even the preset permanently deletes data. The active journal is excluded. Packages and runtimes may require downloading again. There is no general personal file or system temporary directory cleanup.
- Performance mode may persist and increase heat and power use. Restore the profile before uninstalling. A failed switch can leave `previous-profile` in place. GameMode is queried only. There is no automatic tuning, overclocking or FPS guarantee.
- Reports under `~/.local/state/nobara-optimizer/` may include paths, process names and hardware identifiers. They stay local without automatic expiration. Redact before sharing.
- Space figures measure net change on `/` only, including concurrent writes. CPU is a lifetime average. RSS can count shared memory multiple times. Alerts at 80% of one core or 10% of RAM are estimates.
- TRIM checks inspect discard support and systemd scheduling only. A timer cannot confirm coverage of every LVM segment. SMART checks target `sdX` and `nvmeXnY` disks and may wake them. USB bridges, RAID and vendor formats can obscure results. Missing data does not establish drive health.

## Uninstall

Restore the power profile, close the application and run the installed uninstaller. Enter `s` to confirm. Reports, extra files and modified launchers remain.

```bash
bash "$HOME/.local/share/nobara-optimizer/uninstall.sh"
```

## Tests

```bash
bash tests/run.sh
```

Run from a checkout with executable scripts. The suite uses a temporary home directory, checks Bash syntax and launchers, and simulates cleanup, privileged commands, power changes and dialogs. It requires `desktop-file-validate` and executable paths for DNF, journalctl and smartctl. It does not validate real Polkit prompts or Plasma rendering.
