4.4 (L1) Host must set the logging informational level to info

`Syslog.global.logLevel` sets how much the syslog service itself logs: error, warning, info or debug.

#### Rationale

With the info level, the logs hold enough detail to follow what happened on the host.

#### Impact

More detailed logs use more space and network bandwidth to the collector.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.logLevel' | Set-AdvancedSetting -Value 'info' -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Syslog.global.logLevel` and set it to `info`.

>Note: This test reads the advanced setting `Syslog.global.logLevel` on every ESXi host in scope and passes when it is info.

#### Related links

* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 133](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
