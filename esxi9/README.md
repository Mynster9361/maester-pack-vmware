# CIS VMware ESXi 9.0 Benchmark v1.0.0 — Maester pack

A [Maester](https://maester.dev) pack that checks VMware ESXi 9.0 hosts and their virtual machines against the
134 recommendations of the **CIS VMware ESXi 9.0 Benchmark v1.0.0**.

- **103** recommendations are checked automatically through vCenter Server or the ESXi host (PowerCLI, `Get-EsxCli`).
- **31** need a manual review (firmware, BMC, guest `tools.conf`, network design). These tests are marked
  *Investigate*, explain how to check them by hand and list the data the pack could read.
- The pack only reads configuration. It never changes a host or VM.

## Requirements

- PowerShell 7.4 or later
- [Maester](https://maester.dev) 3.0 or later
- VMware PowerCLI: `Install-Module VCF.PowerCLI -Scope CurrentUser` (or `VMware.PowerCLI` 13.x)
- An account on vCenter Server (recommended) or the ESXi host with the built-in **Read-only** role. That runs
  118 of the 134 tests; the other 16 need more (see [Permissions](#permissions)).

## Install and run

```powershell
Install-MtPack mynster9361/maester-pack-vmware/esxi9

# Save the credential once; Windows encrypts it for your user
Get-Credential auditor@vsphere.local | Export-Clixml "$env:USERPROFILE\.vcenter.cred.xml"

# Connect: Server is the vCenter Server (or a standalone host)
Connect-Maester -Service CISESXI9.vSphere -ServiceSetting @{ Server = 'vcenter.contoso.local'; CredentialPath = "$env:USERPROFILE\.vcenter.cred.xml" }
# Or: User plus Password from -ServiceSetting or $env:MAESTER_CISESXI9_VSPHERE_PASSWORD.
# Or: no credential, and PowerCLI asks. A session already opened with Connect-VIServer is reused.

Invoke-Maester -Pack CISESXI9 -SkipBuiltIn

# With a read-only account, leave out the 16 tests that need more (see Permissions)
Invoke-Maester -Pack CISESXI9 -SkipBuiltIn -ExcludeTag Extended
```

- After `Install-MtPack` in a PowerShell session where Maester is already loaded, run `Import-Module Maester -Force`
  (or open a new session) before `Connect-Maester`, so that Maester knows the pack's service.
- A host or vCenter Server with a self-signed certificate (a lab) needs `SkipCertificateCheck = $true` in
  `-ServiceSetting`. Without a `CredentialPath` or `User`, PowerCLI asks for the credential.

Run one section or level:

```powershell
Invoke-Maester -Pack CISESXI9 -SkipBuiltIn -TestId 'MP.CISESXI9.7.*'   # virtual machines
Invoke-Maester -Pack CISESXI9 -SkipBuiltIn -Tag L1                   # Level 1 only
```

## Permissions

The pack only reads. The least privileges it needs:

| Privileges | Tests |
| --- | --- |
| Built-in **Read-only** role: `System.Anonymous`, `System.View`, `System.Read` | 118 |
| Read-only + **`Global.Settings`** | 14: 2.4, 3.19, 3.25, 6.5.1, 6.5.3, 6.5.4, 6.5.5, 6.5.6, 6.5.7, 6.5.8, 6.5.9, 6.5.10, 6.5.11, 6.5.12 |
| **Administrator** | 2: 3.22, 3.23 |

- The 16 tests that need more are tagged `Extended` and list the privilege in their `Permission` metadata and
  description. With a read-only account they ask for a manual review and name the privilege to grant; leave them out
  with `Invoke-Maester -ExcludeTag Extended`.
- `Global.Settings` is needed by `esxcli software acceptance get`, `esxcli system ssh server config list` and the
  lockdown exception list. It also allows changing settings, which is why it is not part of a read-only role.
- `esxcli system account list` (shell access of the `dcui` and `vpxuser` accounts) works only for an administrator.
- Measured on ESXi 8.0.3 with `tools/test/Measure-RequiredPrivilege.ps1`, on a standalone host. Through vCenter Server,
  assign the role on the vCenter root folder with *Propagate to children*.

Create the accounts with PowerCLI, connected as an administrator:

```powershell
# vCenter Server: an SSO user (create it in vSphere Client > Administration > Single Sign On > Users and Groups)
New-VIPermission -Entity (Get-Folder -NoRecursion) -Principal 'VSPHERE.LOCAL\maester-audit' -Role (Get-VIRole -Name ReadOnly) -Propagate $true

# Standalone ESXi host: a local user without shell access
$cred = Get-Credential maester-audit          # choose its password
New-VMHostAccount -Id $cred.UserName -Password $cred.GetNetworkCredential().Password -Description 'Maester CIS audit (read-only)'
New-VIPermission -Entity (Get-Folder -NoRecursion) -Principal $cred.UserName -Role (Get-VIRole -Name ReadOnly) -Propagate $true
$cred | Export-Clixml "$env:USERPROFILE\.maester-esxi-audit.xml"   # for CredentialPath

# For the Extended tests: a role with Global.Settings, assigned instead of Read-only
$role = New-VIRole -Name 'Maester CIS Auditor (extended)' -Privilege (Get-VIPrivilege -Id System.Anonymous, System.View, System.Read, Global.Settings)
Get-VIPermission -Entity (Get-Folder -NoRecursion) -Principal 'maester-audit' | Set-VIPermission -Role $role
```

## Settings

Set these in `maester-config.json` under `GlobalSettings`:

| Setting | Type | Default | Used by |
| --- | --- | --- | --- |
| `CISESXI9.HostFilter` | string[] | `*` | All host tests: names of the hosts to check, with wildcards |
| `CISESXI9.VmFilter` | string[] | `*` | All VM tests: names of the VMs to check, with wildcards |
| `CISESXI9.NtpServers` | string[] | empty | 2.6: approved NTP servers |
| `CISESXI9.SyslogHosts` | string[] | empty | 4.2: approved remote log collectors |
| `CISESXI9.DcuiAccess` | string[] | `root` | 3.18: users allowed in DCUI.Access |
| `CISESXI9.ExceptionUsers` | string[] | empty | 3.19: approved lockdown exception users |
| `CISESXI9.MinimumBuild` | int | `0` | 2.2: lowest ESXi build of your patch baseline |

```json
{
  "GlobalSettings": {
    "CISESXI9.HostFilter": ["esx*-prod*"],
    "CISESXI9.NtpServers": ["ntp1.contoso.local", "ntp2.contoso.local"]
  },
  "TestSettings": [
    { "Id": "MP.CISESXI9.3.15", "Parameters": { "MaximumDays": 90 } }
  ]
}
```

Tests with an organisation-specific threshold (timeouts, password age, log sizes, approved ciphers, ...) take it as a
test parameter; set it with `TestSettings`. `Get-MtTest -Id 'MP.CISESXI9.*'` lists every test and its parameters.

## Recommendations

Each test lists the MITRE ATT&CK (Enterprise v19) techniques the recommendation helps prevent or detect, in its
`Mitre` metadata and its description. The CIS benchmark has no ATT&CK mapping; this mapping is the pack's own.
*None* marks a recommendation that no attack technique matches, such as time synchronization or login banners.

CIS does not rate severity either. Each test's severity is the pack's own rating of the risk of a finding:

- **Critical**: directly opens the host to remote compromise or ransomware (unsupported or unpatched ESXi, unsigned
  code, exposed SLP/CIM, no lockdown mode)
- **High**: weakens authentication, access control, integrity or visibility
- **Medium**: hardening that limits impact or attack surface
- **Low**: little direct security impact (banners, naming, log sizing, rarely used devices)
- **Info**: a design review with no configuration to check

The CIS profile level stays available as the tag `L1` or `L2`: `Invoke-Maester -Pack CISESXI9 -Tag L1`.

| Test | Level | Severity | Recommendation | Check | ATT&CK |
| --- | --- | --- | --- | --- | --- |
| MP.CISESXI9.1.1 | L1 | High | Host hardware must have auditable, authentic, and up to date system & device firmware | Manual review | T1542.001, T1495 |
| MP.CISESXI9.1.2 | L1 | High | Host hardware must enable UEFI Secure Boot | Manual review | T1542.003, T1014 |
| MP.CISESXI9.1.3 | L1 | Medium | Host hardware must enable Intel TXT, if available | Automated | T1542.001, T1014 |
| MP.CISESXI9.1.4 | L1 | Medium | Host hardware must enable and configure a TPM 2.0 | Automated | T1542.001, T1553.006 |
| MP.CISESXI9.1.5 | L1 | High | Host integrated hardware management controller must be secure | Manual review | T1078.001, T1133, T1495 |
| MP.CISESXI9.1.6 | L1 | Low | Host integrated hardware management controller must enable time synchronization | Manual review | *None* |
| MP.CISESXI9.1.7 | L1 | Medium | Host integrated hardware management controller must enable remote logging of events | Manual review | T1070 |
| MP.CISESXI9.1.8 | L2 | High | Host integrated hardware management controller must secure authentication | Manual review | T1078.001, T1110 |
| MP.CISESXI9.1.9 | L2 | Low | Host hardware must enable AMD SEV-ES, if available | Manual review | T1003, T1005 |
| MP.CISESXI9.1.10 | L2 | Low | Host hardware must enable Intel SGX, if available | Manual review | T1003, T1005 |
| MP.CISESXI9.1.11 | L2 | Medium | Host hardware must secure unused external hardware ports | Manual review | T1200, T1091, T1052 |
| MP.CISESXI9.1.12 | L2 | Medium | Host integrated hardware management controller must deactivate internal networking | Automated | T1599, T1133 |
| MP.CISESXI9.2.1 | L1 | Critical | Host must run software that has not reached End of General Support status | Manual review | T1190, T1210, T1068 |
| MP.CISESXI9.2.2 | L1 | Critical | Host must have all software updates installed | Manual review | T1190, T1210, T1068 |
| MP.CISESXI9.2.3 | L1 | High | Host must enable Secure Boot enforcement | Automated | T1553.006, T1542, T1014 |
| MP.CISESXI9.2.4 | L1 | Critical | Host image profile acceptance level must be PartnerSupported or higher | Automated (Extended) | T1553.006, T1554, T1014 |
| MP.CISESXI9.2.5 | L1 | Critical | Host must only run binaries delivered via signed VIB | Automated | T1554, T1059.004, T1014 |
| MP.CISESXI9.2.6 | L1 | Medium | Host must have reliable time synchronization sources | Automated | *None* |
| MP.CISESXI9.2.7 | L1 | Medium | Host must have time synchronization services enabled and running | Automated | *None* |
| MP.CISESXI9.2.8 | L1 | High | Host must require TPM-based configuration encryption | Automated | T1552, T1005 |
| MP.CISESXI9.2.9 | L1 | Low | Host must not suppress warnings about unmitigated hyperthreading vulnerabilities | Automated | *None* |
| MP.CISESXI9.2.10 | L1 | Medium | Host must restrict inter-VM transparent page sharing | Automated | *None* |
| MP.CISESXI9.2.11 | L1 | Medium | Host must use sufficient entropy for cryptographic operations | Automated | T1600 |
| MP.CISESXI9.2.12 | L2 | Low | Host must enable volatile key destruction | Automated | T1005, T1552 |
| MP.CISESXI9.3.1 | L1 | High | Host should deactivate SSH | Automated | T1021.004, T1059.012 |
| MP.CISESXI9.3.2 | L1 | High | Host must deactivate the ESXi shell | Automated | T1059.012, T1059.004 |
| MP.CISESXI9.3.3 | L1 | High | Host must deactivate the ESXi Managed Object Browser (MOB) | Automated | T1190, T1082 |
| MP.CISESXI9.3.4 | L1 | Critical | Host must deactivate SLP | Automated | T1210, T1190 |
| MP.CISESXI9.3.5 | L1 | Critical | Host must deactivate CIM | Automated | T1210, T1046 |
| MP.CISESXI9.3.6 | L1 | High | Host should deactivate SNMP | Automated | T1602.001, T1046 |
| MP.CISESXI9.3.7 | L1 | Medium | Host must automatically terminate idle DCUI sessions | Automated | T1078 |
| MP.CISESXI9.3.8 | L1 | Medium | Host must automatically terminate idle shells | Automated | T1563, T1059.012 |
| MP.CISESXI9.3.9 | L1 | Medium | Host must automatically deactivate shell services | Automated | T1021.004, T1059.012 |
| MP.CISESXI9.3.10 | L1 | Low | Host must not suppress warnings that the shell is enabled | Automated | T1059.012, T1685 |
| MP.CISESXI9.3.11 | L1 | High | Host must enforce password complexity | Automated | T1110.001, T1110.002, T1110.003 |
| MP.CISESXI9.3.12 | L1 | High | Host must lock an account after a specified number of failed login attempts | Automated | T1110.001, T1110.003 |
| MP.CISESXI9.3.13 | L1 | Medium | Host must unlock accounts after a specified timeout period | Automated | T1110.001 |
| MP.CISESXI9.3.14 | L1 | Medium | Host must configure the password history setting to restrict the reuse of passwords | Automated | T1110.004, T1078 |
| MP.CISESXI9.3.15 | L1 | Low | Host must be configured with an appropriate maximum password age | Automated | T1110.004, T1078 |
| MP.CISESXI9.3.16 | L1 | Medium | Host must configure a session timeout for the API | Automated | T1550, T1078 |
| MP.CISESXI9.3.17 | L1 | Medium | Host must automatically terminate idle host client sessions | Automated | T1550, T1078 |
| MP.CISESXI9.3.18 | L1 | High | Host must have an accurate DCUI.Access list | Automated | T1078.003, T1098 |
| MP.CISESXI9.3.19 | L1 | High | Host must have an accurate Exception Users list | Automated (Extended) | T1078.003, T1098 |
| MP.CISESXI9.3.20 | L1 | Critical | Host must enable lockdown mode | Automated | T1078.003, T1021, T1059.012 |
| MP.CISESXI9.3.21 | L2 | Medium | Host should enable strict lockdown mode | Automated | T1078.003, T1021, T1059.012 |
| MP.CISESXI9.3.22 | L1 | High | Host must deny shell access for the dcui account | Automated (Extended) | T1078.003, T1059.012 |
| MP.CISESXI9.3.23 | L2 | High | Host must deny shell access for the vpxuser account | Automated (Extended) | T1078.003, T1059.012 |
| MP.CISESXI9.3.24 | L1 | Low | Host must display a login banner for the DCUI and Host Client | Automated | *None* |
| MP.CISESXI9.3.25 | L1 | Low | Host must display a login banner for SSH connections | Automated (Extended) | *None* |
| MP.CISESXI9.3.26 | L1 | High | Host must enable the highest version of TLS supported | Automated | T1689, T1557, T1040 |
| MP.CISESXI9.4.1 | L1 | Medium | Host must configure a persistent log location for all locally stored system logs | Automated | T1685.006, T1070 |
| MP.CISESXI9.4.2 | L1 | High | Host must transmit system logs to a remote log collector | Automated | T1685.006, T1070 |
| MP.CISESXI9.4.3 | L1 | Low | Host must log sufficient information for events | Manual review | T1070 |
| MP.CISESXI9.4.4 | L1 | Medium | Host must set the logging informational level to info | Automated | T1685, T1070 |
| MP.CISESXI9.4.5 | L1 | Medium | Host must deactivate log filtering | Automated | T1685, T1070 |
| MP.CISESXI9.4.6 | L1 | Medium | Host must enable audit record logging | Automated | T1685.004, T1070 |
| MP.CISESXI9.4.7 | L1 | Medium | Host must configure a persistent log location for all locally stored audit records | Automated | T1685.006, T1070 |
| MP.CISESXI9.4.8 | L1 | Low | Host must store one week of audit records | Automated | T1070 |
| MP.CISESXI9.4.9 | L1 | High | Host must transmit audit records to a remote log collector | Automated | T1685.006, T1070 |
| MP.CISESXI9.4.10 | L1 | Medium | Host must verify certificates for TLS remote logging endpoints | Automated | T1557, T1070 |
| MP.CISESXI9.4.11 | L1 | Medium | Host must use strict x509 verification for TLS-enabled remote logging endpoints | Automated | T1557, T1070 |
| MP.CISESXI9.5.1 | L1 | High | Host firewall must only allow traffic from authorized networks | Automated | T1133, T1210, T1021 |
| MP.CISESXI9.5.2 | L1 | High | Host must block network traffic by default | Automated | T1686, T1046, T1210 |
| MP.CISESXI9.5.3 | L1 | Medium | Host must restrict use of the dvFilter network API | Automated | T1040, T1557 |
| MP.CISESXI9.5.4 | L1 | Medium | Host must filter Bridge Protocol Data Unit (BPDU) packets | Automated | T1498, T1557 |
| MP.CISESXI9.5.5 | L2 | Medium | Host should deactivate virtual hardware management network interfaces | Manual review | T1599, T1133 |
| MP.CISESXI9.5.6 | L1 | Medium | Host should reject forged transmits on standard virtual switches and port groups | Automated | T1557.002, T1040 |
| MP.CISESXI9.5.7 | L1 | Medium | Host should reject MAC address changes on standard virtual switches and port groups | Automated | T1557.002 |
| MP.CISESXI9.5.8 | L1 | Medium | Host should reject promiscuous mode requests on standard virtual switches and port groups | Automated | T1040 |
| MP.CISESXI9.5.9 | L1 | Medium | Host must restrict access to a default or native VLAN on standard virtual switches | Automated | T1599, T1040 |
| MP.CISESXI9.5.10 | L1 | Medium | Host must restrict the use of Virtual Guest Tagging (VGT) on standard virtual switches | Automated | T1599 |
| MP.CISESXI9.5.11 | L1 | High | Host must isolate management communications | Manual review | T1599, T1040, T1210 |
| MP.CISESXI9.6.1.1 | L1 | Critical | Host CIM services, if enabled, must limit access | Manual review | T1078, T1210 |
| MP.CISESXI9.6.2.1 | L1 | Info | Host must isolate storage communications | Manual review | T1040, T1557 |
| MP.CISESXI9.6.2.2 | L1 | Low | Host must ensure all datastores have unique names | Automated | *None* |
| MP.CISESXI9.6.3.1 | L1 | Medium | Host iSCSI client, if enabled, must employ bidirectional/mutual CHAP authentication | Automated | T1557, T1040 |
| MP.CISESXI9.6.3.2 | L1 | Medium | Host iSCSI client, if enabled, must employ unique CHAP authentication secrets | Manual review | T1078, T1110 |
| MP.CISESXI9.6.4.1 | L1 | High | Host SNMP services, if enabled, must limit access | Manual review | T1602.001 |
| MP.CISESXI9.6.5.1 | L1 | Medium | Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated ciphers | Automated (Extended) | T1689, T1600, T1040 |
| MP.CISESXI9.6.5.2 | L1 | Medium | Host SSH daemon, if enabled, must use FIPS 140-2/140-3 validated cryptographic modules | Automated | T1600, T1689 |
| MP.CISESXI9.6.5.3 | L1 | Medium | Host SSH daemon, if enabled, must not allow use of gateway ports | Automated (Extended) | T1572, T1090 |
| MP.CISESXI9.6.5.4 | L1 | High | Host SSH daemon, if enabled, must not allow host-based authentication | Automated (Extended) | T1078, T1021.004 |
| MP.CISESXI9.6.5.5 | L1 | Medium | Host SSH daemon, if enabled, must set a timeout count on idle sessions | Automated (Extended) | T1563.001 |
| MP.CISESXI9.6.5.6 | L1 | Medium | Host SSH daemon, if enabled, must set a timeout interval on idle sessions | Automated (Extended) | T1563.001 |
| MP.CISESXI9.6.5.7 | L1 | Low | Host SSH daemon, if enabled, must display the system login banner before granting access | Automated (Extended) | *None* |
| MP.CISESXI9.6.5.8 | L1 | High | Host SSH daemon, if enabled, must ignore .rhosts files | Automated (Extended) | T1078, T1021.004 |
| MP.CISESXI9.6.5.9 | L1 | Medium | Host SSH daemon, if enabled, must disable stream local forwarding | Automated (Extended) | T1572 |
| MP.CISESXI9.6.5.10 | L1 | Medium | Host SSH daemon, if enabled, must disable TCP forwarding | Automated (Extended) | T1572, T1090 |
| MP.CISESXI9.6.5.11 | L1 | Medium | Host SSH daemon, if enabled, must not permit tunnels | Automated (Extended) | T1572 |
| MP.CISESXI9.6.5.12 | L1 | Medium | Host SSH daemon, if enabled, must not permit user environment settings | Automated (Extended) | T1546.004 |
| MP.CISESXI9.7.1 | L2 | Medium | Virtual machines must enable Secure Boot | Automated | T1542.003, T1014 |
| MP.CISESXI9.7.2 | L1 | Medium | Virtual machines must require encryption for vMotion | Automated | T1040, T1557 |
| MP.CISESXI9.7.3 | L1 | Medium | Virtual machines must require encryption for Fault Tolerance | Automated | T1040, T1557 |
| MP.CISESXI9.7.4 | L2 | Low | Virtual machines should deactivate 3D graphics features when not required | Automated | T1611 |
| MP.CISESXI9.7.5 | L1 | Medium | Virtual machines must be configured to lock when the last console connection is closed | Automated | T1563 |
| MP.CISESXI9.7.6 | L1 | Medium | Virtual machines must limit console sharing. | Automated | T1113, T1563 |
| MP.CISESXI9.7.7 | L1 | Medium | Virtual machines must limit PCI/PCIe device passthrough functionality | Automated | T1611, T1200 |
| MP.CISESXI9.7.8 | L1 | Medium | Ensure unauthorized modification and disconnection of devices is disabled | Automated | T1200, T1091, T1052 |
| MP.CISESXI9.7.9 | L1 | Medium | Virtual machines must prevent unauthorized connection of devices | Automated | T1200, T1091, T1052 |
| MP.CISESXI9.7.10 | L1 | Low | Virtual machines must remove unnecessary audio devices | Automated | T1123, T1611 |
| MP.CISESXI9.7.11 | L1 | Low | Virtual machines must remove unnecessary AHCI devices | Automated | T1611 |
| MP.CISESXI9.7.12 | L1 | Low | Virtual machines must remove unnecessary USB/XHCI devices | Automated | T1200, T1091, T1052 |
| MP.CISESXI9.7.13 | L1 | Low | Virtual machines must remove unnecessary serial port devices | Automated | T1611 |
| MP.CISESXI9.7.14 | L1 | Low | Virtual machines must remove unnecessary parallel port devices | Automated | T1611 |
| MP.CISESXI9.7.15 | L2 | Low | Virtual machines must remove unnecessary CD/DVD devices | Automated | T1091, T1052 |
| MP.CISESXI9.7.16 | L1 | Low | Virtual machines must remove unnecessary floppy devices | Automated | T1091, T1052 |
| MP.CISESXI9.7.17 | L1 | Medium | Virtual machines must deactivate console drag and drop operations | Automated | T1105, T1048 |
| MP.CISESXI9.7.18 | L1 | Medium | Virtual machines must deactivate console copy operations | Automated | T1115 |
| MP.CISESXI9.7.19 | L1 | Medium | Virtual machines must deactivate console paste operations | Automated | T1115, T1105 |
| MP.CISESXI9.7.20 | L1 | Medium | Virtual machines must limit access through the "dvfilter" network API | Manual review | T1040 |
| MP.CISESXI9.7.21 | L1 | Low | Virtual machines must deactivate virtual disk shrinking operations | Automated | T1499 |
| MP.CISESXI9.7.22 | L1 | Low | Virtual machines must deactivate virtual disk wiping operations | Automated | T1499 |
| MP.CISESXI9.7.23 | L1 | Low | Virtual machines must restrict sharing of memory pages with other VMs | Automated | *None* |
| MP.CISESXI9.7.24 | L1 | Medium | Virtual machines must not be able to obtain host information from the hypervisor | Automated | T1082, T1497 |
| MP.CISESXI9.7.25 | L1 | Medium | Virtual machines must enable diagnostic logging | Automated | T1070 |
| MP.CISESXI9.7.26 | L1 | Low | Virtual machines must limit the number of retained diagnostic logs | Automated | T1499, T1070 |
| MP.CISESXI9.7.27 | L1 | Low | Virtual machines must limit the size of diagnostic logs | Automated | T1499, T1070 |
| MP.CISESXI9.7.28 | L1 | Low | Virtual machines must limit informational messages from the virtual machine to the VMX file | Automated | T1499 |
| MP.CISESXI9.7.29 | L2 | Low | Virtual machines should have virtual machine hardware version 19 or newer | Automated | T1611 |
| MP.CISESXI9.8.1 | L1 | High | VMware Tools must be a version that has not reached End of General Support status | Automated | T1210, T1068, T1611 |
| MP.CISESXI9.8.2 | L1 | High | VMware Tools must have all software updates installed | Automated | T1210, T1068, T1611 |
| MP.CISESXI9.8.3 | L1 | Low | VMware Tools should configure automatic upgrades as appropriate for the environment | Automated | T1210, T1068 |
| MP.CISESXI9.8.4 | L2 | Medium | VMware Tools on deployed virtual machines must prevent being recustomized | Manual review | T1675 |
| MP.CISESXI9.8.5 | L1 | Low | VMware Tools must limit the automatic addition of features | Manual review | T1675 |
| MP.CISESXI9.8.6 | L1 | Low | VMware Tools must limit the automatic removal of features | Manual review | T1685 |
| MP.CISESXI9.8.7 | L1 | Medium | VMware Tools must deactivate GlobalConf unless required | Manual review | T1675 |
| MP.CISESXI9.8.8 | L2 | Low | VMware Tools must deactivate ContainerInfo unless required | Manual review | T1613, T1082 |
| MP.CISESXI9.8.9 | L2 | Low | VMware Tools must deactivate Appinfo information gathering unless required | Manual review | T1518, T1082 |
| MP.CISESXI9.8.10 | L1 | Medium | VMware Tools must deactivate Guest Store Upgrade operations unless required | Manual review | T1675, T1105 |
| MP.CISESXI9.8.11 | L2 | Low | VMware Tools must deactivate Service Discovery unless required | Manual review | T1007, T1046 |
| MP.CISESXI9.8.12 | L1 | Medium | VMware Tools must limit the use of MSI transforms when reconfiguring VMware Tools | Manual review | T1675 |
| MP.CISESXI9.8.13 | L1 | Low | VMware Tools must enable VMware Tools logging | Manual review | T1685, T1070 |
| MP.CISESXI9.8.14 | L1 | Low | VMware Tools must send VMware Tools logs to the system log service | Manual review | T1685, T1070 |
| MP.CISESXI9.8.15 | L2 | High | VMware Tools must deactivate Guest Operations unless required | Manual review | T1675, T1059 |

## About the benchmark

The tests follow the CIS VMware ESXi 9.0 Benchmark v1.0.0 by the Center for Internet Security (CIS). The pack does not reproduce
the benchmark's text: each test names its recommendation (number, title, level and page) and explains it in this
project's own words. Download the benchmark itself from [cisecurity.org](https://www.cisecurity.org/benchmark/vmware) for the full description,
rationale and audit procedure. CIS Benchmarks is a trademark of the Center for Internet Security, Inc.

This pack is a community project. It is not affiliated with or endorsed by CIS, Broadcom or VMware.
