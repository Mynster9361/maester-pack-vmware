4.7 (L1) Host must configure a persistent log location for all locally stored audit records

`Syslog.global.auditRecord.storageDirectory` is where the host keeps its audit records.

#### Rationale

Audit records on a RAM disk are lost when the host reboots.

#### Impact

The datastore needs room for the audit records.

#### Remediation action

```powershell
Get-VMHost | ForEach-Object {
    Get-AdvancedSetting -Entity $_ -Name 'Syslog.global.auditRecord.storageDirectory' |
        Set-AdvancedSetting -Value "/vmfs/volumes/datastore1/audit/$($_.Name)" -Confirm:$false
}
```

Use a datastore each host can write to, with a folder per host.

>Note: This test reads `Syslog.global.auditRecord.storageDirectory` and `ScratchConfig.CurrentScratchLocation` on every ESXi host in scope and passes when audit records are stored under /vmfs/volumes.

#### Related links

* [MITRE ATT&CK T1685.006: Clear Linux or Mac System Logs](https://attack.mitre.org/techniques/T1685/006/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 139](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
