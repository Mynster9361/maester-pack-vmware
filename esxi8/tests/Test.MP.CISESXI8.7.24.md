7.24 (L1) Virtual machines must not be able to obtain host information from the hypervisor

`tools.guestlib.enableHostInfo` lets the guest read information about the host (such as its resources and performance) through VMware Tools.

#### Rationale

Host information helps an attacker in a VM learn about the hypervisor and plan an attack on it.

#### Impact

Monitoring tools in the guest that read host information see less.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'tools.guestlib.enableHostInfo' -Value 'FALSE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `tools.guestlib.enableHostInfo` to `FALSE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `tools.guestlib.enableHostInfo` of every virtual machine in scope and passes when it is FALSE or not set. A VM that does not set it passes, because the default is compliant.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-2CF880DA-2435-4201-9AFB-A16A11951A2D.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-2CF880DA-2435-4201-9AFB-A16A11951A2D.html)
* [MITRE ATT&CK T1082: System Information Discovery](https://attack.mitre.org/techniques/T1082/)
* [MITRE ATT&CK T1497: Virtualization/Sandbox Evasion](https://attack.mitre.org/techniques/T1497/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 264](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
