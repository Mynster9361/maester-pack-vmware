7.28 (L1) Virtual machines must limit informational messages from the virtual machine to the VMX file

`tools.setInfo.sizeLimit` limits how much information, in bytes, VMware Tools in the guest can write to the VM's configuration (VMX) file.

#### Rationale

Without a limit, the guest could fill the VMX file or the datastore.

#### Impact

None expected.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'tools.setInfo.sizeLimit' -Value '1048576' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `tools.setInfo.sizeLimit` to `1048576`. The change takes effect when the VM is powered off and on again.

>Note: This test reads `tools.setInfo.sizeLimit` of every virtual machine in scope and passes when it is 1048576 bytes or less, or not set (the default is 1048576).

#### Related links

* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-advancedsetting/)
* [https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/set-advancedsetting)
* [MITRE ATT&CK T1499: Endpoint Denial of Service](https://attack.mitre.org/techniques/T1499/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 272](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
