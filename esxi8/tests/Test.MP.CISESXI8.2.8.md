2.8 (L1) Host must require TPM-based configuration encryption

ESXi encrypts its configuration. In TPM mode, the key is sealed in the host's TPM, so the configuration can only be decrypted on that host.

#### Rationale

Without TPM mode, the key is stored next to the configuration on the boot device, and anyone with a copy of the boot disk can read the configuration and its secrets.

#### Impact

A host in TPM mode needs its recovery key if the TPM or motherboard is replaced. Back it up when you turn TPM mode on.

#### Remediation action

With a TPM 2.0 enabled (recommendation 1.4):

```powershell
$esxcli = Get-EsxCli -VMHost (Get-VMHost <host>) -V2
$esxcli.system.settings.encryption.set.Invoke(@{ mode = 'TPM' })
```

Or on the host: `esxcli system settings encryption set --mode=TPM`. Then save the recovery key from `esxcli system settings encryption recovery list` somewhere safe.

>Note: This test reads `esxcli system settings encryption get` on every ESXi host in scope and passes when the mode is TPM.

#### Related links

* [https://knowledge.broadcom.com/external/article?articleNumber=393506](https://knowledge.broadcom.com/external/article?articleNumber=393506)
* [https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html](https://developer.broadcom.com/xapis/esxcli-command-reference/latest/namespace/esxcli_system.html)
* [https://developer.broadcom.com/tools/esxcli/latest/](https://developer.broadcom.com/tools/esxcli/latest/)
* [MITRE ATT&CK T1552: Unsecured Credentials](https://attack.mitre.org/techniques/T1552/)
* [MITRE ATT&CK T1005: Data from Local System](https://attack.mitre.org/techniques/T1005/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 61](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
