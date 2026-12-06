4.5 (L1) Host must deactivate log filtering

Log filtering (`Syslog.global.logFiltersEnable`) drops log messages that match filters set on the host.

#### Rationale

Filters can hide the messages an investigation needs, and an attacker could add filters to hide their tracks.

#### Impact

Messages that were filtered out are logged again.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.logFiltersEnable' | Set-AdvancedSetting -Value $false -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Syslog.global.logFiltersEnable` and set it to `false`.

>Note: This test reads the advanced setting `Syslog.global.logFiltersEnable` on every ESXi host in scope and passes when it is false.

#### Related links

* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 135](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
