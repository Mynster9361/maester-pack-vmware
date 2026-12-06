3.10 (L1) Host must not suppress warnings that the shell is enabled

When the ESXi Shell or SSH is enabled, the vSphere Client shows a warning on the host. `UserVars.SuppressShellWarning` hides it.

#### Rationale

The warning tells administrators that a shell is open on the host. Hiding it makes a forgotten or unexpected shell easy to miss.

#### Impact

None.

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.SuppressShellWarning' | Set-AdvancedSetting -Value 0 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `UserVars.SuppressShellWarning` and set it to `0`.

>Note: This test reads the advanced setting `UserVars.SuppressShellWarning` on every ESXi host in scope and passes when it is 0.

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1059.012: Hypervisor CLI](https://attack.mitre.org/techniques/T1059/012/)
* [MITRE ATT&CK T1685: Disable or Modify Tools](https://attack.mitre.org/techniques/T1685/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 90](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
