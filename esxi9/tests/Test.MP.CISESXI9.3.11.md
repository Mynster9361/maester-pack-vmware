3.11 (L1) Host must enforce password complexity

`Security.PasswordQualityControl` sets the password rules for local ESXi accounts. Its `min=` value gives the shortest password allowed for one, two, three and four character classes, and for pass phrases.

#### Rationale

Local accounts, including root, are a target for password guessing. Long passwords that mix character classes resist guessing and cracking.

#### Impact

New passwords for local accounts must meet the rules. Existing passwords keep working until they are changed.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Security.PasswordQualityControl' |
    Set-AdvancedSetting -Value 'retry=3 min=disabled,disabled,disabled,disabled,15' -Confirm:$false
```

This allows only passwords of 15 characters or more that use all four character classes.

>Note: This test reads `Security.PasswordQualityControl` on every ESXi host in scope and passes when N0 to N3 of the `min=` rule are disabled and N4 is 15 or more.

#### Related links

* [http://www.openwall.com/passwdqc/README.shtml](http://www.openwall.com/passwdqc/README.shtml)
* [https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-DC96FFDB-F5F2-43EC-8C73-05ACDAE6BE43.html#GUID-DC96FFDB-F5F2-43EC-8C73-05ACDAE6BE43](https://docs.vmware.com/en/VMware-vSphere/8.0/vsphere-security/GUID-DC96FFDB-F5F2-43EC-8C73-05ACDAE6BE43.html#GUID-DC96FFDB-F5F2-43EC-8C73-05ACDAE6BE43)
* [https://www.cisecurity.org/white-papers/cis-password-policy-guide/](https://www.cisecurity.org/white-papers/cis-password-policy-guide/)
* [MITRE ATT&CK T1110.001: Password Guessing](https://attack.mitre.org/techniques/T1110/001/)
* [MITRE ATT&CK T1110.002: Password Cracking](https://attack.mitre.org/techniques/T1110/002/)
* [MITRE ATT&CK T1110.003: Password Spraying](https://attack.mitre.org/techniques/T1110/003/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 91](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
