7.12 (L1) Virtual machines must remove unnecessary USB/XHCI devices

USB controllers (USB 2.0 and xHCI) let a VM use USB devices from the host or a client machine.

#### Rationale

USB devices are a way to bring data into a VM or take it out, and the controller is more attack surface.

#### Impact

Workloads that use USB devices, such as license dongles, lose them.

#### Remediation action

Power off the VM and remove the USB controller in the vSphere Client: VM > **Edit Settings** > **USB controller** > **Remove**. `Get-VM | Get-UsbDevice | Remove-UsbDevice` removes connected USB devices.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a USB controller or device. Remove the device, or exclude a VM that needs it with the `CISESXI9.VmFilter` setting.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.vm_admin.doc/GUID-7FED3B17-E2E9-4360-AAC6-B70F9A9AEB84.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.vm_admin.doc/GUID-7FED3B17-E2E9-4360-AAC6-B70F9A9AEB84.html)
* [MITRE ATT&CK T1200: Hardware Additions](https://attack.mitre.org/techniques/T1200/)
* [MITRE ATT&CK T1091: Replication Through Removable Media](https://attack.mitre.org/techniques/T1091/)
* [MITRE ATT&CK T1052: Exfiltration Over Physical Medium](https://attack.mitre.org/techniques/T1052/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 237](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
