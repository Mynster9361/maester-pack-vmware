4.1 (L1) Host must configure a persistent log location for all locally stored system logs

`Syslog.global.logDir` is where the host keeps its log files. When it points to the scratch location, the scratch location must be on persistent storage.

#### Rationale

Logs on a RAM disk are lost when the host reboots, which is often when they are needed most.

#### Impact

The datastore needs room for the logs.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.logDir' | Set-AdvancedSetting -Value '[datastore1] logs' -Confirm:$false
```

Use a datastore every host can write to. With `Syslog.global.logDirUnique` set to true, each host writes to its own folder.

>Note: This test reads `Syslog.global.logDir` and `ScratchConfig.CurrentScratchLocation` on every ESXi host in scope. It passes when logs go to a datastore, or to a scratch location under /vmfs/volumes.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-F35D7005-58EB-48AC-99D5-B9942EB2A8EF.html?hWord=N4IghgNiBcIM4E84QPYHMQF8g](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-F35D7005-58EB-48AC-99D5-B9942EB2A8EF.html?hWord=N4IghgNiBcIM4E84QPYHMQF8g)
* [http://kb.vmware.com/kb/1033696](http://kb.vmware.com/kb/1033696)
* [MITRE ATT&CK T1685.006: Clear Linux or Mac System Logs](https://attack.mitre.org/techniques/T1685/006/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 125](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
