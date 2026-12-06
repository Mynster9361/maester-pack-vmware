4.6 (L1) Host must enable audit record logging

Audit records are a separate log of security events on the host, such as sign-ins and changes. `Syslog.global.auditRecord.storageEnable` turns their local storage on.

#### Rationale

Audit records give the who, what and when of changes to the host, which ordinary logs don't always show.

#### Impact

The audit records use space on the audit record location (recommendations 4.7 and 4.8).

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Syslog.global.auditRecord.storageEnable' | Set-AdvancedSetting -Value $true -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `Syslog.global.auditRecord.storageEnable` and set it to `true`.

>Note: This test reads the advanced setting `Syslog.global.auditRecord.storageEnable` on every ESXi host in scope and passes when it is true.

#### Related links

* [MITRE ATT&CK T1685.004: Disable or Modify Linux Audit System Log](https://attack.mitre.org/techniques/T1685/004/)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 137](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
