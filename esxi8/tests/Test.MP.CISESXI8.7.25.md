7.25 (L1) Virtual machines must enable diagnostic logging

`logging` turns the VM's diagnostic log (vmware.log, in the VM's folder) on or off.

#### Rationale

The log records the VM's events, such as power operations and device changes, which help troubleshooting and investigations.

#### Impact

The log uses a little datastore space (limited by recommendations 7.26 and 7.27).

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'logging' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `logging` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `logging` of every virtual machine in scope and passes when it is TRUE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1070: Indicator Removal](https://attack.mitre.org/techniques/T1070/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 266](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
