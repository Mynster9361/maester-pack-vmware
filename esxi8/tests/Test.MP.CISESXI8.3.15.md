3.15 (L1) Host must be configured with an appropriate maximum password age

`Security.PasswordMaxDays` is how many days a local account's password is valid before it must be changed. 99999 means it does not expire.

#### Rationale

Your password policy decides whether passwords expire. When it requires rotation, the host should enforce it for its local accounts too.

#### Impact

Accounts with an expired password must change it at the next sign-in. Service accounts that sign in non-interactively can stop working when their password expires.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Security.PasswordMaxDays' | Set-AdvancedSetting -Value 90 -Confirm:$false
```

Use the number of days your policy sets, and set the same value as `MaximumDays` for this test in `TestSettings`.

>Note: This test reads `Security.PasswordMaxDays` on every ESXi host in scope and passes when it is at most the `MaximumDays` parameter (default 99999, as CIS allows when policy does not require rotation). Set `MaximumDays` in `TestSettings` to your password policy.

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1110.004: Credential Stuffing](https://attack.mitre.org/techniques/T1110/004/)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 100](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
