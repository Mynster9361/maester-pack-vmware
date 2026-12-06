2.3 (L1) Host must enable Secure Boot enforcement

With Secure Boot enforcement, ESXi refuses to start unless the server booted it with UEFI Secure Boot. The setting is part of the host's secure configuration (`esxcli system settings encryption`).

#### Rationale

Without enforcement, someone with the boot disk can move it to a server without Secure Boot and boot a changed copy of ESXi. Enforcement makes the host's configuration unusable in that case.

#### Impact

A host with enforcement does not boot when Secure Boot is turned off in the firmware. Turn on UEFI Secure Boot (recommendation 1.2) and a TPM (1.4) first.

#### Remediation action

Once the server boots with UEFI Secure Boot and a TPM:

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.settings.encryption.set.Invoke(@{ requiresecureboot = $true })
```

Or on the host: `esxcli system settings encryption set --require-secure-boot=T`. Back up the recovery key afterwards (`esxcli system settings encryption recovery list`).

>Note: This test reads `esxcli system settings encryption get` on every ESXi host in scope and passes when Require Secure Boot is true.

#### Related links

* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [https://knowledge.broadcom.com/external/article/434297](https://knowledge.broadcom.com/external/article/434297)
* [MITRE ATT&CK T1553.006: Code Signing Policy Modification](https://attack.mitre.org/techniques/T1553/006/)
* [MITRE ATT&CK T1542: Pre-OS Boot](https://attack.mitre.org/techniques/T1542/)
* [MITRE ATT&CK T1014: Rootkit](https://attack.mitre.org/techniques/T1014/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 47](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
