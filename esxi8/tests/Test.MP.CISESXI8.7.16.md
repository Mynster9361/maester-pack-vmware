7.16 (L1) Virtual machines must remove unnecessary floppy devices

A floppy drive is a legacy virtual device that VMs no longer need.

#### Rationale

Floppy controller emulation has had serious vulnerabilities (such as VENOM). Removing the drive removes that code path.

#### Impact

None expected.

#### Remediation action

```powershell
Get-VM <vm> | Get-FloppyDrive | Remove-FloppyDrive -Confirm:$false
```

The VM must be powered off.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a floppy drive. Remove the device, or exclude a VM that needs it with the `CISESXI8.VmFilter` setting.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html)
* [MITRE ATT&CK T1091: Replication Through Removable Media](https://attack.mitre.org/techniques/T1091/)
* [MITRE ATT&CK T1052: Exfiltration Over Physical Medium](https://attack.mitre.org/techniques/T1052/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 247](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
