7.21 (L1) Virtual machines must deactivate virtual disk shrinking operations

`isolation.tools.diskShrink.disable` stops users in the guest from shrinking the VM's virtual disks through VMware Tools.

#### Rationale

Shrinking a disk can be started repeatedly from the guest and use the datastore heavily, affecting other VMs.

#### Impact

Disks can still be shrunk by an administrator outside the guest.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.tools.diskShrink.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.tools.diskShrink.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.tools.diskShrink.disable` of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.

#### Related links

* [https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8AEAwgPYB2AzhgCYJphYall4BmRahpzGA5uhidzwA1ALIB3MGgR4AKkSIQyIAL5A](https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html?hWord=N4IghgNiBcIMoFMDGBXATgSwC4E8AEAwgPYB2AzhgCYJphYall4BmRahpzGA5uhidzwA1ALIB3MGgR4AKkSIQyIAL5A)
* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-9610FE65-3A78-4982-8C28-5B34FEB264B6.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-9610FE65-3A78-4982-8C28-5B34FEB264B6.html)
* [MITRE ATT&CK T1499: Endpoint Denial of Service](https://attack.mitre.org/techniques/T1499/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 257](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
