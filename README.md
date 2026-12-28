# Zero1Local

<!-- GIGABYTE GROVE REPOSITORY BADGES START -->
<p align="center">
  <a href="https://github.com/gigabytegrove/zero1local"><img alt="GitHub repository" src="https://img.shields.io/badge/GitHub-Repository-181717?logo=github&logoColor=white"></a>
  <a href="https://github.com/gigabytegrove/zero1local/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/gigabytegrove/zero1local?style=flat&label=Stars&logo=github"></a>
  <a href="https://github.com/gigabytegrove/zero1local/issues"><img alt="Issues" src="https://img.shields.io/badge/Issues-View-555555?logo=github"></a>
  <a href="https://github.com/gigabytegrove/zero1local/releases"><img alt="Releases" src="https://img.shields.io/badge/Releases-View-555555?logo=github"></a>
  <a href="https://paypal.me/gigabytegrove"><img alt="Donate via PayPal" src="https://img.shields.io/badge/Donate-PayPal-0070BA?logo=paypal&logoColor=white"></a>
</p>
<p align="center">
  <a href="https://github.com/gigabytegrove/zero1local">Repository</a> · <a href="https://github.com/gigabytegrove/zero1local/stargazers">Stars</a> · <a href="https://github.com/gigabytegrove/zero1local/issues">Issues</a> · <a href="https://github.com/gigabytegrove/zero1local/releases">Releases</a> · <a href="https://paypal.me/gigabytegrove">Donate via PayPal</a>
</p>
<!-- GIGABYTE GROVE REPOSITORY BADGES END -->

[![Join the Gigabyte Grove Discord](https://img.shields.io/badge/Discord-Join%20Our%20Community-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/6Nvbc5cjtj)

**Join the Gigabyte Grove community.** Join our [official Discord community](https://discord.gg/6Nvbc5cjtj) to get faster help, connect with other users and developers, suggest features, test upcoming releases, and contribute to the development and continued support of this project.


<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/zero1-local-logo-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="./assets/zero1-local-logo-light.png">
    <img src="./assets/zero1-local-logo-light.png" alt="Zero1Local — NAS management for YXS / IronCow Zero1" width="520">
  </picture>
</p>

**Local-first NAS management software for YXS / IronCow Zero1 appliances.**

Zero1Local modernizes supported YXS / IronCow Zero1 network-attached storage devices with a browser-based management interface for files, storage, network sharing, backup and replication, applications, appliance health, updates, and recovery. Core NAS functionality stays on your network and does not require a manufacturer cloud account.

**Developed and released by [Gigabyte Grove](https://github.com/gigabytegrove).** Originally created by Brad Trammell.

[Releases and downloads](https://github.com/gigabytegrove/zero1local/releases) · [Release history](RELEASE-HISTORY.md)

**Current Stable release (REQUIRED UPDATE):** [v1.6.1](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.1) — December 26, 2026. · [Report an issue](https://github.com/gigabytegrove/zero1local/issues)

| Official v1.6.1 downloads | Purpose |
| --- | --- |
| [Windows installer](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/Install-Zero1Local.ps1) | Downloads and verifies the release, then runs the Windows installer |
| [Linux installer](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/Install-Zero1Local.sh) | Installs from a Linux computer on the same private network |
| [Production ZIP](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/Zero1Local-v1.6.1-production.zip) | Complete installation package and online-update payload |
| [SHA-256 checksums](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/SHA256SUMS.txt) | Verify the downloaded release assets |

Production ZIP SHA-256: `1f7df42c756aeabcb2e6ab3fde432785f54eea5478b84455cbecb392d5a3cbb8`

> [!IMPORTANT]
> **Required update:** Install v1.6.1 as soon as possible on affected earlier versions to stop unnecessary DNS traffic. Installation must be initiated by the administrator.

**Already running Zero1Local?** Use **Software Updates → Check now** in the management interface. v1.6.1 is available on Stable, Beta and Alpha channels; no channel change is necessary.

> [!CAUTION]
> **BACK UP YOUR DATA OUTSIDE THE NAS FIRST.** Installation, recovery, upgrades, storage migration, power interruptions, or hardware faults can cause service interruption or permanent data loss. Verify that you can restore from your independent backup. A second folder or drive inside the same appliance is not an independent disaster-recovery backup.

## What's new in v1.6.1

- Corrects excessive upstream DNS requests caused by unresolved local appliance hostnames.
- Reconciles local hostname mappings at startup and after configuration changes, without DNS polling.
- Preserves factory and administrator hosts entries and replaces only stale Zero1Local-owned entries.
- Uses an address-independent loopback mapping and backs off failed reconciliation attempts.
- Retains existing installation, update, rollback, recovery, SMB, NFS and Docker architecture.

See the [v1.6.1 release notes](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.1) for details. No DNS server, firewall or storage configuration changes are required.

## Features

| Category | What Zero1Local manages |
| --- | --- |
| **Storage** | Disks and SMART health, Main Storage, supported single-disk/RAID0/RAID1 setup and adoption, USB storage, guarded storage operations |
| **Files & sharing** | Browser File Manager, shared folders, users, groups, account policies, SMB, optional NFSv3 and Collabora Office integration |
| **Protection** | Local/USB backup and restore, **native NAS-to-NAS replication**, appropriate filesystem-native snapshots where available |
| **Applications** | Docker containers, images, networks, volumes, Compose stacks, built-in and custom application catalog |
| **Connectivity** | LAN settings, hostnames, DNS, VLANs, guarded network changes |
| **Monitoring** | Appliance health, Action Center, Task Center, Notifications, diagnostics and service state |
| **System** | In-UI software updater, maintenance, activity history, separate recovery and eligible rollback |
| **Phone Transfer** | Android USB/MTP file transfers on compatible hardware, optional managed offload workflows |
| **Guidance** | Built-in Help for the functions available on your appliance |

Availability varies by hardware, kernel capabilities, filesystem, installed services, and release.

### Interface and device controls

- **Users & Groups** has separate **Users**, **Groups**, and **Account Policies** pages.
- **Mobile access on your LAN:** authenticated Android/mobile pairing, access to permitted shared folders, browsing, uploads and downloads. No public port forwarding is needed.
- **System-managed device accounts** are protected and kept separate from regular file-access users.
- **Status lights** have in-app animated examples for steady, fast-flashing and slow-flashing green/yellow/red indicators. A yellow power light and a yellow drive light mean different things; use **Hardware → Customize lights** or **Help → Status light meanings** for the illustrated guide.
- **Quotas** require the supported filesystem/mount configuration and the `setquota` utility. Installing the optional tool does not automatically turn on filesystem quotas, remount your drives or reformat storage.

See the [LAN mobile and network guide](docs/LAN-MOBILE-AND-NETWORK.md) and [status-light guide](docs/STATUS-LIGHTS.md). These are user guides, not instructions to modify operating-system services.


## Hardware support

The primary platform is the **YXS / IronCow Zero1 NAS**. The established native hardware profile uses a **Rockchip RK3568 EVB8 LP4 V10 ARM64** board, a vendor **Debian 11** environment and **Linux 5.10.198** kernel, with separate internal system storage and user data normally mounted at `/disk0`.

| Component | Practical boundary |
| --- | --- |
| CPU | Native IronCow Rockchip RK3568 ARM64/AArch64 |
| Operating system | Existing vendor OS; this application is **not** a firmware or kernel replacement |
| Main Storage | Can adopt compatible existing single-disk, complete RAID0, or RAID1 configurations after positive identity checks |
| Array creation | Only implemented/proven creation paths are offered; do not assume arbitrary RAID creation |
| Drive replacement | Guarded, supported RAID1 scenarios only |
| Snapshots | Actual Btrfs subvolumes or ZFS datasets when supported; **not emulated** for XFS/ext4 |
| NFS | Optional userspace **NFSv3**, not kernel NFSv4 on the validated vendor profile |
| Other ARM64 NAS devices | Compatibility only until separately qualified; model-specific controls cannot be assumed |

Zero1Local uses the appliance's existing vendor operating system, kernel and boot environment. The underlying platform requires careful security management, including a private, appropriately segmented network.

### Storage safety

Zero1Local checks the physical identity of mounted Main Storage before allowing dependent services to treat it as writable data storage. If the expected array disappears, the application is designed to protect against silently writing data into the underlying root/eMMC mount directory. A degraded RAID1 still needs repair, while RAID0 provides no redundancy.

Never create test files in an unverified `/disk0` mount, run unplanned filesystem repair, or force array creation to work around a failed installation preflight.

## Files, sharing and applications

**Files and access:** Create and manage eligible shared folders; administer local users, groups, and permissions; work through the web File Manager; and share data using SMB or optional supported NFS services. Confirm that share paths actually reside on the expected mounted storage before changing permissions.

**Containers:** Manage Docker containers, Compose workloads, images, networks and volumes, deploy supported catalog applications, and add custom catalog images. Compatible existing Docker data is preserved. If containers appear missing, verify the actual Docker data root before making changes.

**Network controls:** Manage supported DNS, hostname, VLAN, and LAN settings, with safeguards for changes that could disconnect administrators. Avoid exposing any of these management services to the public Internet.

**Monitoring:** Home summarizes appliance health; Action Center identifies issues requiring attention, Task Center tracks operations, and Notifications presents notices and activity.

**Phone transfers:** USB/MTP is the primary established Android transfer path. Phone hardware and protocol availability vary. Unlock the device and select its file-transfer USB mode before expecting browsing/offload.

## Backups, replication and Syncria

Zero1Local provides native NAS protection and appliance replication. For cloud synchronization with a Zero1Local NAS or another NAS, use **[Syncria](https://github.com/gigabytegrove/syncria)**.

| Need | Recommended path |
| --- | --- |
| **Between supported Zero1Local NAS devices** | Zero1Local's built-in NAS-to-NAS replication |
| **Local or USB backup / restore** | Zero1Local's supported backup and restore workflows |
| **Cloud ↔ Zero1Local NAS or another NAS** | **[Syncria](https://github.com/gigabytegrove/syncria)** — independent Docker-based cloud and NAS synchronization |
| **Disaster recovery** | Independently verified backups, stored separately from both source and replica |

### Native NAS-to-NAS replication

Zero1Local provides appliance-to-appliance replication on trusted network paths without requiring a cloud account, Syncria, Docker, or a third-party management platform. Depending on the supported configuration, native replication uses secure SSH/rsync transport with a dedicated peer identity and tracked jobs. Replication is **not a substitute for backup**: file deletion, corruption and ransomware-encrypted content can be replicated.

### Cloud and NAS synchronization with Syncria

**[Syncria](https://github.com/gigabytegrove/syncria)** is the recommended companion for syncing your cloud files with a **Zero1Local NAS or another compatible NAS**. It can run as a standalone Docker container on a suitable NAS or a separate Docker host with authorized access to your storage.

Syncria supports **cloud → NAS**, **NAS → cloud** and **bidirectional synchronization**. Configure your cloud accounts, permitted storage locations, sync direction, relationships and schedules using Syncria's own interface. A separate Docker host can reach NAS storage through suitable network shares or mounted folders, according to Syncria's supported setup methods.

Syncria manages its own configuration and updates, and works independently with Zero1Local or other NAS devices. **Zero1Local's native NAS-to-NAS replication works without Syncria.**

**Get Syncria:** https://github.com/gigabytegrove/syncria

## Installation

### Before you start

1. Have an **independent, readable backup** of your files off the target NAS.
2. Confirm this is a compatible YXS/IronCow Zero1, with a known IP address on a trusted LAN.
3. Check current disk/RAID health, free space, power reliability, and your recovery options.
4. Confirm the intended [GitHub Release](https://github.com/gigabytegrove/zero1local/releases) supports your device and review its notes and checksums.
5. Use only an intact, matched release package. Do not mix installer files between versions.

### Choose an installation method

For a factory-stock NAS, download the standalone installer for your computer from the official v1.6.1 assets above. Run it on the same private network as the NAS; do not run it on the NAS itself. Both launchers verify the corresponding production ZIP before deployment.

**Windows (PowerShell):** From the folder containing the downloaded standalone installer:

```powershell
.\Install-Zero1Local.ps1
```

Enter the NAS private IPv4 address and the factory serial when prompted. The launcher downloads and verifies the ZIP automatically. The serial is encoded in the QR code on the device label; keep it private.

**Linux:** From the folder containing the downloaded standalone installer, with Bash, Python 3 and OpenSSH client tools available:

```bash
bash ./Install-Zero1Local.sh
```

Enter the NAS private IPv4 address and factory serial when prompted. The launcher downloads and verifies the ZIP automatically.

### Manual package verification

For offline package preparation or an existing rooted NAS, download the [production ZIP](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/Zero1Local-v1.6.1-production.zip). Verify its SHA-256 against the published checksum above, then extract it into an empty folder.

The production ZIP contains:

```text
Install-Zero1Local.ps1
README.txt
SHA256SUMS.txt
Zero1Local-v1.6.1.tar.gz
deploy-on-nas.sh
```

The standalone launchers published separately on GitHub are not the same files as the installer inside the ZIP.

From PowerShell inside the extracted folder, this read-only check validates the included manifest:

```powershell
$ErrorActionPreference = 'Stop'
foreach ($entry in Get-Content -LiteralPath '.\SHA256SUMS.txt') {
    if ([string]::IsNullOrWhiteSpace($entry)) { continue }
    if ($entry -notmatch '^([0-9a-fA-F]{64})\s+(.+)$') {
        throw "Invalid checksum manifest entry: $entry"
    }
    $expected = $Matches[1]
    $filename = $Matches[2].Trim()
    if (-not (Test-Path -LiteralPath $filename -PathType Leaf)) {
        throw "Missing release file: $filename"
    }
    $actual = (Get-FileHash -LiteralPath $filename -Algorithm SHA256).Hash
    if ($actual -ine $expected) { throw "Checksum mismatch: $filename" }
    Write-Host "Verified: $filename"
}
```

A missing file or checksum mismatch is a stop condition. Download only from the official repository, and do not mix release files.

### Manual Windows installation: already rooted

Run the full Windows installer from the extracted production ZIP when authorized root SSH access is already available. Existing Zero1Local installations should normally use the in-app updater instead:

```powershell
.\Install-Zero1Local.ps1 <NAS-IP>
```

Replace `<NAS-IP>` with the appliance IP. Existing authorized root SSH access must work for this path.

### Manual Windows installation: factory-stock IronCow Zero1

The full Windows installer inside the extracted ZIP also supports the factory bootstrap using the device serial:

```powershell
.\Install-Zero1Local.ps1 <NAS-IP> -Serial '<NAS-SERIAL>'
```

The serial is encoded in the QR code on the sticker under the device; use its exact value. On factory devices a direct root SSH probe may initially fail as expected; the installer can continue through its supported bootstrap sequence.

The installer verifies payload integrity, compatibility, storage readiness, recovery/rollback safety, then stages, activates and checks the services. Temporary bootstrap components are removed after the supported permanent access path is verified. **Do not power off the NAS during installation, activation or rollback.**

> [!WARNING]
> First-time installation modifies appliance management. Do not bypass preflight checks, manually repartition drives, flash firmware, or improvise factory bootstrap. If any safety check fails, investigate the cause instead of forcing deployment.

### Factory-fresh storage setup

On a factory-stock NAS with eligible unconfigured disks, keep the installer running and open the management address printed by the installer.

1. Select Single drive, RAID 0 or RAID 1 from the options supported by the detected disks.
2. Choose the eligible drives, enter the device serial, review the storage selection and explicitly authorize creation of Main Storage. Creating a new array erases the selected disks.
3. Follow initialization and activation progress. Do not disconnect power or close the installer while it is working.
4. When activation completes, set the web administrator credentials and finish the browser setup wizard.

Compatible, positively identified existing ext4 or XFS Main Storage can be adopted without creating a new array. NTFS/fuseblk is not a supported adoption path. Never format unknown drives or force a failed storage preflight.

If installation fails, retain the installer log and appliance installation evidence. Eligible interrupted fresh installations can be resumed from the independent Recovery Environment. For read-only storage diagnostics from an already authorized root session:

```bash
lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,UUID,MOUNTPOINT,MODEL
findmnt -n -o SOURCE,FSTYPE,OPTIONS --mountpoint /disk0
cat /proc/mdstat
```

### First login and setup

After activation, complete the browser wizard:

1. Set the protected web administrator password and appliance identity.
2. Create file-access users and groups if desired. Use **Save & Continue**, **Save & Add Another**, or skip account creation. File-access accounts are separate from the protected web administrator.
3. Create the first shared folder on Main Storage. Choose authenticated or anonymous SMB access, read-only or read/write permissions, and optional **Allow Linux file sharing (NFS)**. One usable share is required to finish setup. If verification fails, correct the reported issue and retry without duplicating the saved folder.
4. Review the saved configuration and select **Finish setup** to open the dashboard.

Management addresses on the **private LAN**:

| Address | Purpose |
| --- | --- |
| `http://<NAS-IP>/` | Main management UI |
| `http://<NAS-IP>:8088/` | Compatibility management listener |
| `http://<NAS-IP>:8089/` | Separate Recovery Environment |
| `http://<NAS-IP>:8090/` | Session-independent update progress monitor |

Confirm Main Storage, RAID, shares and permissions, network connectivity, and backup destinations. Run the built-in diagnostics. Open **Support & Recovery** and save the **Recovery Key off the NAS**. It is separate from the ordinary administrator password. HTTP should only be used on a trusted, controlled network; arrange supported HTTPS or protected VPN access for less-trusted paths.

## Updating from inside Zero1Local

For a running appliance, open **Software Updates** (the Updates navigation destination) for the preferred upgrade path. The appliance checks GitHub Releases, downloads the matching ZIP, verifies it, stages the upgrade, reports progress and handles supported rollback. Updates are managed directly within Zero1Local, independently of third-party container platforms.

The Software Updates screen distinguishes **Installed**, **Latest found**, **Last checked**, and whether an update is eligible. Select **Check now** to force a fresh check rather than relying on cached discovery.

| Channel | Eligible releases |
| --- | --- |
| **Stable** | Published non-prerelease versions |
| **Beta / Release Candidate** | Stable and Beta/RC releases; excludes Alpha |
| **Alpha** | All published release classes |
| **Draft** | Never included |

Advanced settings control the channel. Stable is recommended for ordinary use. v1.6.1 is a Stable release and is discoverable on all three channels. Checking for updates does not install an update automatically. The updater requires the exact matching published production ZIP.

A typical update consists of download, checksums, staged validation, storage/compatibility checks, rollback preparation, activation, service restart, health verification, and cleanup. The status-only independent Update Monitor on port **8090** follows the transaction while the main service restarts.

Rollback depends on an intact compatible previous release and recovery checkpoint. **Not every downgrade is permitted**, especially after non-reversible storage changes. Keep an independent data backup even when rollback is offered.

## Independent recovery

If the main UI fails, first try `http://<NAS-IP>:8089/` and authenticate with your separate Recovery Key. Depending on current state, the Recovery Environment can inspect health, restart management, restore verified configuration, reset ordinary admin access, and roll back to an eligible earlier installation.

An emergency key-only SSH path is also provided for protected private-LAN recovery; it is **not** a general-purpose Internet SSH endpoint.

From an already authorized root session, gather evidence without changing storage:

```bash
systemctl --no-pager --full status zero1-local.service zero1-recovery.service zero1-storage.service
journalctl -u zero1-local.service -n 200 --no-pager
curl -fsS http://127.0.0.1:8088/healthz
curl -fsS http://127.0.0.1:8089/healthz
findmnt -T /disk0
cat /proc/mdstat
lsblk -f
```

For update failures, these are useful evidence sources:

```bash
cat /var/lib/zero1-local/update-apply.json 2>/dev/null
ls -lah /var/lib/zero1-local/update-apply-*.log 2>/dev/null
ls -lah /var/cache/zero1-local/updates 2>/dev/null
```

Do not delete active update staging, rollback evidence or existing data roots just because an update or application failed.

## Network and security guidance

Zero1Local is designed for a **trusted local network or segmented VLAN**. No public cloud service is needed for ordinary NAS access. Internet access may be needed for optional external services or GitHub update discovery/downloads.

| Port | Default or optional service |
| --- | --- |
| TCP **80** | HTTP management |
| TCP **8088** | Compatibility management |
| TCP **8089** | Independent Recovery |
| TCP **8090** | Update Monitor |
| TCP **139/445** | SMB sharing, when enabled |
| TCP **2049/20048** | Userspace NFSv3 services, when enabled |
| TCP **22** | Normal SSH, when enabled |
| TCP **22222** | Restricted key-only emergency SSH |
| Other | Configured HTTPS, container ports or other optional services |

**A listener is not automatically Internet-accessible.** Loopback bindings (`127.0.0.1` and `::1`) accept only NAS-local traffic. Wildcard bindings may accept traffic from multiple NAS interfaces, but the actual firewall, VLAN and router policy determine accessibility. A common port label is a hint when Linux cannot identify the owning process. See the [network and LAN mobile guide](docs/LAN-MOBILE-AND-NETWORK.md).

**Do not forward NAS management, recovery, SMB, NFS, or SSH services to the open Internet.** Use a firewall and trusted private VPN where remote administration is necessary. The retained Debian 11 vendor OS is beyond its regular LTS support period, and the vendor kernel may lack current upstream security fixes. VLAN isolation, least privilege, working backups and carefully controlled access are particularly important.

Never include passwords, Recovery Keys, cloud service credentials, VPN private keys, SSH keys, full connection files or user data in a public support report.

## Troubleshooting

| Symptom | Check first |
| --- | --- |
| **Update missing** | Is the exact production ZIP actually published? Correct channel? Fresh Check now? Can GitHub be reached? |
| **Main UI unavailable** | Check service status and 8088 health. Try independent Recovery on 8089 |
| **Disk or share disappeared** | Verify physical Main Storage identity, mount and RAID state; **do not write to an unverified path** |
| **SMB access denied** | Check user permissions, actual mounted share path and Samba health |
| **NFS unavailable** | Check userspace NFSv3 service/tooling; do not assume NFSv4 |
| **Docker containers appear missing** | Confirm Docker's real existing data root before modifying anything |
| **Phone transfer waiting** | Unlock Android device and choose **File transfer / Android Auto** USB mode |
| **Replication fails** | Check trusted peer access, storage space, permissions and Task Center job output |
| **Installation rolled back** | Preserve the specific installer log/transaction state; do not repeatedly bypass safety preflight |

## Release qualification

v1.6.1 is the current Stable release and a required network reliability update. See the [published release notes](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.1) for the fix and package identity.

For the previous v1.6.0 Stable release, automated source regression, ARM64 build and package verification passed. The underlying v1.5.2.1 installation baseline passed two fresh QEMU installations, with the final run confirming RAID1, reboot persistence, independent recovery, Docker ownership, NFSv3/RPC, Collabora integration and authenticated SMB/NFSv3 client I/O.

These results do not establish physical-device upgrade or rollback qualification for the final v1.6.0 package. Use independent backups before installation or updates.

The original package bytes are unchanged from their initial publication. If bundled documentation identifies the original Alpha build, the [current GitHub release metadata](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.0) governs the actual Stable channel.

Historical releases and their qualification records are maintained in [RELEASE-HISTORY.md](RELEASE-HISTORY.md).

## Support and feedback

Use the repository's [Issues](https://github.com/gigabytegrove/zero1local/issues) page for bug reports, feature requests and documentation corrections. Include the **Zero1Local version, appliance model, storage and network setup, steps to reproduce the issue, and relevant logs with sensitive information removed**. For updater issues include the release channel and exact package filename. If an operation affected storage, do not proceed with destructive troubleshooting before preserving evidence and backups.

This repository contains Zero1Local releases, documentation and issue tracking. Source development is maintained separately.

## License, warranty and attribution

Zero1Local uses the **Zero1Local Free Attribution License v1.0** in the official distribution. Redistribution and modification are permitted under its terms, including retaining reasonable original-author attribution. Modified versions must not imply endorsement by the original author or Gigabyte Grove.

**Zero1Local originally created by Brad Trammell, a Gigabyte Grove project.**

The software is provided **“AS IS”** with no warranty. You assume responsibility for backups, compatibility, installation risk and decisions affecting your device. The full license is supplied with official release material.

---

**Zero1Local is developed and released by [Gigabyte Grove](https://github.com/gigabytegrove).**

## Support Gigabyte Grove

If this project is useful to you, you can support ongoing Gigabyte Grove development with an optional [PayPal donation](https://paypal.me/gigabytegrove). Donations are appreciated but never required to use this repository.
