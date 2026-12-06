4.8 (L1) Host must store one week of audit records

`Syslog.global.auditRecord.storageCapacity` is how much space, in MiB, the host keeps for audit records. When it is full, the oldest records are overwritten.

#### Rationale

The space should hold at least a week of audit records, so that recent events are still on the host when someone looks.

#### Impact

The space is taken from the audit record location.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.auditRecord.storageCapacity' | Set-AdvancedSetting -Value 100 -Confirm:$false
```

Size it for at least seven days of records on your busiest host.

>Note: This test reads `Syslog.global.auditRecord.storageCapacity` on every ESXi host in scope and passes when it is at least `MinimumMiB` (default 100 MiB, the value of the VMware Security Configuration Guide). Seven days of records can need more on a busy host; set `MinimumMiB` in `TestSettings`.

#### Related links

* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 141](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
