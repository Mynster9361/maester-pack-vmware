# CIS VMware ESXi benchmark packs for Maester

[Maester](https://maester.dev) packs that check VMware ESXi hosts and their virtual machines against the CIS
VMware ESXi benchmarks, through vCenter Server or a standalone host with PowerCLI. The packs only read
configuration.

| Pack | Benchmark | Code | Install |
| --- | --- | --- | --- |
| [esxi8](esxi8/README.md) | CIS VMware ESXi 8.0 Benchmark v1.4.0 | `CISESXI8` | `Install-MtPack Mynster9361/maester-pack-vmware/esxi8` |
| [esxi9](esxi9/README.md) | CIS VMware ESXi 9.0 Benchmark v1.0.0 | `CISESXI9` | `Install-MtPack Mynster9361/maester-pack-vmware/esxi9` |

Each pack has one test per recommendation: 134 tests per pack.

- **103 are checked automatically** through advanced settings, services, `esxcli` (via `Get-EsxCli -V2`), firewall,
  vSwitch, iSCSI and VM configuration. A test reports a table with one row per host, VM, switch or adapter.
- **31 ask for a manual review.** These are firmware/BMC settings, the guest-side VMware Tools `tools.conf`, and
  network design. Their result is *Investigate*; the guide explains how to check them by hand, and the result lists
  what the pack could read.
- **Least privilege:** the built-in vSphere **Read-only** role runs 118 tests. 16 tests need more (`Global.Settings`,
  or Administrator for two); they are tagged `Extended` and name the privilege in their result, and
  `-ExcludeTag Extended` leaves them out. Each pack's README lists them and the PowerCLI commands to create the accounts.
- **Every test is mapped to MITRE ATT&CK** (Enterprise v19, the release Maester validates against), including the
  ESXi techniques T1059.012 Hypervisor CLI and T1675 ESXi Administration Command, and has a severity of its own.
  CIS rates neither, so both are this project's own.

## Quick start

```powershell
Install-Module VCF.PowerCLI -Scope CurrentUser          # or VMware.PowerCLI 13.x
Install-MtPack Mynster9361/maester-pack-vmware/esxi8

Get-Credential auditor@vsphere.local | Export-Clixml "$env:USERPROFILE\.vcenter.cred.xml"   # once; encrypted for your Windows user
Connect-Maester -Service CISESXI8.vSphere -ServiceSetting @{ Server = 'vcenter.contoso.local'; CredentialPath = "$env:USERPROFILE\.vcenter.cred.xml" }
Invoke-Maester -Pack CISESXI8 -SkipBuiltIn
```

See each pack's README for its settings, permissions, test parameters and the full list of recommendations.

## Versions and releases

Each pack is released on its own, tagged `<folder>-v<version>` (for example `esxi8-v1.0.0`), with its section of
[CHANGELOG.md](CHANGELOG.md) as the release notes. Releases are immutable, so Maester's install cooldown counts from
the moment a release is published. `Install-MtPack` installs the newest release that is older than the cooldown;
pass `-Version esxi8-v1.0.0` for a specific one.

To release a new version:

1. Raise `PACK_VERSION` in [tools/build_packs.py](tools/build_packs.py) and run `python tools/build_packs.py`.
2. Add a `## <folder> <version>` section to [CHANGELOG.md](CHANGELOG.md) for each pack that changed.
3. Merge the pull request. After the checks pass on `main`, the release job of
   [check-packs.yml](.github/workflows/check-packs.yml) publishes each pack whose version has no release yet. It runs
   while the repository variable `PACK_RELEASES` is `true`.

## Repository layout

```
esxi8/, esxi9/             the packs (generated: do not edit by hand)
tools/
  build_packs.py           writes both packs from the files below (python tools/build_packs.py)
  checks.py                how each recommendation is tested, its severity, ATT&CK techniques and permissions
  docs.py                  the text of each test's guide, in this project's own words
  templates/               the helpers and the connector, with __P__ / __CODE__ placeholders
  data/*.index.json        each recommendation's number, title, level, profile, page and reference links
  extract_cis.py           a CIS PDF -> data/*.index.json (needs pdftotext from poppler)
  assets/, make_banner.py  the pack banner and the script that renders it
  test/                    the mock run, the live probe and the privilege measurement
```

## Development

```powershell
# After changing tools/: regenerate both packs (the CI check fails when they differ from the committed ones)
python tools/build_packs.py

# Validate them the way Install-MtPack does
Test-MtPack ./esxi8
Test-MtPack ./esxi9

# Run every test against mocked PowerCLI (one compliant and one non-compliant host and VM); no test may end in Error
pwsh -NoProfile -File tools/test/Invoke-MockRun.ps1 -Pack esxi8 -ShowAll

# Run the pack from its folder against a real vCenter Server or host
Connect-VIServer esx01.lab.local
Invoke-MtTest -Path ./esxi8
```

For a new benchmark release, run `python tools/extract_cis.py <pdf> tools/data/cis-esxi8.index.json`, review the
changes, update `tools/checks.py` and `tools/docs.py`, and rebuild.

## About the CIS benchmarks

The packs follow the CIS VMware ESXi benchmarks by the Center for Internet Security (CIS), but do not reproduce
their text: each test names its recommendation (number, title, level and page) and explains it in this project's
own words. The benchmark PDFs are not part of this repository; download them from
[cisecurity.org](https://www.cisecurity.org/benchmark/vmware). CIS Benchmarks is a trademark of the Center for
Internet Security, Inc. This project is not affiliated with or endorsed by CIS, Broadcom or VMware.

## License

The code is licensed under the [MIT license](LICENSE).
