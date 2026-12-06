7.26 (L1) Virtual machines must limit the number of retained diagnostic logs

`log.keepOld` is how many old vmware.log files a VM keeps.

#### Rationale

A limit keeps logs from filling the datastore, while enough files are kept to look back.

#### Impact

Older log files are deleted.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'log.keepOld' -Value '10' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `log.keepOld` to `10`. The change takes effect when the VM is powered off and on again.

>Note: This test reads `log.keepOld` of every virtual machine in scope and passes when it is set to 10 or less. A VM that does not set it fails.

#### Related links

* [MITRE ATT&CK T1499: Endpoint Denial of Service](https://attack.mitre.org/techniques/T1499/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 267](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
