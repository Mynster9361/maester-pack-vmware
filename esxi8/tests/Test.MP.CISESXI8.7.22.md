7.22 (L1) Virtual machines must deactivate virtual disk wiping operations

`isolation.tools.diskWiper.disable` stops users in the guest from wiping (zeroing) the VM's free disk space through VMware Tools.

#### Rationale

Like shrinking, wiping can be used to load the datastore and affect other VMs.

#### Impact

None expected.

#### Remediation action

```powershell
Get-VM | ForEach-Object { New-AdvancedSetting -Entity $_ -Name 'isolation.tools.diskWiper.disable' -Value 'TRUE' -Force -Confirm:$false }
```

In the vSphere Client: select the VM > **Edit Settings** > **Advanced Parameters** (or **VM Options** > **Advanced** > **Edit Configuration**). Set `isolation.tools.diskWiper.disable` to `TRUE`. The change takes effect when the VM is powered off and on again.

>Note: This test reads the advanced setting `isolation.tools.diskWiper.disable` of every virtual machine in scope and passes when it is TRUE. A VM that does not set it fails.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-9610FE65-3A78-4982-8C28-5B34FEB264B6.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-9610FE65-3A78-4982-8C28-5B34FEB264B6.html)
* [https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html](https://docs.vmware.com/en/VMware-Tools/10.3.0/com.vmware.vsphere.vmwaretools.doc/GUID-685722FA-9009-439C-9142-18A9E7C592EA.html)
* [MITRE ATT&CK T1499: Endpoint Denial of Service](https://attack.mitre.org/techniques/T1499/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 260](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
