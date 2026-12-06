7.15 (L2) Virtual machines must remove unnecessary CD/DVD devices

A CD/DVD drive lets a VM mount an ISO image or the host's drive.

#### Rationale

A mounted image can bring tools or malware into the VM, and the drive is more attack surface.

#### Impact

Installing an operating system or VMware Tools from an ISO needs a drive. Add one for the task and remove it afterwards.

#### Remediation action

```powershell
Get-VM <vm> | Get-CDDrive | Remove-CDDrive -Confirm:$false
```

The VM must be powered off.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a CD/DVD drive. Remove the device, or exclude a VM that needs it with the `CISESXI8.VmFilter` setting.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html)
* [MITRE ATT&CK T1091: Replication Through Removable Media](https://attack.mitre.org/techniques/T1091/)
* [MITRE ATT&CK T1052: Exfiltration Over Physical Medium](https://attack.mitre.org/techniques/T1052/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 245](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
