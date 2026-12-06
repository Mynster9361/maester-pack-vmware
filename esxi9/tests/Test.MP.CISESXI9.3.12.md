3.12 (L1) Host must lock an account after a specified number of failed login attempts

`Security.AccountLockFailures` locks a local account after the given number of failed sign-ins over SSH, the Host Client or the vSphere API.

#### Rationale

Locking an account after a few failures stops password guessing against root and other local accounts.

#### Impact

Someone who mistypes the password, or a script with an old password, can lock the account until it unlocks (recommendation 3.13).

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'Security.AccountLockFailures' | Set-AdvancedSetting -Value 5 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, and filter for `Security.AccountLockFailures`.

>Note: This test reads `Security.AccountLockFailures` on every ESXi host in scope and passes when it is between 1 and 5. 0 turns account lockout off and fails.

#### Related links

* [https://code.vmware.com/apis/196/vsphere#https://vdc-repo.vmware.com/vmwb-repository/dcr-public/6b586ed2-655c-49d9-9029-bc416323cb22/fa0b429a-a695-4c11-b7d2-2cbc284049dc/doc/vim.option.OptionManager.html](https://code.vmware.com/apis/196/vsphere#https://vdc-repo.vmware.com/vmwb-repository/dcr-public/6b586ed2-655c-49d9-9029-bc416323cb22/fa0b429a-a695-4c11-b7d2-2cbc284049dc/doc/vim.option.OptionManager.html)
* [https://www.cisecurity.org/white-papers/cis-password-policy-guide/](https://www.cisecurity.org/white-papers/cis-password-policy-guide/)
* [MITRE ATT&CK T1110.001: Password Guessing](https://attack.mitre.org/techniques/T1110/001/)
* [MITRE ATT&CK T1110.003: Password Spraying](https://attack.mitre.org/techniques/T1110/003/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 93](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
