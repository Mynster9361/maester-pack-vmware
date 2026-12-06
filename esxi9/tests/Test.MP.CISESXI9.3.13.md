3.13 (L1) Host must unlock accounts after a specified timeout period

`Security.AccountUnlockTime` is how many seconds a locked local account stays locked.

#### Rationale

A long enough lockout slows password guessing down to a few attempts an hour, without leaving accounts locked for good.

#### Impact

A user who locks their account waits for it to unlock, or an administrator unlocks it.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Security.AccountUnlockTime' | Set-AdvancedSetting -Value 900 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `Security.AccountUnlockTime`.

>Note: This test reads `Security.AccountUnlockTime` on every ESXi host in scope and passes when it is 900 seconds or more.

#### Related links

* [https://code.vmware.com/apis/1067/vsphere](https://code.vmware.com/apis/1067/vsphere)
* [https://www.cisecurity.org/white-papers/cis-password-policy-guide/](https://www.cisecurity.org/white-papers/cis-password-policy-guide/)
* [MITRE ATT&CK T1110.001: Password Guessing](https://attack.mitre.org/techniques/T1110/001/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 95](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
