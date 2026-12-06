7.14 (L1) Virtual machines must remove unnecessary parallel port devices

A parallel port connects a VM to a host device or a file.

#### Rationale

Like a serial port, it can carry data out of the VM, and servers don't need it.

#### Impact

None expected.

#### Remediation action

Power off the VM and remove the parallel port in the vSphere Client: VM > **Edit Settings** > **Parallel port** > **Remove**.

>Note: This test lists the virtual hardware of every virtual machine in scope and fails each VM that has a parallel port. Remove the device, or exclude a VM that needs it with the `CISESXI9.VmFilter` setting.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html](https://docs.vmware.com/en/VMware-vSphere/7.0/com.vmware.vsphere.security.doc/GUID-600D24C8-0F77-4D96-B273-A30F256B29D4.html)
* [https://blogs.vmware.com/PowerCLI/2012/05/working-with-vm-devices-in-powercli.html](https://blogs.vmware.com/PowerCLI/2012/05/working-with-vm-devices-in-powercli.html)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [CIS VMware ESXi 9.0 Benchmark v1.0.0 - Page 241](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
