3.18 (L1) Host must have an accurate DCUI.Access list

`DCUI.Access` lists the users who can sign in to the host's console (DCUI) when lockdown mode is on, without being administrators of the host.

#### Rationale

These users keep access to the host when lockdown mode closes every other way in. The list should hold only the accounts you mean to keep for emergencies.

#### Impact

A user who is removed from the list cannot use the console while lockdown mode is on.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'DCUI.Access' | Set-AdvancedSetting -Value 'root' -Confirm:$false
```

List your approved users, separated by commas, and the same users in `CISESXI8.DcuiAccess`.

>Note: This test reads `DCUI.Access` on every ESXi host in scope and passes when it lists exactly the users in the `CISESXI8.DcuiAccess` setting (default `root`).

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6779F098-48FE-4E22-B116-A8353D19FF56.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-6779F098-48FE-4E22-B116-A8353D19FF56.html)
* [MITRE ATT&CK T1078.003: Local Accounts](https://attack.mitre.org/techniques/T1078/003/)
* [MITRE ATT&CK T1098: Account Manipulation](https://attack.mitre.org/techniques/T1098/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 106](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
