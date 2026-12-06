3.8 (L1) Host must automatically terminate idle shells

`UserVars.ESXiShellInteractiveTimeOut` closes an idle ESXi Shell or SSH session after the given number of seconds.

#### Rationale

A shell session left open is a ready way into the host for anyone who reaches that terminal.

#### Impact

An idle session closes, and long-running commands should run in the background.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.ESXiShellInteractiveTimeOut' | Set-AdvancedSetting -Value 300 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `UserVars.ESXiShellInteractiveTimeOut`.

>Note: This test reads `UserVars.ESXiShellInteractiveTimeOut` on every ESXi host in scope and passes when it is between 1 and 300 seconds. 0 turns the timeout off and fails.

#### Related links

* [http://kb.vmware.com/kb/2004746](http://kb.vmware.com/kb/2004746)
* [MITRE ATT&CK T1563: Remote Service Session Hijacking](https://attack.mitre.org/techniques/T1563/)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 86](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
