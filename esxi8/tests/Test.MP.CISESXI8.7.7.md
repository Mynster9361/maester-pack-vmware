7.7 (L1) Virtual machines must limit PCI/PCIe device passthrough functionality

PCI and PCIe passthrough gives a VM direct access to a physical device of the host (`pciPassthru*.present`).

#### Rationale

A VM with direct device access can reach the host's hardware, and through DMA its memory, outside the hypervisor's control.

#### Impact

VMs that need a passthrough device (for example a GPU) keep it; exclude them with `CISESXI8.VmFilter`.

#### Remediation action

Power off the VM and remove the PCI device in the vSphere Client: VM > **Edit Settings** > the PCI device > **Remove**.

>Note: This test reads the `pciPassthru*.present` settings of every virtual machine in scope and fails a VM where any is TRUE. Exclude a VM that needs passthrough with the `CISESXI8.VmFilter` setting.

#### Related links

* [https://docs.vmware.com/en/VMware-vSphere/8.0/com.vmware.vsphere.security.doc/GUID-E5CFB1FB-9216-4C1D-B49A-81AAAC414025.html](https://docs.vmware.com/en/VMware-vSphere/8.0/com.vmware.vsphere.security.doc/GUID-E5CFB1FB-9216-4C1D-B49A-81AAAC414025.html)
* [MITRE ATT&CK T1611: Escape to Host](https://attack.mitre.org/techniques/T1611/)
* [MITRE ATT&CK T1200: Hardware Additions](https://attack.mitre.org/techniques/T1200/)
* [CIS VMware ESXi 8.0 Benchmark v1.4.0 - Page 229](https://www.cisecurity.org/benchmark/vmware)

<!--- Results --->
%TestResult%
