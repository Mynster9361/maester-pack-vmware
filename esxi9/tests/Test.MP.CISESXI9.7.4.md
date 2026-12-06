7.4 (L2) Virtual machines should deactivate 3D graphics features when not required

`mks.enable3d` gives the VM 3D graphics acceleration.

#### Rationale

3D acceleration adds code paths between the guest and the hypervisor that VMs which don't need graphics should not use.

#### Impact

Workloads that need 3D graphics (for example virtual desktops with graphical applications) render more slowly.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'mks.enable3d' -Value 'FALSE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `mks.enable3d` to `FALSE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `mks.enable3d` of every virtual machine in scope and passes when it is FALSE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 220](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
