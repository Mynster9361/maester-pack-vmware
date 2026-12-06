4.9 (L1) Host must transmit audit records to a remote log collector

`Syslog.global.auditRecord.remoteEnable` sends the audit records to the remote log collectors in `Syslog.global.logHost` as well.

#### Rationale

Audit records that exist only on the host can be deleted by an attacker who takes it over.

#### Impact

More traffic to the log collector.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.auditRecord.remoteEnable' | Set-AdvancedSetting -Value $true -Confirm:$false
```

And set a collector in `Syslog.global.logHost` (recommendation 4.2).

>Note: This test reads `Syslog.global.auditRecord.remoteEnable` and `Syslog.global.logHost` on every ESXi host in scope and passes when audit records are forwarded to a remote collector.

#### Related links

* [MITRE ATT&CK T1685.006: Clear Linux or Mac System Logs](https://attack.mitre.org/techniques/T1685/006/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 143](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
