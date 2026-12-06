3.7 (L1) Host must automatically terminate idle DCUI sessions

`UserVars.DcuiTimeOut` signs out an idle session on the host's console (DCUI) after the given number of seconds.

#### Rationale

A console left signed in gives full control of the host to anyone who walks past it, or connects to the server's remote console.

#### Impact

An administrator who leaves the console idle signs in again.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.DcuiTimeOut' | Set-AdvancedSetting -Value 600 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `UserVars.DcuiTimeOut`.

>Note: This test reads `UserVars.DcuiTimeOut` on every ESXi host in scope and passes when it is between 1 and 600 seconds. 0 turns the timeout off and fails.

#### Related links

* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 84](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
