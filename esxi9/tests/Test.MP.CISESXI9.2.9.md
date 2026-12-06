2.9 (L1) Host must not suppress warnings about unmitigated hyperthreading vulnerabilities

When a host's CPUs are affected by a hyperthreading side-channel vulnerability (such as L1TF) and the mitigation is not on, ESXi shows a warning. `UserVars.SuppressHyperthreadWarning` hides it.

#### Rationale

Hiding the warning hides a known risk: VMs on hyperthreads of the same core could read each other's data.

#### Impact

None. The warning appears until the vulnerability is mitigated (for example with the side-channel aware scheduler).

#### Remediation action

```powershell
Get-VMHost | Get-AdvancedSetting -Name 'UserVars.SuppressHyperthreadWarning' | Set-AdvancedSetting -Value 0 -Confirm:$false
```

In the vSphere Client: select the host > **Configure** > **System** > **Advanced System Settings** > **Edit**, filter for `UserVars.SuppressHyperthreadWarning` and set it to `0`.

>Note: This test reads the advanced setting `UserVars.SuppressHyperthreadWarning` on every ESXi host in scope and passes when it is 0.

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 60](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
