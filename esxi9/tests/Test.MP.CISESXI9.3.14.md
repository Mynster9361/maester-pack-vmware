3.14 (L1) Host must configure the password history setting to restrict the reuse of passwords

`Security.PasswordHistory` is how many earlier passwords of a local account ESXi remembers and refuses to reuse.

#### Rationale

Without a history, a user can change a password and change it back at once, so a leaked password stays valid.

#### Impact

Users choose a new password each time.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Security.PasswordHistory' | Set-AdvancedSetting -Value 5 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `Security.PasswordHistory`.

>Note: This test reads `Security.PasswordHistory` on every ESXi host in scope and passes when it is 5 or more.

#### Related links

* [https://www.cisecurity.org/white-papers/cis-password-policy-guide/](https://www.cisecurity.org/white-papers/cis-password-policy-guide/)
* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-5173D050-40C3-49E3-8A75-4AE4931BC317.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8B0ACmAM7EDuA9mgCYASGxWVOIAvkA](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-5173D050-40C3-49E3-8A75-4AE4931BC317.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8B0ACmAM7EDuA9mgCYASGxWVOIAvkA)
* [MITRE ATT&CK T1110.004: Credential Stuffing](https://attack.mitre.org/techniques/T1110/004/)
* [MITRE ATT&CK T1078: Valid Accounts](https://attack.mitre.org/techniques/T1078/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 97](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
