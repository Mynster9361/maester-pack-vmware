3.17 (L1) Host must automatically terminate idle host client sessions

`UserVars.HostClientSessionTimeout` signs out an idle session of the ESXi Host Client (the host's web interface) after the given number of seconds. 0 turns the timeout off.

#### Rationale

A browser left signed in to the Host Client gives full control of the host to whoever uses that browser next.

#### Impact

Administrators who leave the Host Client idle sign in again.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.HostClientSessionTimeout' | Set-AdvancedSetting -Value 900 -Confirm:$false
```

>Note: This test reads `UserVars.HostClientSessionTimeout` on every ESXi host in scope and passes when it is between 1 and the approved value (default 900 seconds, set `MaximumSeconds` in `TestSettings`).

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1550: Use Alternate Authentication Material](https://attack.mitre.org/techniques/T1550/)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 104](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
