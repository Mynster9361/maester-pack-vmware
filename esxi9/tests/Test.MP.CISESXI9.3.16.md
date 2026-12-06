3.16 (L1) Host must configure a session timeout for the API

`Config.HostAgent.vmacore.soap.sessionTimeout` closes an idle vSphere API session to the host after the given number of minutes.

#### Rationale

An idle API session holds a valid sign-in. Closing it limits how long a stolen session can be used.

#### Impact

Scripts and tools that keep a session open without using it sign in again.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Config.HostAgent.vmacore.soap.sessionTimeout' | Set-AdvancedSetting -Value 30 -Confirm:$false
```

>Note: This test reads `Config.HostAgent.vmacore.soap.sessionTimeout` on every ESXi host in scope and passes when it is between 1 and the approved value (default 30 minutes, set `MaximumMinutes` in `TestSettings`).

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1550: Use Alternate Authentication Material](https://attack.mitre.org/techniques/T1550/)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 101](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
