# Zero1Local release history

## Current release

**[Zero1Local v1.6.1 Stable — REQUIRED UPDATE](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.1)**
— December 26, 2026.

[Download Zero1Local v1.6.1](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.1/Zero1Local-v1.6.1-production.zip)

SHA-256: `1f7df42c756aeabcb2e6ab3fde432785f54eea5478b84455cbecb392d5a3cbb8`

Corrects excessive upstream DNS queries caused by unresolved appliance hostnames. Reconciles local hostname mappings without DNS polling, preserves administrator entries, and backs off failed reconciliation attempts. Affected installations should update as soon as possible after verifying independent backups. No DNS server, firewall or storage changes are required.

## Previous releases

**[Zero1Local v1.6.0 Stable](https://github.com/gigabytegrove/zero1local/releases/tag/v1.6.0)**
— December 12, 2026.

[Download Zero1Local v1.6.0](https://github.com/gigabytegrove/zero1local/releases/download/v1.6.0/Zero1Local-v1.6.0-production.zip)

SHA-256: `a4d8421b126c2b6054da68a0ba8035ac564dbc10208e44f3cc391bc945891c81`

Installation, storage protection, Docker reliability, first-run setup and recovery improvements.

Automated source, ARM64 build and package checks passed. Physical upgrade and rollback qualification remain outstanding.

**[Zero1Local v1.4.18 Stable](https://github.com/gigabytegrove/zero1local/releases/tag/v1.4.18)**
— December 4, 2026.

[Download Zero1Local v1.4.18](https://github.com/gigabytegrove/zero1local/releases/download/v1.4.18/Zero1Local-v1.4.18-production.zip)

SHA-256: `fc040da65b7594e5d75716004e9902026701932a8b3a6aa82cf2abc59f0db69d`

This release includes improvements to installation,
recovery, firewall verification and storage diagnostics.

Automated build and package tests passed. Physical
factory-fresh installation and rollback testing remains
outstanding.

Versions prior to v1.4.18 have been withdrawn from public
distribution due to known defects. Their original packages
and release records are retained for development history.

Existing installations should upgrade to v1.6.1 after
verifying their backups.

## Alpha testing

**[v1.5.2 Alpha](https://github.com/gigabytegrove/zero1local/releases/tag/v1.5.2)**

SHA-256: 29c8e54e98bdf072cbba9dedbaa5c2a5f44accc4eaf0066830de753067ddab5f

Custom catalog deployment and Calden database configuration. Automated source, ARM64 build and archive qualification passed; physical NAS and application testing remain outstanding. NPMi is not yet directly installable.

**[v1.5.1 Alpha](https://github.com/gigabytegrove/zero1local/releases/tag/v1.5.1)**

SHA-256: deb6080c1127eaafa881779eb7ebd5519c93935808899b6350ca24f3885d2be9

Storage identity checks, verified checkpoint restoration, interrupted-installation safeguards and VLAN reliability. Automated build and archive qualification passed; physical NAS testing remains outstanding.

Previous Alpha: [v1.5.0](https://github.com/gigabytegrove/zero1local/releases/tag/v1.5.0).

## Release channels

- Stable: recommended for regular installations.
- Beta: prerelease testing.
- Alpha: early development and testing.

Download current packages from the
[GitHub Releases page](https://github.com/gigabytegrove/zero1local/releases).
